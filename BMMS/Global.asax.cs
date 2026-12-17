using System;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;
using BMMSBAL;

namespace BMMS
{
    public class Global : System.Web.HttpApplication
    {

        protected void Application_Start(object sender, EventArgs e)
        {
            // Step LR1: the setting LogRetentionDays for the clean-up of the two log files. Never throws; when the
            // database cannot be read, no log file is deleted until a later read (LogRetention).
            BMMSBAL.LogRetention.Load();

            // Step SX5 (C6, owner P2 and K1): mail (STARTTLS, SMTP Configuration) uses TLS 1.2 only, set once here at
            // application start; SSL 3, TLS 1.0 and TLS 1.1 are no longer allowed (this replaces the step SP2 setting,
            // which kept TLS 1.0). Web.config httpRuntime has no targetFramework, so without this line .NET keeps its 4.0
            // defaults. TLS 1.3 is not added: that Tls12 | Tls13 still negotiates TLS 1.2 on Windows Server 2016 and
            // Azure App Service could not be proved (owner K1). SMTP is the only TLS user of the site. A failure is
            // written to the error log; never throws.
            try
            {
                System.Net.ServicePointManager.SecurityProtocol = System.Net.SecurityProtocolType.Tls12;
            }
            catch (Exception ex)
            {
                try
                {
                    BMMSBAL.Utilities.WriteErrorLog("Global", "Application_Start", "TLS 1.2 could not be set for mail: " + ex.ToString());
                }
                catch (Exception)
                {
                }
            }

            // Step SX5 (C7): a backup folder inside the site's folder is refused by Backup Database; one line for support.
            // Owner G7: so is one that is not a full folder path (the value is not written to the log). Step SX8: the
            // folder in use is the one of System Settings, else the BackupFolder key of Web.config
            // (Sql_Backup_Mgr.GetBackupFolder); the line says which one.
            try
            {
                string source;
                string problem = BMMSBAL.Sql_Backup_Mgr.StoredFolderProblem(BMMSBAL.Sql_Backup_Mgr.GetBackupFolder(out source));
                string where = source == BMMSBAL.Sql_Backup_Mgr.SourceSetting
                    ? "The backup folder saved in System Settings" : "The BackupFolder setting in Web.config";
                if (problem == BMMSBAL.Sql_Backup_Mgr.ProblemNotFullPath)
                    BMMSBAL.Utilities.WriteErrorLog("Global", "Application_Start",
                        where + " is not a full folder path; Backup Database is turned off until it names a full folder path outside the site.");
                else if (problem == BMMSBAL.Sql_Backup_Mgr.ProblemInsideSite)
                    BMMSBAL.Utilities.WriteErrorLog("Global", "Application_Start",
                        where + " is inside the web site's folder; Backup Database is turned off until it names a folder outside the site.");
            }
            catch (Exception)
            {
            }
        }

        protected void Application_End(object sender, EventArgs e)
        {

        }

        // Runs when a session times out or is abandoned (Logout clears it first; PageAccessModule ends a session whose
        // access changed without clearing it, step RA1d): closes the user's open login rows. Step RA1d: an error here
        // (for example the database is not reachable) is written to the error log instead of being lost. A UserId that
        // is not a whole number above 0 is skipped (no audit call); any UserId an int holds is read in full.
        protected void Session_End(Object sender, EventArgs e)
        {
            try
            {
                int UserId;
                if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out UserId) && UserId > 0)
                    Utilities.AddEditAuditTrialLogin(UserId);
            }
            catch (Exception ex)
            {
                try
                {
                    Utilities.WriteErrorLog("Global", "Session_End", ex.ToString());
                }
                catch (Exception)
                {
                }
            }
        }

        #region Application_EndRequest
        // Step SP1: every cookie of the answer is HttpOnly (also set by <httpCookies> in Web.config), and Secure when the
        // request came over https (a TLS proxy in front of the site that forwards plain http is not seen here: a Known
        // item). Never throws; nothing is changed once the headers are written.
        protected void Application_EndRequest(object sender, EventArgs e)
        {
            try
            {
                HttpResponse response = Context.Response;
                if (response.HeadersWritten)
                    return;

                bool secure = Context.Request.IsSecureConnection;
                // By position: the name indexer would add a cookie that is missing, and returns only the first of two
                for (int i = 0; i < response.Cookies.Count; i++)
                {
                    HttpCookie cookie = response.Cookies[i];
                    if (cookie == null)
                        continue;
                    cookie.HttpOnly = true;
                    if (secure)
                        cookie.Secure = true;
                }
            }
            catch (Exception)
            {
            }
        }
        #endregion

        #region Application_Error
        // The text of the safe error page (step E2, E2b); the guarded pages' Error/ErrorPage.aspx starts with the
        // same sentence
        // Step SX10 (W2, owner C3): no word of the error log; the ending by the reader's role when the session can be
        // read, else "tell your Admin" (ErrorEnding never throws)
        private static string SafeErrorText()
        {
            return "This action could not be completed because of an error on the server. "
                + "Open the page again and check what was saved, then try again. " + ErrorEnding.Ending();
        }

        // The same text for a page without the "Open the page again" link (step E2c)
        private static string SafeErrorTextNoLink()
        {
            return "This action could not be completed because of an error on the server. "
                + "Check what was saved, then try again. " + ErrorEnding.Ending();
        }

        // Step E2: an unhandled error that reaches the application (a page that posts back in full, an error
        // before the page starts such as request validation, a dangerous URL path with HTTP 400) is written once
        // to the error log and answered with a short fixed page: no exception text, no stack, no redirect, so an
        // error page can never loop. HTTP 404 is not logged and gets the short "Page not found." page (step E2c).
        // The 404.8 of the hidden folders and the 403 "Access denied" page of PageAccessModule never reach this
        // handler; a missing static file (.css, .js, images) is answered by IIS itself. An UpdatePanel postback
        // gets the error status with the fixed text, and JScript/AsyncPostBackError.js shows its message bar.
        // Never throws.
        protected void Application_Error(object sender, EventArgs e)
        {
            HttpContext context = Context;

            try
            {
                Exception error = Server.GetLastError();
                if (error == null)
                    return;

                // Step SP2: a form field refused by request validation ("<" or "&#" typed in a text box) gets its own
                // plain answer and one short log line (page and field name; no value, no stack). Request validation
                // itself stays on. A refused address or cookie keeps the safe error page below.
                string refusedField;
                if (IsRefusedFormField(error, out refusedField))
                {
                    Server.ClearError();
                    // Not twice: an UpdatePanel postback already logged by the E1 handler keeps that entry
                    if (context.Items[Utilities.ErrorLoggedKey] == null)
                        Utilities.WriteErrorLog("Global", "Request validation " + context.Request.HttpMethod,
                            "Refused: characters that are not allowed (such as < or &#) in form field " + refusedField
                            + " on " + SafeLogText(context.Request.Path) + ". Nothing was saved.");
                    WriteRequestValidationAnswer(context);
                    return;
                }

                HttpException httpError = error as HttpException;
                int status = httpError != null ? httpError.GetHttpCode() : 500;

                if (status == 404)
                {
                    Server.ClearError();
                    WriteNotFoundAnswer(context);
                    return;
                }

                // Already logged by the E1 handler of an UpdatePanel postback: the ScriptManager's answer stands
                if (context.Items[Utilities.ErrorLoggedKey] != null)
                {
                    Server.ClearError();
                    return;
                }

                Utilities.LogUnhandledError(context, "Global", "Application_Error " + context.Request.HttpMethod, error);
                Server.ClearError();

                if (status < 400 || status > 599)
                    status = 500;

                WriteSafeAnswer(context, status);
            }
            catch (Exception)
            {
                WriteEmptyAnswer(context);
            }
        }

        // Also used by PageAccessModule (step RA1d) for a database error during the session check
        internal static void WriteSafeAnswer(HttpContext context, int status)
        {
            HttpResponse response = context.Response;

            try
            {
                // A download that failed half-way has set its own headers (Content-Disposition)
                if (!response.HeadersWritten)
                    response.ClearHeaders();
                response.Clear();
                response.TrySkipIisCustomErrors = true;
                response.StatusCode = status;

                string delta = context.Request.Headers["X-MicrosoftAjax"];
                if (delta != null && delta.IndexOf("Delta=true", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    response.ContentType = "text/plain";
                    response.Write(Utilities.AsyncPostBackErrorMessage);
                }
                else
                {
                    // "Open the page again": the same path with a normal GET, no query string (step E2b); no link
                    // for a dangerous URL path (400), for the error page itself (it would point at itself), and
                    // for a path that could point to another site (//, \); the text then leaves out that
                    // sentence (step E2c)
                    string openAgain = string.Empty;
                    string path = context.Request.Path;
                    bool isErrorPage = string.Equals(context.Request.AppRelativeCurrentExecutionFilePath,
                        "~/Error/ErrorPage.aspx", StringComparison.OrdinalIgnoreCase);
                    if (status != 400 && !isErrorPage && !string.IsNullOrEmpty(path) && path.StartsWith("/", StringComparison.Ordinal)
                        && !path.StartsWith("//", StringComparison.Ordinal) && path.IndexOf('\\') < 0)
                        openAgain = "<a href=\"" + HttpUtility.HtmlAttributeEncode(HttpUtility.UrlPathEncode(path))
                            + "\">Open the page again</a> | ";

                    // The colours are copies of the palette (CSS/bmms-colours.css, step B3): page-bg, text, heading,
                    // link, link-visited, link-hover, focus. This page loads no file, so it cannot use the variables.
                    response.ContentType = "text/html";
                    response.Write(
                        "<!DOCTYPE html><html><head><meta charset=\"utf-8\" /><title>BMMS - Error</title>" +
                        "<style>body{background:#F4F6F9;color:#1F2937}h3{color:#111827}a{color:#1E5AA8}a:visited{color:#5B3E96}" +
                        "a:hover{color:#174A8C}a:focus{outline:3px solid #2563EB;outline-offset:2px}</style>" +
                        "</head>" +
                        "<body style=\"font-family:Arial,sans-serif;margin:40px\">" +
                        "<h3>Error</h3>" +
                        "<p>" + (openAgain.Length > 0 ? SafeErrorText() : SafeErrorTextNoLink()) + "</p>" +
                        "<p>" + openAgain +
                        "<a href=\"" + VirtualPathUtility.ToAbsolute("~/DashBoard/DashBoard.aspx") + "\">Back to home</a></p>" +
                        "</body></html>");
                }

                context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception)
            {
                WriteEmptyAnswer(context);
            }
        }

        // Step SP2: true when the error is request validation of a form field (Request.Form); the field's name, cut
        // to letters, digits and $ _ . - and 100 characters, for the log. The value is never read.
        private static bool IsRefusedFormField(Exception error, out string field)
        {
            field = string.Empty;
            Exception e = error;
            while (e != null && !(e is HttpRequestValidationException))
                e = e.InnerException;
            if (e == null)
                return false;

            // "A potentially dangerous Request.Form value was detected from the client (name=\"...\")."
            System.Text.RegularExpressions.Match m = System.Text.RegularExpressions.Regex.Match(e.Message ?? string.Empty,
                @"Request\.Form value was detected from the client \(([^=]*)=");
            if (!m.Success)
                return false;

            field = SafeLogText(m.Groups[1].Value);
            if (field.Length == 0)
                field = "(no name)";
            return true;
        }

        // Letters, digits and $ _ . - / only, at most 100 characters: a name or path from the request cannot add lines
        // or markup to the log
        private static string SafeLogText(string text)
        {
            if (string.IsNullOrEmpty(text))
                return string.Empty;
            System.Text.StringBuilder sb = new System.Text.StringBuilder();
            foreach (char c in text)
            {
                if (sb.Length >= 100)
                    break;
                if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '$' || c == '_' || c == '.' || c == '-' || c == '/')
                    sb.Append(c);
            }
            return sb.ToString();
        }

        // Step SP2: the answer to a refused form field. A normal postback gets a short page in the style of the safe
        // error page (status 400) with the fixed text, "Go back" (the browser's Back keeps what was typed) and
        // "Back to home". An UpdatePanel postback gets the error in the partial-postback format (status 200, as the
        // ScriptManager answers its own errors) with code 400 and this text, and JScript/AsyncPostBackError.js shows it
        // in the page's message bar. Never throws.
        private static void WriteRequestValidationAnswer(HttpContext context)
        {
            HttpResponse response = context.Response;
            try
            {
                if (!response.HeadersWritten)
                    response.ClearHeaders();
                response.Clear();
                response.TrySkipIisCustomErrors = true;

                string text = Utilities.RequestValidationMessage;
                string delta = context.Request.Headers["X-MicrosoftAjax"];
                if (delta != null && delta.IndexOf("Delta=true", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    response.StatusCode = 200;
                    response.ContentType = "text/plain";
                    response.Write(text.Length.ToString(System.Globalization.CultureInfo.InvariantCulture) + "|error|400|" + text + "|");
                }
                else
                {
                    response.StatusCode = 400;
                    response.ContentType = "text/html";
                    response.Write(
                        "<!DOCTYPE html><html><head><meta charset=\"utf-8\" /><title>BMMS - Not saved</title>" +
                        "<style>body{background:#F4F6F9;color:#1F2937}h3{color:#111827}a{color:#1E5AA8}a:visited{color:#5B3E96}" +
                        "a:hover{color:#174A8C}a:focus{outline:3px solid #2563EB;outline-offset:2px}</style>" +
                        "</head>" +
                        "<body style=\"font-family:Arial,sans-serif;margin:40px\">" +
                        "<h3>Not saved</h3>" +
                        "<p>" + HttpUtility.HtmlEncode(text) + "</p>" +
                        "<p><a href=\"javascript:history.back()\">Go back</a> | " +
                        "<a href=\"" + VirtualPathUtility.ToAbsolute("~/DashBoard/DashBoard.aspx") + "\">Back to home</a></p>" +
                        "</body></html>");
                }

                context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception)
            {
                WriteEmptyAnswer(context);
            }
        }

        // Step E2c: a page or resource that does not exist gets status 404 and a short fixed page: no path, no
        // version, no log entry; no master page, session or database. An UpdatePanel postback gets the fixed text.
        private static void WriteNotFoundAnswer(HttpContext context)
        {
            HttpResponse response = context.Response;

            try
            {
                if (!response.HeadersWritten)
                    response.ClearHeaders();
                response.Clear();
                response.TrySkipIisCustomErrors = true;
                response.StatusCode = 404;

                string delta = context.Request.Headers["X-MicrosoftAjax"];
                if (delta != null && delta.IndexOf("Delta=true", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    response.ContentType = "text/plain";
                    response.Write(Utilities.AsyncPostBackErrorMessage);
                }
                else
                {
                    // The same palette copies as the safe error page (WriteSafeAnswer)
                    response.ContentType = "text/html";
                    response.Write(
                        "<!DOCTYPE html><html><head><meta charset=\"utf-8\" /><title>BMMS - Page not found</title>" +
                        "<style>body{background:#F4F6F9;color:#1F2937}h3{color:#111827}a{color:#1E5AA8}a:visited{color:#5B3E96}" +
                        "a:hover{color:#174A8C}a:focus{outline:3px solid #2563EB;outline-offset:2px}</style>" +
                        "</head>" +
                        "<body style=\"font-family:Arial,sans-serif;margin:40px\">" +
                        "<h3>Page not found</h3>" +
                        "<p>Page not found.</p>" +
                        "<p><a href=\"" + VirtualPathUtility.ToAbsolute("~/DashBoard/DashBoard.aspx") + "\">Back to home</a></p>" +
                        "</body></html>");
                }

                context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception)
            {
                WriteEmptyAnswer(context);
            }
        }

        // The safe page could not be written: status 500, no body
        private static void WriteEmptyAnswer(HttpContext context)
        {
            try
            {
                context.Server.ClearError();
                context.Response.Clear();
                context.Response.StatusCode = 500;
                context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception)
            {
            }
        }
        #endregion
    }
}