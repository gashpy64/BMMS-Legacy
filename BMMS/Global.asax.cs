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
        private const string SafeErrorText = "This action could not be completed because of an error on the server. "
            + "The error is in the error log. Open the page again and check what was saved before you try again.";

        // The same text for a page without the "Open the page again" link (step E2c)
        private const string SafeErrorTextNoLink = "This action could not be completed because of an error on the server. "
            + "The error is in the error log. Check what was saved before you try again.";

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
                        "<p>" + (openAgain.Length > 0 ? SafeErrorText : SafeErrorTextNoLink) + "</p>" +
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