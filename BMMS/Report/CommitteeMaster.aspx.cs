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
    public partial class CommitteeMaster : System.Web.UI.Page
    {
        private string className = "CommitteeMaster";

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
                LoadStatus();
                BindCommittee();
            }
        }
        #endregion

        #region LoadCommittee
        public void LoadCommittee()
        {
            DataTable dtCommittee = new DataTable();
            dtCommittee = CommitteeMgr.GetCommitteeList(1);

            Common.LoadDDLwithAll(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
        }
        #endregion

        #region LoadStatus
        private void LoadStatus()
        {
            try
            {
                DataTable dtStatus = new DataTable();
                dtStatus = SysCodeMgr.GetSysCodeSetting("Status");

                Common.LoadDDLwithAll(ddlStatus, dtStatus, "DisplayName", "SubCode", true);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "BindGridView", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region BindCommittee
        private void BindCommittee()
        {
            try
            {
                DataTable dtCommittee = new DataTable();

                string strCommittee = ddlCommittee.SelectedValue.ToString();
                string strStatus = ddlStatus.SelectedValue.ToString();
                string strWhereCond = string.Empty;

                dtCommittee = CommitteeMgr.GetCommitteeList(1);


                if (strCommittee == "All" && strStatus == "All")
                    strWhereCond = "1=1";

                if (strCommittee == "All" && strStatus != "All")
                    strWhereCond = "StatusId = " + strStatus;

                if (strCommittee != "All" && strStatus == "All")
                    strWhereCond = "CommitteeId = " + strCommittee;

                if (strCommittee != "All" && strStatus != "All")
                    strWhereCond = "CommitteeId = " + strCommittee + " and " + " StatusId = " + strStatus;

                DataView dv = new DataView(dtCommittee);
                dv.RowFilter = strWhereCond;

                dtCommittee = dv.ToTable("dtCommittee");

                // Kept for the header sort (step A1b-1)
                ViewState["DataTable"] = dtCommittee;
                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "BindCommittee", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            grvCommittee.DataSource = (DataTable)ViewState["DataTable"];
            grvCommittee.DataBind();
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["DataTable"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["DataTable"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            grvCommittee.Visible = false;
        }
        #endregion

        #region ddlStatus_SelectedIndexChanged
        protected void ddlStatus_SelectedIndexChanged(object sender, EventArgs e)
        {
            grvCommittee.Visible = false;
        }
        #endregion

        #region btnSubmit_Click
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            grvCommittee.Visible = true;
            BindCommittee();
        }
        #endregion
        
    }
}
