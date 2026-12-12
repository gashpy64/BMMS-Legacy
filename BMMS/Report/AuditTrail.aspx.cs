using System;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;
using System.Web.UI.HtmlControls;
using BMMSBAL;

namespace BMMS.Report
{
    public partial class AuditTrail : System.Web.UI.Page
    {
        private string className = "AuditTrail";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            // Step UI3d: the date boxes take the focus and stay closed to typing: the HTML attribute readonly, set on every
            // request, not the ReadOnly property, which would make ASP.NET drop the value the calendar writes into the box
            // (as Minutes > Followup, step UI3a). The calendar still fills them and the value is posted.
            txtFromDate.Attributes["readonly"] = "readonly";
            txtToDate.Attributes["readonly"] = "readonly";

            if (!IsPostBack)
            {
                txtFromDate.Text = System.DateTime.Now.ToString("dd-MMM-yyyy");
                txtToDate.Text = System.DateTime.Now.ToString("dd-MMM-yyyy");
                BindUsers();
                LoadAuditTrail();
            }

        }
        #region BindUsers
        // Step UN3: every user (inactive ones and the system account included) as "Name (login)", " (inactive)"
        // added, sorted by name, then login, after "- All -" (value 0). The value is UserId; the filter reads only
        // that. The user table is no longer kept in ViewState: it was never read back, and View_Users carries the
        // password hash (finding F-1).
        private void BindUsers()
        {
            try
            {
                DataTable dtUsers = UserMgr.WithUserDisplayName(UserMgr.GetUserList());

                ddlUsers.DataSource = dtUsers;
                ddlUsers.DataBind();
                ddlUsers.Items.Insert(0, new ListItem("- All -", "0"));    // 0 for All
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "BindUsers", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region LoadAuditTrail
        // Reads the rows for the filter (UserId, dates), adds the "Update By" text by Update_By (step UN3:
        // "Name (login)", " (inactive)" added, "(unknown user)" for a user that no longer exists), keeps them in
        // ViewState for the header sort and shows them. Step UN3 (F-2): the query is here and no longer in
        // BindGridView, so a header sort no longer reads the rows again and loses its order.
        private void LoadAuditTrail()
        {
            MsgHide();

            try
            {
                // Step SX4 (R17): a date box without a valid date lists nothing and says which one (was the error page)
                DateTime FromDate, ToDate;
                if (!Common.TryReadDate(txtFromDate.Text, out FromDate))
                {
                    grvAuditTrail.Visible = false;
                    MsgDisplay(Common.DateNotValidMessage("From Date", "nothing was listed"));
                    return;
                }
                if (!Common.TryReadDate(txtToDate.Text, out ToDate))
                {
                    grvAuditTrail.Visible = false;
                    MsgDisplay(Common.DateNotValidMessage("To Date", "nothing was listed"));
                    return;
                }
                // Step SP1: the chosen user parsed safely (was Convert.ToInt16); a value that is not a whole number
                // shows nothing rather than all users
                int UserId;
                if (!Common.TryParseId(ddlUsers.SelectedValue, out UserId))
                {
                    grvAuditTrail.Visible = false;
                    return;
                }
                // The dates without a time of day (was a round trip through the text dd-MMM-yyyy)
                DateTime From_Date = FromDate.Date;
                DateTime To_Date = ToDate.Date;

                DataTable dtAuditTrail = new DataTable();
                // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): no rows unless the session user is an active Admin
                dtAuditTrail = AuditTrail_Mgr.GetAuditTrailMasterByUserId(UserId, From_Date, To_Date, Common.SessionUserId());
                UserMgr.AddUserDisplayColumn(dtAuditTrail, "Update_By");
                MaskSecretValues(dtAuditTrail);   // step SX2 (R12, owner gate B): before the table goes into ViewState

                ViewState["dtAuditTrail"] = dtAuditTrail;

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadAuditTrail", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region MsgDisplay, MsgHide (step SX4, R17)
        private void MsgDisplay(string Message, MessageKind Kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(Kind));
            spanErrLogin.InnerHtml = HttpUtility.HtmlEncode(Message);
        }

        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
        }
        #endregion

        #region Audit row texts
        // Step SX2 (R12): the change type as a word. The codes Audit_Trail_Master holds on BMMS_Test (2026-12-12) are
        // IN (an item added) and UP (a value changed); any other code is shown as it is, encoded.
        protected static string AuditTypeText(object auditType)
        {
            string code = Convert.ToString(auditType).Trim();
            switch (code.ToUpperInvariant())
            {
                case "IN": return "Added";
                case "UP": return "Changed";
                default: return HttpUtility.HtmlEncode(code);
            }
        }

        // Step SX2 (R12): an old or new value in full, HTML-encoded (the div around it wraps it and keeps its line
        // breaks). No procedure of BMMS writes a secret into Audit_Trail_Master; a row whose field name looks like
        // one (an older row of another version, a later procedure) is shown as "(hidden)", whatever the value.
        protected static string AuditValueText(object fieldName, object value)
        {
            if (IsSecretField(Convert.ToString(fieldName)))
                return HiddenValueText;
            return HttpUtility.HtmlEncode(Convert.ToString(value));
        }

        // Step SX2 (R12, owner gate B): the old and new value of a secret-looking field are replaced in the table itself,
        // before it is kept in ViewState, so they never leave the server (AuditValueText masks again when drawing)
        private static void MaskSecretValues(DataTable dt)
        {
            if (dt == null || !dt.Columns.Contains("Field_Name"))
                return;
            foreach (DataRow row in dt.Rows)
            {
                if (!IsSecretField(Convert.ToString(row["Field_Name"])))
                    continue;
                foreach (string column in new[] { "Old_Value", "New_Value" })
                {
                    if (!dt.Columns.Contains(column))
                        continue;
                    dt.Columns[column].ReadOnly = false;   // never skip the mask (security-reviewer gate-B Low)
                    row[column] = dt.Columns[column].DataType == typeof(string) ? (object)HiddenValueText : DBNull.Value;
                }
            }
        }

        private const string HiddenValueText = "(hidden)";
        private static readonly string[] SecretWords = { "password", "pwd", "hash", "token", "secret" };

        private static bool IsSecretField(string fieldName)
        {
            string name = (fieldName ?? string.Empty).ToLowerInvariant();
            foreach (string word in SecretWords)
                if (name.Contains(word))
                    return true;
            return false;
        }
        #endregion

        #region BindGridView
        // Shows the rows kept in ViewState (LoadAuditTrail), in the order of the last header sort
        private void BindGridView()
        {
            grvAuditTrail.DataSource = (DataTable)ViewState["dtAuditTrail"];
            grvAuditTrail.DataBind();
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtAuditTrail"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtAuditTrail"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region btnSubmit_Click
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            grvAuditTrail.Visible = true;
            LoadAuditTrail();
        }
        #endregion
    }
}
