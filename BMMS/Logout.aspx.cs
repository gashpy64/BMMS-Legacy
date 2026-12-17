using System;
using System.Web;
using BMMSBAL;

namespace BMMS
{
    public partial class Logout : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                // Step SP1: Common.SessionUserId in place of Convert.ToInt16 (0 when there is no valid id)
                int UserId = Common.SessionUserId();
                if (UserId > 0)
                    Utilities.AddEditAuditTrialLogin(UserId);
            }
            catch (Exception ex)
            {
                // never let the audit write stop a logout; step SP1: the failure goes to the error log
                Utilities.WriteErrorLog("Logout", "Page_Load", "Recording the logout failed: " + ex);
            }

            Session.Clear();
            Session.Abandon();
            Response.Cache.SetCacheability(HttpCacheability.NoCache);

            Response.Redirect("~/Default.aspx", true);
        }
    }
}