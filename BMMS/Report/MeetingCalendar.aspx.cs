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
            MsgHide();

            try
            {
                // Step SX4 (R17): a date box without a valid date lists nothing and says which one (was the error page)
                DateTime FromDate, ToDate;
                if (!Common.TryReadDate(txtFromDate.Text, out FromDate))
                {
                    NoList(Common.DateNotValidMessage("From Date", "nothing was listed"));
                    return;
                }
                if (!Common.TryReadDate(txtToDate.Text, out ToDate))
                {
                    NoList(Common.DateNotValidMessage("To Date", "nothing was listed"));
                    return;
                }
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

        #region NoList, MsgDisplay, MsgHide (step SX4, R17)
        // Step SX4 (R17): no list (the grid hidden, no rows kept) and the message
        private void NoList(string Message)
        {
            ViewState["dtMeeting"] = null;
            grvMeetingCalendar.Visible = false;
            MsgDisplay(Message);
        }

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
