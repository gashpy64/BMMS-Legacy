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
    public partial class SittingFeesApplicable : System.Web.UI.Page
    {
        private string className = "SittingFeesApplicable";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                LoadCommittee();
                //BindSittingFeesApplicable();
            }
        }
        #endregion

        #region LoadCommittee
        public void LoadCommittee()
        {
            DataTable dtCommittee = new DataTable();
            dtCommittee = CommitteeMgr.GetCommitteeList(1);

            Common.LoadDropdownlist(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                grvSittingFeesApplicable.Visible = false;
                int _intCommitteeId = Convert.ToInt16(ddlCommittee.SelectedValue);

                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingByCommitteeId(_intCommitteeId);

                Common.LoadDropdownlist(ddlMeeting, dtMeeting, "MeetingNo", "MeetingId", true);


            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "ddlCommittee_SelectedIndexChanged", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region ddlMeeting_SelectedIndexChanged
        protected void ddlMeeting_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                grvSittingFeesApplicable.Visible = false;

            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "ddlMeeting_SelectedIndexChanged", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region BindSittingFeesApplicable
        private void BindSittingFeesApplicable()
        {
            try
            {
                grvSittingFeesApplicable.DataSource = (DataTable)ViewState["dtSittingFee"];
                grvSittingFeesApplicable.DataBind();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "BindSittingFeesApplicable", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtSittingFee"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtSittingFee"]);

                BindSittingFeesApplicable();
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
            MsgHide();
            grvSittingFeesApplicable.Visible = false;

            // Step SF2: checked before the values are read (Submit with no committee used to reach the error page)
            if (!CheckValidation())
                return;

            int MeetingId = Convert.ToInt16(ddlMeeting.SelectedValue);
            int CommitteeId = Convert.ToInt16(ddlCommittee.SelectedValue);

            if (MeetingId != 0 && CommitteeId != 0)
            {
                grvSittingFeesApplicable.Visible = true;


                int UserId = int.Parse(Session["UserId"].ToString());

                DataTable dtSittingFee = new DataTable();

                dtSittingFee = CommitteeMemberMgr.GetSittingFeesApplicable(MeetingId, CommitteeId);

                ViewState["dtSittingFee"] = dtSittingFee;

                BindSittingFeesApplicable();
            }
        }
        #endregion

        #region CheckValidation
        // Step SF2: the same texts and focus as Attendance Details (AttendanceDetails.aspx.cs, CheckValidation)
        private bool CheckValidation()
        {
            if (ddlCommittee.SelectedIndex <= 0 || ddlCommittee.SelectedValue.ToString() == "0")
            {
                MsgDisplay("Select committee name.");
                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                return false;
            }

            if (ddlMeeting.SelectedIndex <= 0)
            {
                MsgDisplay("Select meeting no.");
                ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                return false;
            }

            return true;
        }
        #endregion

        #region MsgDisplay
        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(kind));
            spanErrLogin.InnerHtml = errMsg;
        }
        #endregion

        #region MsgHide
        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
        }
        #endregion

    }
}
