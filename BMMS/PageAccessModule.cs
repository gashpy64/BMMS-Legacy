using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web;
using System.Web.Caching;
using System.Web.Configuration;
using System.Xml;

namespace BMMS.Security
{
    /// <summary>
    /// Central page-access guard for BMMS.
    ///
    /// Runs on every .aspx request, after session state is available, and applies
    /// the policy in ~/XML/PageAccess.xml:
    ///   1. Public pages (login, logout, error page) are always allowed.
    ///   2. Everything else requires a logged-in user. Anyone else is sent to the
    ///      login page (this also protects the pages that never called
    ///      Common.InitSetup: ResetDatabase, BackupDatabase, ResetPassword,
    ///      SMTPServerConfig, ViewReport).
    ///      Step RA1d: the session must still match the database (spr_GetUserAccessState,
    ///      step 51, read once per request): the user exists and is active, and the role
    ///      and the department set are those taken at sign-in. Otherwise the session ends
    ///      (SESSION-ENDED in the log, Session.Abandon, the session cookie expired) and the
    ///      sign-in page says why with a fixed text. A database error ends nothing: the
    ///      page does not run, the safe error page is shown (SESSION-CHECK-ERROR in the log)
    ///      and the next request checks again.
    ///      Step SP1: the session also holds the sign-in stamp (SignInStamp) read at sign-in; another value in the
    ///      database (the password was changed or reset, or Reset Database seeded the user again) ends the session.
    ///      A session that is waiting for a new password (PasswordChangePending, set at sign-in for a user who must
    ///      change the password) reaches only ChangePasswordFirst.aspx and the public pages: every other request
    ///      (a page, a postback, an UpdatePanel postback, a report or an export) is sent to ChangePasswordFirst.aspx.
    ///      Such a session holds no role and no department set until the user signs in with the new password.
    ///   3. The user's role (Session["RoleCode"]) must be listed for the page.
    ///      A page that is not in the policy at all is treated as not allowed.
    ///
    /// Mode (attribute on the root element of PageAccess.xml): it must be "Enforce". A refused request gets the
    /// "Access denied" page (HTTP 403) and a DENIED line in the page access log (App_Data\PageAccessLog-yyyy-MM.txt,
    /// one file per month since step LR1). Step SP3a: the LogOnly mode of before (log, block nothing) is gone; any
    /// other value, or none, counts as a policy that could not be read.
    ///
    /// The policy file is cached and reloaded automatically when it changes.
    /// Step SP3a: fail closed. If the file is missing, cannot be read, is not valid XML or its mode is not Enforce, the
    /// sign-in page, Logout and the error page still open (a fixed list in this class, so the sign-in page does not
    /// send itself to itself), every other page gets "Access denied" (a DENIED line with the reason "policy not
    /// loaded"), and one POLICY-NOT-LOADED line is written per load attempt. The failed load is kept for at most
    /// 30 seconds (less when the file changes), then the file is read again.
    /// Every page that is not open to every signed-in user also calls RequireRole with its roles written in its code
    /// (since step SP3a for all of them), so a page never relies on PageAccess.xml alone.
    ///
    /// Step SP3b1: every request for a file under ~/Files (uploads and generated files, served by IIS as static files)
    /// also passes here: it needs a signed-in session that matches the database and is not waiting for a new password,
    /// whatever the role; otherwise a DENIED-FILE line and the "Access denied" page (403). Web.config lets the session
    /// module run for static files and serves ~/Files with the static file handler only.
    /// </summary>
    public class PageAccessModule : IHttpModule
    {
        private const string CacheKey = "BMMS.PageAccess.Policy";
        private static readonly object LogLock = new object();
        // Step SP3a: one load of the policy at a time, so a failed load writes one POLICY-NOT-LOADED line per attempt
        private static readonly object LoadLock = new object();

        // Step SP3a: how long a failed load is kept before the file is read again
        private const int FailedLoadSeconds = 30;

        // Step SP3a: the public pages when the policy could not be read (the same three as the <public> list of
        // PageAccess.xml), so a visitor still reaches the sign-in page; nothing else opens in that state
        private static readonly string[] FallbackPublicPages = { "Default.aspx", "Logout.aspx", "Error/ErrorPage.aspx" };

        // Step SP3a: the reason of the DENIED line while the policy is not loaded
        private const string PolicyNotLoadedReason = "policy not loaded (PageAccess.xml missing, unreadable or not mode Enforce)";

        /// <summary>
        /// Step RA1d: the session key of the department set taken at sign-in (UserAccessState.DepartmentSet),
        /// set by Default.aspx and compared on every checked request.
        /// </summary>
        public const string SessionDepartmentSetKey = "DepartmentSet";

        // Step RA1d: the codes the sign-in page maps to its fixed texts (Default.aspx); never any other value
        public const string StatusInactive = "inactive";
        public const string StatusChanged = "changed";
        // Step SP1: the password was changed at the first sign-in; the user signs in with the new password
        public const string StatusPasswordChanged = "pwchanged";
        // Step SP1 (ux-reviewer): another session of the user ended because the password was changed or reset
        public const string StatusSignInAgain = "signin";

        // Step SP1: the session keys of the sign-in stamp and of a session waiting for a new password (Default.aspx)
        public const string SessionStampKey = "SignInStamp";
        public const string SessionPendingKey = "PasswordChangePending";
        public const string ChangePasswordFirstPage = "ChangePasswordFirst.aspx";

        // Step RA1d: this request's read of spr_GetUserAccessState (HttpContext.Items), reused by RequireRole and HasRole
        private const string AccessReadKey = "BMMS.PageAccess.AccessState";

        private sealed class AccessRead
        {
            public BMMSBAL.UserAccessState State;   // null: the user is not in View_Users
        }

        private sealed class Policy
        {
            public string LoadError;   // Step SP3a: null when the file was read and its mode is Enforce
            public readonly HashSet<string> PublicPages = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            public readonly Dictionary<string, string[]> Pages = new Dictionary<string, string[]>(StringComparer.OrdinalIgnoreCase);
        }

        public void Init(HttpApplication application)
        {
            application.PostMapRequestHandler += OnPostMapRequestHandler;
            application.PostAcquireRequestState += OnPostAcquireRequestState;
        }

        public void Dispose() { }

        // Step SP3b1: a request for a file under ~/Files gets the session (read only, so it waits for no page of the same
        // session), which the static file handler would not ask for; OnPostAcquireRequestState then checks it.
        private void OnPostMapRequestHandler(object sender, EventArgs e)
        {
            HttpContext ctx = ((HttpApplication)sender).Context;
            if (IsFilesRequest(ctx))
                ctx.SetSessionStateBehavior(System.Web.SessionState.SessionStateBehavior.ReadOnly);
        }

        private void OnPostAcquireRequestState(object sender, EventArgs e)
        {
            HttpApplication app = (HttpApplication)sender;
            HttpContext ctx = app.Context;

            // Step SP3b1: files under ~/Files only for a signed-in session (any role)
            if (IsFilesRequest(ctx))
            {
                CheckFileRequest(app, ctx);
                return;
            }

            string appPath = ctx.Request.AppRelativeCurrentExecutionFilePath;
            if (appPath == null
                || !appPath.StartsWith("~/", StringComparison.Ordinal)
                || !appPath.EndsWith(".aspx", StringComparison.OrdinalIgnoreCase))
            {
                return;
            }

            string page = appPath.Substring(2);
            Policy policy = GetPolicy(ctx);

            if (policy.PublicPages.Contains(page))
                return;
            // Step SP3a: the policy could not be read; the fixed list keeps the sign-in page, Logout and the error page open
            if (policy.LoadError != null && IsFallbackPublic(page))
                return;

            // --- 1. must be logged in: a UserId in the session (step UN2) ---------------
            if (!BMMSBAL.Common.IsLoggedIn())
            {
                RedirectToLogin(app, ctx);
                return;
            }

            // --- 1b. step RA1d: the session still matches the database (status, role, department set) ---------
            AccessRead read = ReadAccessState(ctx);
            if (read == null)
            {
                // Database error (in the error log): fail closed for this request only; the session is kept
                Log(ctx, "SESSION-CHECK-ERROR", page, Convert.ToString(ctx.Session["RoleCode"]),
                    "UserId " + Convert.ToString(ctx.Session["UserId"]) + "; database error; the session is kept");
                BMMS.Global.WriteSafeAnswer(ctx, 500);
                return;
            }

            string endReason, status;

            // --- 1c. step SP1: a session waiting for a new password reaches ChangePasswordFirst only --------------
            if (IsPasswordChangePending(ctx))
            {
                if (!PendingSessionMatches(ctx, read.State, out endReason, out status))
                {
                    EndSession(app, ctx, page, endReason, status);
                    return;
                }
                // Step SP3a: fail closed, ChangePasswordFirst included
                if (policy.LoadError != null)
                {
                    Log(ctx, "DENIED", page, string.Empty, PolicyNotLoadedReason);
                    Deny(app, ctx);
                    return;
                }
                if (!string.Equals(page, ChangePasswordFirstPage, StringComparison.OrdinalIgnoreCase))
                    RedirectTo(app, ctx, "~/" + ChangePasswordFirstPage);
                return;
            }

            if (!SessionMatches(ctx, read.State, out endReason, out status))
            {
                EndSession(app, ctx, page, endReason, status);
                return;
            }

            // Step SP3a: fail closed. Before this step a policy that could not be read let every signed-in request through
            // (one POLICY-NOT-LOADED line per request); that line is now written once per load attempt (GetPolicy)
            if (policy.LoadError != null)
            {
                Log(ctx, "DENIED", page, ctx.Session["RoleCode"] as string ?? string.Empty, PolicyNotLoadedReason);
                Deny(app, ctx);
                return;
            }

            // --- 2. role must be allowed for this page --------------------------------
            string role = ctx.Session["RoleCode"] as string ?? string.Empty;
            string[] allowed;
            bool known = policy.Pages.TryGetValue(page, out allowed);

            if (known && IsAllowed(allowed, role))
                return;

            string reason = known
                ? "role not allowed (allowed: " + string.Join(",", allowed) + ")"
                : "page is not in PageAccess.xml";

            Log(ctx, "DENIED", page, role, reason);
            Deny(app, ctx);
        }

        // Step SP3b1: true for a request inside the folder Files of the site, decided on the physical path (so letter
        // case, an encoded name, a trailing dot or "." and ".." segments lead to the same answer as the file system).
        // When the physical path cannot be worked out, the first segment of the application-relative path decides, read
        // as Windows reads a folder name (trailing dots and spaces dropped, nothing from a ":" on), so that a path form
        // which makes the physical path fail is still counted as ~/Files (fail closed; security-reviewer, step SP3b1).
        private static bool IsFilesRequest(HttpContext ctx)
        {
            try
            {
                string root = Path.GetFullPath(ctx.Server.MapPath("~/Files")).TrimEnd('\\') + "\\";
                string physical = Path.GetFullPath(ctx.Request.PhysicalPath);
                return physical.StartsWith(root, StringComparison.OrdinalIgnoreCase)
                    || string.Equals(physical.TrimEnd('\\') + "\\", root, StringComparison.OrdinalIgnoreCase);
            }
            catch (Exception)
            {
                return FirstSegmentIsFiles(ctx.Request.AppRelativeCurrentExecutionFilePath);
            }
        }

        // Step SP3b1: true when the first segment of an application-relative path ("~/Files/...") names the folder Files
        // as Windows would open it: letter case ignored, nothing from a ":" on, trailing dots and spaces dropped
        private static bool FirstSegmentIsFiles(string appRelativePath)
        {
            string rel = (appRelativePath ?? string.Empty).TrimStart('~').TrimStart('/', '\\');
            int end = rel.IndexOfAny(new[] { '/', '\\' });
            string first = end < 0 ? rel : rel.Substring(0, end);
            int colon = first.IndexOf(':');
            if (colon >= 0)
                first = first.Substring(0, colon);
            first = first.TrimEnd('.', ' ');
            return string.Equals(first, "Files", StringComparison.OrdinalIgnoreCase);
        }

        // Step SP3b1: a file under ~/Files is served only to a signed-in session that still matches the database and is
        // not waiting for a new password (the rule of step SP1); the role does not matter. Otherwise: a DENIED-FILE line
        // with the reason and the "Access denied" page (403); no file content and no folder listing. The session is
        // not ended here (it is read only for this request); the next page request ends it when it no longer matches.
        private static void CheckFileRequest(HttpApplication app, HttpContext ctx)
        {
            string file = (ctx.Request.AppRelativeCurrentExecutionFilePath ?? string.Empty).TrimStart('~').TrimStart('/');
            string reason = null;
            string role = string.Empty;
            bool signInAgain = true;   // owner decision (step SP3b1, ux-reviewer): the cause is the sign-in, not the role

            if (ctx.Session == null)
            {
                reason = "no session state for the request";
            }
            else if (!BMMSBAL.Common.IsLoggedIn())
            {
                reason = "not signed in";
            }
            else
            {
                role = Convert.ToString(ctx.Session["RoleCode"]) ?? string.Empty;
                AccessRead read = ReadAccessState(ctx);
                string endReason, status;

                if (read == null)
                {
                    reason = "session check failed (database error, see the error log)";
                    signInAgain = false;
                }
                else if (IsPasswordChangePending(ctx))
                    reason = "the session is waiting for a new password (ChangePasswordFirst)";
                else if (!SessionMatches(ctx, read.State, out endReason, out status))
                    reason = "the session no longer matches the database: " + endReason;
            }

            if (reason == null)
                return;

            Log(ctx, "DENIED-FILE", file, role, reason);
            Deny(app, ctx, signInAgain ? FileSignInAgainText : null);
        }

        /// <summary>
        /// Step RA1a: a second check inside a page (and before an action) that only some roles may use.
        /// The role is read from the database by the session's UserId, not from Session["RoleCode"], so it
        /// also holds when PageAccess.xml allows more than the page, for a session opened before a deployment
        /// and for a role changed during the session. (Until step SP3a it also held when PageAccess.xml was in
        /// LogOnly mode; that mode is gone.) When the user is not an active user with one of the
        /// roles, the request gets the same "Access denied" page (HTTP 403) as the module, is written to
        /// the log as DENIED-PAGE, and ends here (Response.End): no event handler of the page runs.
        /// Call it outside any try/catch, as the first line of Page_Load and of the action handler.
        /// A database error denies (fail closed) and is written to the error log.
        /// </summary>
        public static void RequireRole(params string[] roles)
        {
            HttpContext ctx = HttpContext.Current;
            string role = ReadDatabaseRole(ctx, "RequireRole");

            if (role.Length > 0 && IsAllowed(roles, role))
                return;

            RefuseRequest(ctx, role, "role not allowed by the page (allowed: " + string.Join(",", roles) + ")");
        }

        /// <summary>
        /// Step RA1b: true when the session's user is an active user with one of the roles, read from the
        /// database as RequireRole reads it (not Session["RoleCode"]). It refuses nothing itself: a page
        /// uses it to choose a path (for example the every-status Minutes report). A database error gives
        /// false and is written to the error log.
        /// </summary>
        public static bool HasRole(params string[] roles)
        {
            string role = ReadDatabaseRole(HttpContext.Current, "HasRole");
            return role.Length > 0 && IsAllowed(roles, role);
        }

        /// <summary>
        /// Step RA1b: refuses the current request as RequireRole does (DENIED-PAGE in the log with the
        /// reason given, the "Access denied" page, Response.End), for a request the page itself rejects,
        /// for example an unknown report code. Call it outside any try/catch.
        /// </summary>
        public static void RefuseRequest(string reason)
        {
            HttpContext ctx = HttpContext.Current;
            RefuseRequest(ctx, ReadDatabaseRole(ctx, "RefuseRequest"), reason);
        }

        /// <summary>
        /// Step GM1a: the roles PageAccess.xml allows for a page (application-relative path, for example
        /// "Master/AgendaFinalization.aspx"), read from the same cached policy the module enforces, so the Governance
        /// Matrix shows the rule that is applied and keeps no copy of it. An empty array for a page that is not listed
        /// (not allowed), "*" as written for any signed-in user; null when the policy could not be read.
        /// </summary>
        public static string[] RolesForPage(string path)
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null)
                return null;

            Policy policy = GetPolicy(ctx);
            if (policy.LoadError != null)
                return null;

            string[] roles;
            return policy.Pages.TryGetValue(NormalizePath(path), out roles) ? (string[])roles.Clone() : new string[0];
        }

        private static void RefuseRequest(HttpContext ctx, string role, string reason)
        {
            string page = (ctx.Request.AppRelativeCurrentExecutionFilePath ?? string.Empty).TrimStart('~', '/');
            Log(ctx, "DENIED-PAGE", page, role, reason);
            Deny(ctx.ApplicationInstance, ctx);
            ctx.Response.End();
        }

        // The role code of the session's user when that user is active (Users.AccountStatus = 1), read from the
        // database (View_Users through UserMgr.GetUserDataTableByUserId); "" for no user, an inactive user or a
        // database error (written to the error log under the caller's name).
        // Step RA1d: the module has already read View_Users for this request (spr_GetUserAccessState, the same
        // view and columns) and ended the session if it did not match; that read is reused, so the nine RA1a
        // pages make no second call. Without it (a request the module did not check) the old read is made.
        private static string ReadDatabaseRole(HttpContext ctx, string caller)
        {
            int userId;
            if (!int.TryParse(Convert.ToString(ctx.Session["UserId"]), out userId) || userId <= 0)
                return string.Empty;

            AccessRead read = ctx.Items[AccessReadKey] as AccessRead;
            if (read != null && read.State != null && read.State.UserId == userId)
                return read.State.IsActive ? read.State.RoleCode : string.Empty;

            try
            {
                System.Data.DataTable dt = BMMSBAL.UserMgr.GetUserDataTableByUserId(userId);
                if (dt != null && dt.Rows.Count > 0
                    && dt.Columns.Contains("RoleCode") && dt.Columns.Contains("AccountStatus")
                    && Convert.ToString(dt.Rows[0]["AccountStatus"]) == "1")
                {
                    return Convert.ToString(dt.Rows[0]["RoleCode"]).Trim();
                }
            }
            catch (Exception ex)
            {
                BMMSBAL.Utilities.WriteErrorLog("PageAccessModule", caller, ex.ToString());
            }
            return string.Empty;
        }

        private static bool IsAllowed(string[] allowed, string role)
        {
            foreach (string r in allowed)
            {
                if (r == "*") return true;
                if (string.Equals(r, role, StringComparison.OrdinalIgnoreCase)) return true;
            }
            return false;
        }

        private static bool IsFallbackPublic(string page)
        {
            foreach (string p in FallbackPublicPages)
            {
                if (string.Equals(p, page, StringComparison.OrdinalIgnoreCase)) return true;
            }
            return false;
        }

        private static bool IsAjaxPartialPostBack(HttpContext ctx)
        {
            string h = ctx.Request.Headers["X-MicrosoftAjax"];
            return h != null && h.IndexOf("Delta=true", StringComparison.OrdinalIgnoreCase) >= 0;
        }

        // Step RA1d: one call to spr_GetUserAccessState for the session's user, kept in HttpContext.Items for the
        // rest of the request. null on a database error (written to the error log); AccessRead.State null when the
        // user is not in View_Users.
        private static AccessRead ReadAccessState(HttpContext ctx)
        {
            AccessRead read = ctx.Items[AccessReadKey] as AccessRead;
            if (read != null)
                return read;

            read = new AccessRead();
            int userId;
            if (!int.TryParse(Convert.ToString(ctx.Session["UserId"]), out userId) || userId <= 0)
            {
                ctx.Items[AccessReadKey] = read;
                return read;
            }

            try
            {
                read.State = BMMSBAL.UserMgr.GetUserAccessState(userId);
            }
            catch (Exception ex)
            {
                BMMSBAL.Utilities.WriteErrorLog("PageAccessModule", "SessionCheck", ex.ToString());
                return null;
            }
            ctx.Items[AccessReadKey] = read;
            return read;
        }

        // Step RA1d: true when the session still matches the database. Otherwise the reason for the log
        // (missing / inactive / role X to Y / departments changed) and the code for the sign-in page.
        private static bool SessionMatches(HttpContext ctx, BMMSBAL.UserAccessState state, out string reason, out string status)
        {
            reason = string.Empty;
            status = string.Empty;

            if (state == null)
            {
                reason = "missing";
                status = StatusInactive;
                return false;
            }
            if (!state.IsActive)
            {
                reason = "inactive";
                status = StatusInactive;
                return false;
            }

            // Step SP1: the password was changed or reset, or Reset Database seeded the user again (the stamp); or the
            // user must choose a new password, which a full session never waits for (the next sign-in asks for it)
            if (!StampMatches(ctx, state))
            {
                reason = "sign-in stamp changed (password changed or reset, or Reset Database)";
                status = StatusSignInAgain;
                return false;
            }
            if (state.MustChangePassword)
            {
                reason = "a new password is needed";
                status = StatusSignInAgain;
                return false;
            }

            string sessionRole = (Convert.ToString(ctx.Session["RoleCode"]) ?? string.Empty).Trim();
            string sessionSet = ctx.Session[SessionDepartmentSetKey] as string;
            bool roleChanged = !string.Equals(sessionRole, state.RoleCode, StringComparison.OrdinalIgnoreCase);
            // A session without the stamp (none survives a deployment: the sessions are InProc) counts as changed
            bool setChanged = sessionSet == null || !string.Equals(sessionSet, state.DepartmentSet, StringComparison.Ordinal);

            if (!roleChanged && !setChanged)
                return true;

            if (roleChanged)
                reason = "role " + sessionRole + " to " + state.RoleCode;
            if (setChanged)
                reason = (reason.Length > 0 ? reason + "; " : string.Empty) + "departments changed";
            status = StatusChanged;
            return false;
        }

        // Step SP1: the session was set up for a user who must choose a new password (Default.aspx)
        public static bool IsPasswordChangePending(HttpContext ctx)
        {
            return ctx != null && ctx.Session != null && string.Equals(ctx.Session[SessionPendingKey] as string, "1", StringComparison.Ordinal);
        }

        // Step SP1: the stamp the session took at sign-in is still the user's
        private static bool StampMatches(HttpContext ctx, BMMSBAL.UserAccessState state)
        {
            string sessionStamp = ctx.Session[SessionStampKey] as string;
            return !string.IsNullOrEmpty(sessionStamp) && string.Equals(sessionStamp, state.SignInStamp, StringComparison.OrdinalIgnoreCase);
        }

        // Step SP1: a session waiting for a new password goes on while the user exists, is active, still has to choose a
        // new password and has the stamp taken at sign-in. Otherwise the reason for the log and the code for the sign-in
        // page, as SessionMatches.
        private static bool PendingSessionMatches(HttpContext ctx, BMMSBAL.UserAccessState state, out string reason, out string status)
        {
            reason = string.Empty;
            status = StatusChanged;

            if (state == null || !state.IsActive)
            {
                reason = state == null ? "missing" : "inactive";
                status = StatusInactive;
                return false;
            }
            if (!StampMatches(ctx, state))
            {
                reason = "sign-in stamp changed while waiting for a new password";
                status = StatusSignInAgain;
                return false;
            }
            if (!state.MustChangePassword)
            {
                reason = "no new password needed any more";
                return false;
            }
            return true;
        }

        /// <summary>
        /// Step SP1: ends the current session after the password was changed at the first sign-in (ChangePasswordFirst):
        /// Session.Abandon (Global.Session_End closes the open login rows, as at sign-out), the session cookie expired, and
        /// the sign-in page says "Your password was changed. Sign in with your new password." Call it as the last step of
        /// the page's event handler.
        /// </summary>
        public static void EndSessionAfterPasswordChange()
        {
            HttpContext ctx = HttpContext.Current;
            ctx.Session.Abandon();
            RedirectTo(ctx.ApplicationInstance, ctx, "~/Default.aspx?status=" + StatusPasswordChanged);
            ExpireSessionCookie(ctx);
        }

        /// <summary>
        /// Step SP1: the session cookie of the current request expired (HttpOnly; Secure on https), so the browser
        /// starts its next request without a session id. Used at sign-in (Default.aspx) and when a session ends.
        /// </summary>
        public static void ExpireSessionCookie(HttpContext ctx)
        {
            HttpCookie expired = new HttpCookie(SessionCookieName(), string.Empty);
            expired.Expires = new DateTime(2000, 1, 1, 0, 0, 0, DateTimeKind.Utc);
            expired.HttpOnly = true;
            expired.Secure = ctx.Request.IsSecureConnection;
            expired.Path = "/";
            ctx.Response.Cookies.Add(expired);
        }

        /// <summary>Step SP1: the name of the session cookie (sessionState cookieName; ASP.NET_SessionId by default).</summary>
        public static string SessionCookieName()
        {
            try
            {
                SessionStateSection section = WebConfigurationManager.GetSection("system.web/sessionState") as SessionStateSection;
                if (section != null && !string.IsNullOrEmpty(section.CookieName))
                    return section.CookieName;
            }
            catch (Exception)
            {
            }
            return "ASP.NET_SessionId";
        }

        // Step RA1d: ends the session of a user whose access changed. The log line first (it reads the session),
        // then Session.Abandon without Clear, so Global.Session_End still has the UserId and closes the open
        // login rows (Audit_Trial_Login) as at sign-out. The session cookie is expired, so the sign-in page
        // starts with a new session id. Authentication is Windows: there is no forms cookie to clear.
        private static void EndSession(HttpApplication app, HttpContext ctx, string page, string reason, string status)
        {
            Log(ctx, "SESSION-ENDED", page, Convert.ToString(ctx.Session["RoleCode"]),
                "UserId " + Convert.ToString(ctx.Session["UserId"]) + "; " + reason);

            ctx.Session.Abandon();
            RedirectToLogin(app, ctx, "?status=" + status);

            // After the redirect: RedirectToLogin clears the response for an UpdatePanel postback
            ExpireSessionCookie(ctx);
        }

        private static void RedirectToLogin(HttpApplication app, HttpContext ctx)
        {
            RedirectToLogin(app, ctx, string.Empty);
        }

        private static void RedirectToLogin(HttpApplication app, HttpContext ctx, string query)
        {
            RedirectTo(app, ctx, "~/Default.aspx" + query);
        }

        // Step SP1: a redirect to an application page (with its query), for a normal request and an UpdatePanel postback
        private static void RedirectTo(HttpApplication app, HttpContext ctx, string appRelativeUrl)
        {
            int q = appRelativeUrl.IndexOf('?');
            string url = q < 0 ? VirtualPathUtility.ToAbsolute(appRelativeUrl)
                               : VirtualPathUtility.ToAbsolute(appRelativeUrl.Substring(0, q)) + appRelativeUrl.Substring(q);

            if (IsAjaxPartialPostBack(ctx))
            {
                // UpdatePanel request: answer in the ASP.NET AJAX "pageRedirect" format so the
                // browser navigates to the login page instead of showing a script error.
                string encoded = HttpUtility.UrlPathEncode(url);
                ctx.Response.Clear();
                ctx.Response.ContentType = "text/plain";
                ctx.Response.Write("1|#||4|" + encoded.Length + "|pageRedirect||" + encoded + "|");
            }
            else
            {
                ctx.Response.Redirect(url, false);
            }
            app.CompleteRequest();
        }

        // Step SP3b1 (owner decision): the line of the "Access denied" page for a file request refused because there is no
        // signed-in session, the session no longer matches the database or the first password change is pending
        private const string FileSignInAgainText = "Please sign in again to open this file.";

        private static void Deny(HttpApplication app, HttpContext ctx)
        {
            Deny(app, ctx, null);
        }

        // Step SP3b1: message replaces the role sentence (a fixed text of this class, never user input); null keeps it
        private static void Deny(HttpApplication app, HttpContext ctx, string message)
        {
            ctx.Response.Clear();
            ctx.Response.TrySkipIisCustomErrors = true;
            ctx.Response.StatusCode = 403;
            ctx.Response.StatusDescription = "Forbidden";
            ctx.Response.ContentType = "text/html";
            // The colours are copies of the palette (CSS/bmms-colours.css, step B3): page-bg, text, heading,
            // link, link-visited, link-hover, focus. This page loads no file, so it cannot use the variables.
            ctx.Response.Write(
                "<html>" +
                "<head><style>body{background:#F4F6F9;color:#1F2937}h3{color:#111827}a{color:#1E5AA8}a:visited{color:#5B3E96}" +
                "a:hover{color:#174A8C}a:focus{outline:3px solid #2563EB;outline-offset:2px}</style></head>" +
                "<body style=\"font-family:Arial,sans-serif;margin:40px\">" +
                "<h3>Access denied</h3>" +
                "<p>" + (message ?? "Your role does not have access to this page.") + "</p>" +
                "<p><a href=\"" + VirtualPathUtility.ToAbsolute("~/DashBoard/Dashboard.aspx") + "\">Back to home</a></p>" +
                "</body></html>");
            app.CompleteRequest();
        }

        private static Policy GetPolicy(HttpContext ctx)
        {
            Policy cached = ctx.Cache[CacheKey] as Policy;
            if (cached != null) return cached;

            // Step SP3a: one load at a time; a request that waited takes the result of the load before it
            lock (LoadLock)
            {
                cached = ctx.Cache[CacheKey] as Policy;
                if (cached != null) return cached;

                string file = ctx.Server.MapPath("~/XML/PageAccess.xml");
                Policy p = LoadPolicy(file);

                if (p.LoadError == null)
                {
                    ctx.Cache.Insert(CacheKey, p, new CacheDependency(file));
                }
                else
                {
                    // Step SP3a: kept for at most FailedLoadSeconds, and dropped at once when the file is put back or changed,
                    // so the file is read again; one POLICY-NOT-LOADED line per attempt, not one per request.
                    // NotRemovable: memory pressure cannot drop it early (which would log a line per request)
                    CacheDependency dependency = null;
                    try { dependency = new CacheDependency(file); }
                    catch (Exception) { dependency = null; }
                    ctx.Cache.Insert(CacheKey, p, dependency, DateTime.UtcNow.AddSeconds(FailedLoadSeconds), Cache.NoSlidingExpiration,
                        CacheItemPriority.NotRemovable, null);
                    Log(ctx, "POLICY-NOT-LOADED", "XML/PageAccess.xml", string.Empty,
                        p.LoadError + "; every page but the sign-in page, Logout and the error page is refused; read again within "
                        + FailedLoadSeconds + " seconds");
                }
                return p;
            }
        }

        // Step SP3a: reads the policy file; LoadError set (and nothing else used) when it is missing, unreadable, not valid
        // XML, or its mode is not Enforce
        private static Policy LoadPolicy(string file)
        {
            Policy p = new Policy();
            try
            {
                XmlDocument doc = new XmlDocument();
                doc.XmlResolver = null;
                doc.Load(file);
                XmlElement root = doc.DocumentElement;

                string mode = root.GetAttribute("mode");
                if (!string.Equals(mode, "Enforce", StringComparison.OrdinalIgnoreCase))
                {
                    p.LoadError = "mode is \"" + (mode.Length > 40 ? mode.Substring(0, 40) : mode) + "\", not \"Enforce\"";
                    return p;
                }

                foreach (XmlNode n in root.SelectNodes("public/page"))
                    p.PublicPages.Add(NormalizePath(((XmlElement)n).GetAttribute("path")));

                foreach (XmlNode n in root.SelectNodes("pages/page"))
                {
                    XmlElement el = (XmlElement)n;
                    string[] roles = el.GetAttribute("roles").Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                    for (int i = 0; i < roles.Length; i++) roles[i] = roles[i].Trim();
                    p.Pages[NormalizePath(el.GetAttribute("path"))] = roles;
                }
            }
            catch (Exception ex)
            {
                p.LoadError = ex.GetType().Name + ": " + ex.Message;
            }
            return p;
        }

        private static string NormalizePath(string path)
        {
            path = (path ?? string.Empty).Trim().Replace('\\', '/');
            while (path.StartsWith("/", StringComparison.Ordinal) || path.StartsWith("~/", StringComparison.Ordinal))
                path = path.StartsWith("~/", StringComparison.Ordinal) ? path.Substring(2) : path.Substring(1);
            return path;
        }

        // The user column of the log (step UN2): "Name (login)"; only the name when the session has no login ID,
        // only the login when the name is blank. The format is the shared one (Common.UserDisplayName, step UN3);
        // a logged-in user is active (an inactive one is sent to the login page), so no " (inactive)".
        private static string LogUser(HttpContext ctx)
        {
            if (ctx.Session == null)
                return string.Empty;

            string name = Convert.ToString(ctx.Session["UserName"]);
            string login = Convert.ToString(ctx.Session["LoginName"]);
            return BMMSBAL.Common.UserDisplayName(name, login, true);
        }

        // Step RA1d: a logged value never holds a control character (tab, line break, ...), so one request is
        // always one line of six columns. A value without one is written as before.
        private static string Clean(string value)
        {
            if (string.IsNullOrEmpty(value))
                return value ?? string.Empty;

            StringBuilder sb = null;
            for (int i = 0; i < value.Length; i++)
            {
                if (char.IsControl(value[i]))
                {
                    if (sb == null) sb = new StringBuilder(value, 0, i, value.Length);
                    sb.Append(' ');
                }
                else if (sb != null)
                {
                    sb.Append(value[i]);
                }
            }
            return sb == null ? value : sb.ToString();
        }

        // Step SP3b1 (security-reviewer): a logged page or file path is at most MaxLoggedPath characters, so a long address
        // sent without a sign-in cannot make one line long; a cut path ends with a marker that names its full length.
        private const int MaxLoggedPath = 260;

        private static string CutPath(string path)
        {
            if (path == null || path.Length <= MaxLoggedPath)
                return path;
            return path.Substring(0, MaxLoggedPath) + " [cut: " + path.Length.ToString(System.Globalization.CultureInfo.InvariantCulture) + " characters]";
        }

        // Written to App_Data, which IIS/ASP.NET never serves to browsers.
        // Step LR1: one file per month, PageAccessLog-yyyy-MM.txt (the line format is unchanged; the single
        // PageAccessLog.txt of before is no longer written and never deleted by BMMS). After the first line of
        // each day the monthly files older than the setting LogRetentionDays are deleted
        // (LogRetention.AfterPageAccessLogLine: never the database, never throws).
        private static void Log(HttpContext ctx, string action, string page, string role, string reason)
        {
            try
            {
                string dir = ctx.Server.MapPath("~/App_Data");
                Directory.CreateDirectory(dir);
                string user = LogUser(ctx);
                DateTime now = DateTime.Now;
                string line = now.ToString("yyyy-MM-dd HH:mm:ss") + "\t" + action + "\t" + Clean(user) + "\t" + Clean(role) +
                              "\t" + CutPath(Clean(page)) + "\t" + Clean(reason) + Environment.NewLine;
                lock (LogLock)
                {
                    File.AppendAllText(Path.Combine(dir, BMMSBAL.LogRetention.PageAccessLogFileName(now)), line, Encoding.UTF8);

                    BMMSBAL.LogRetention.AfterPageAccessLogLine(dir);
                }
            }
            catch
            {
                // Logging must never break a request.
            }
        }
    }
}
