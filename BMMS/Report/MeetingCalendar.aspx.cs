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
    public partial class MeetingCalendar : System.Web.UI.Page
    {
        private string className = "MeetingCalendar";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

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
                LoadMeetings();
                BindGridView();
            }
           
        }


        #region LoadMeetings
        // Step SF2: reads and filters the list in the Sort Option order and keeps it for the header sort;
        // BindGridView shows it
        private void LoadMeetings()
        {
            try
            {

                DateTime FromDate = Convert.ToDateTime(txtFromDate.Text);
                DateTime ToDate = Convert.ToDateTime(txtToDate.Text);
                string SortOption = rdoSortOption.Text.Trim();
                string strSortOption = string.Empty;
                string strWhereCond = string.Empty;

                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingList();

                strWhereCond = "MeetingDate >= '" + FromDate + "' AND MeetingDate <= '" + ToDate + "'";

                if (SortOption == "Committee")
                    strSortOption = "CommitteeCode, MeetingDate";

                if (SortOption == "MeetingDate")
                    strSortOption = "MeetingDate";

                DataView dv = new DataView(dtMeeting);
                dv.RowFilter = strWhereCond;
                dv.Sort = strSortOption;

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
            grvMeetingCalendar.DataSource = (DataTable)ViewState["dtMeeting"];
            grvMeetingCalendar.DataBind();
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
            grvMeetingCalendar.Visible = true;
            LoadMeetings();
            BindGridView();
        }
        #endregion
    }
}
