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
    public partial class MeetingMaster : System.Web.UI.Page
    {
        private string className = "MeetingMaster";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                LoadCommittee();
                LoadMeetings();
                BindGridView();
            }
           
        }

        #region LoadCommittee
        public void LoadCommittee()
        {
            DataTable dtCommittee = new DataTable();
            dtCommittee = CommitteeMgr.GetCommitteeList(1);

            Common.LoadDDLwithAll(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
        }

        #endregion

        #region LoadMeetings
        // Step SF2: reads and filters the list and keeps it for the header sort; BindGridView shows it
        private void LoadMeetings()
        {
            try
            {
                DataTable dtMeeting = new DataTable();

                string strCommittee = ddlCommittee.SelectedValue.ToString();
                string strWhereCond = string.Empty;

                dtMeeting = MeetingMgr.GetMeetingList();

                if (strCommittee == "All")
                    strWhereCond = "1=1";

                if (strCommittee != "All")
                    strWhereCond = "CommitteeId = " + strCommittee;

                DataView dv = new DataView(dtMeeting);
                dv.RowFilter = strWhereCond;

                dtMeeting = dv.ToTable("dtMeeting");

                ViewState["dtMeeting"] = dtMeeting;
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadMeetings", ex);
            }
            finally
            {

            }
        }
        #endregion
        
        #region BindGridView
        private void BindGridView()
        {
            grvMeeting.DataSource = (DataTable)ViewState["dtMeeting"];
            grvMeeting.DataBind();
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            grvMeeting.Visible = false;
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtMeeting"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtMeeting"]);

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
            grvMeeting.Visible = true;
            LoadMeetings();
            BindGridView();
        }
        #endregion
    }
}
