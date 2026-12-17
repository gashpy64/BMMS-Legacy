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
    public partial class SittingFees : System.Web.UI.Page
    {
        private string className = "SittingFees";

        // Step SX4 (R8, owner Q4): the texts of the former alert() pop-ups, unchanged, now in the page's message block
        private const string NoRecordMessage = "No such record found";
        private const string SelectDesignationMessage = "Please select Designation Name.";

        #region Page_Load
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
                MsgHide();

                if (System.DateTime.Now.Month <= 3)
                {
                    txtFromDate.Text = "01-Apr-" + System.DateTime.Now.AddYears(-1).ToString("yyyy");
                    txtToDate.Text = "31-Mar-" + System.DateTime.Now.ToString("yyyy");
                }
                else
                {
                    txtFromDate.Text = "01-Apr-" + System.DateTime.Now.ToString("yyyy");
                    txtToDate.Text = "31-Mar-" + System.DateTime.Now.AddYears(1).ToString("yyyy");
                }
                pnlIndividual.Visible = false;
                pnlDesignation.Visible = false;
                pnlConsolidated.Visible = false;

                pnlIndividual.Visible = true;
                LoadMember();
            }
        }
        #endregion

        #region btnGenerateReport_Click
        protected void btnGenerateReport_Click(object sender, EventArgs e)
        {
            MsgHide();

            try
            {
                // Built in memory and opened by ViewReport.aspx?pdf=1; nothing is written to ~/Files/PDF (step 26).
                // Two pop-ups of the same user at once: the last one built wins.
                byte[] pdf = null;
                string name = string.Empty;

                switch (rdoReportType.SelectedValue)
                {
                    case "Individual":
                        pdf = GenerateIndividualReport();
                        name = "SittingFees_Individual";
                        break;
                    case "Designation":
                        pdf = GenerateDesignationReport();
                        name = "SittingFees_Designation";
                        break;
                    case "Consolidated":
                        pnlConsolidated.Visible = true;
                        pdf = GenerateConsolidatedReport();
                        name = "SittingFees_Consolidated";
                        break;
                }

                if (pdf != null)
                {
                    Session["ReportPdf"] = pdf;
                    Session["ReportPdfName"] = name;
                    // Step SX4 (R5): the report kind names only a Minutes or Followup report; this one is not
                    Session.Remove("ViewReportKind");
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(825,500,'ViewReport.aspx?pdf=1','Report');", true);
                }
            }
            catch (Exception ex)
            {
                BMMSBAL.Utilities.GoToErrPage(className, "btnGenerateReport_Click", ex);
            }
        }
        #endregion

        #region ShowIndicTextMessage
        // Sitting Fees has no Word export or Print view; the PDF is not made (step U1b). Step SX4 (R8): in the message
        // block, the same text
        private void ShowIndicTextMessage()
        {
            MsgDisplay(PdfFonts.IndicTextMessageFor("Sitting Fees has no Word export, so this report cannot be made"));
        }
        #endregion

        #region TryReadDates (step SX4, R17)
        // Step SX4 (R17): From Date and To Date read without an exception; a value that is not a date shows
        // "[field] is not a valid date, so [outcome]. ..." in the message block and returns false (nothing is read)
        private bool TryReadDates(string Outcome, out DateTime FromDate, out DateTime ToDate)
        {
            ToDate = DateTime.MinValue;
            if (!Common.TryReadDate(txtFromDate.Text, out FromDate))
            {
                MsgDisplay(Common.DateNotValidMessage("From Date", Outcome));
                return false;
            }
            if (!Common.TryReadDate(txtToDate.Text, out ToDate))
            {
                MsgDisplay(Common.DateNotValidMessage("To Date", Outcome));
                return false;
            }
            return true;
        }
        #endregion

        #region MsgDisplay, MsgHide (step SX4, R8)
        // Plain text, HTML-encoded here (the texts are fixed, a member name may be part of one)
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

        #region RefusedTwoFinancialYears
        // Step SF2: Individual and Designation print the financial year of the period, so a period of two
        // financial years is refused with a pop-up, before anything is read or built (Consolidated prints dates only)
        private bool RefusedTwoFinancialYears(DateTime FromDate, DateTime ToDate)
        {
            if (PDF_Reports.IsWithinOneFinancialYear(FromDate, ToDate))
                return false;

            MsgDisplay(PDF_Reports.FinancialYearSpanMessage);   // step SX4 (R8): the message block
            return true;
        }
        #endregion

        #region GenerateIndividualReport
        public byte[] GenerateIndividualReport()
        {

            // Step SX4 (R17): the dates first; a list emptied by a date that is not a date gives the date message, not
            // an error page
            DateTime FromDate, ToDate;
            if (!TryReadDates("no report was made", out FromDate, out ToDate))
                return null;

            int MemberId;
            if (!int.TryParse(ddlMember.SelectedValue, out MemberId))
            {
                MsgDisplay(NoRecordMessage);
                return null;
            }

            if (RefusedTwoFinancialYears(FromDate, ToDate))
                return null;

            DataTable dtMember = new DataTable();

            if (MemberId == -1)
                dtMember = AttendanceMgr.GetAttendanceMembersByDesignId(-1, FromDate, ToDate);
            else
                dtMember = MemberMgr.GetMemberDTbyMemberId(MemberId);

            // No member, or no sitting fee in the period: the same message as Designation and Consolidated (step 26)
            byte[] pdf = null;

            if (dtMember.Rows.Count > 0)
            {
                // Tamil or Hindi text: no PDF (step U1b)
                if (PDF_Reports.SittingFeeIndividualHasIndicText(dtMember, FromDate, ToDate, txtAuthorizedPersionName.Text.Trim(), txtAuthorizedPersionDesign.Text.Trim()))
                {
                    ShowIndicTextMessage();
                    return null;
                }

                pdf = PDF_Reports.GenerateSittingFeeIndividual(dtMember, FromDate, ToDate, txtAuthorizedPersionName.Text.Trim(), txtAuthorizedPersionDesign.Text.Trim());
            }

            if (pdf == null)
                MsgDisplay(NoRecordMessage);   // step SX4 (R8)

            return pdf;
        }
        #endregion

        #region GenerateDesignationReport
        // The PDF bytes; null when there is nothing to print (a message is shown instead)
        public byte[] GenerateDesignationReport()
        {

            int DesignationId = int.Parse(ddlDesignation.SelectedValue.ToString());
            DateTime FromDate, ToDate;
            if (!TryReadDates("no report was made", out FromDate, out ToDate))   // step SX4 (R17)
                return null;

            if (RefusedTwoFinancialYears(FromDate, ToDate))
                return null;

            DataTable dtDesignation = new DataTable();

            if (DesignationId == 0)
                MsgDisplay(SelectDesignationMessage);   // step SX4 (R8)
            else
            {
                dtDesignation = AttendanceMgr.GetAttendanceMembersByDesignId(DesignationId, FromDate, ToDate);

                // Tamil or Hindi text: no PDF (step U1b)
                if (dtDesignation.Rows.Count > 0
                    && (PdfFonts.HasIndicText(dtDesignation, "MemberName", "DesignationName")
                        || PdfFonts.HasIndicText(txtAuthorizedPersionName.Text, txtAuthorizedPersionDesign.Text) || PdfFonts.OrganisationHasIndicText()))
                    ShowIndicTextMessage();
                else if (dtDesignation.Rows.Count > 0)
                    return PDF_Reports.GenerateSittingFeeDesignation(dtDesignation, FromDate, ToDate, txtAuthorizedPersionName.Text.Trim(), txtAuthorizedPersionDesign.Text.Trim());
                else
                    MsgDisplay(NoRecordMessage);   // step SX4 (R8)
            }

            return null;
        }
        #endregion

        #region GenerateConsolidatedReport
        // The PDF bytes; null when there is nothing to print (a message is shown instead)
        public byte[] GenerateConsolidatedReport()
        {

            int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());
            DateTime FromDate, ToDate;
            if (!TryReadDates("no report was made", out FromDate, out ToDate))   // step SX4 (R17)
                return null;

            DataTable dtMeeting = new DataTable();
            DataTable dtMember = new DataTable();
            DataTable dtTemp = new DataTable();

            dtMeeting = MeetingMgr.GetMeetingByFromToDate(CommitteeId, FromDate, ToDate);
            dtTemp = CommitteeMemberMgr.GetCommitteeMemberList();

            dtMember = dtTemp.DefaultView.ToTable(true, "MemberId", "MemberName");

            // Tamil or Hindi text: no PDF (step U1b); the Meeting No. is printed too (step SF1)
            if (dtMeeting.Rows.Count > 0
                && (PdfFonts.HasIndicText(dtMeeting, "CommitteeName", "MeetingNo", "Place") || PdfFonts.HasIndicText(dtMember, "MemberName")
                    || PdfFonts.OrganisationHasIndicText()))
                ShowIndicTextMessage();
            else if (dtMeeting.Rows.Count > 0)
                return PDF_Reports.GenerateSittingFeeConsolidated(dtMeeting, dtMember, FromDate, ToDate, txtAuthorizedPersionName.Text.Trim(), txtAuthorizedPersionDesign.Text.Trim());
            else
                MsgDisplay(NoRecordMessage);   // step SX4 (R8)

            return null;
        }
        #endregion

        #region LoadMember
        // The members with a sitting fee in the period of the date boxes. Step SX4 (R17): a date that is not a date
        // leaves the list empty with the message (was an unhandled error). Step SX4 (R6): the member chosen before stays
        // chosen when the new list still has him; otherwise "- All -" is chosen and the message says so.
        public void LoadMember()
        {
            string chosenValue = ddlMember.SelectedValue;
            string chosenName = ddlMember.SelectedItem != null ? ddlMember.SelectedItem.Text : string.Empty;

            DateTime FromDate, ToDate;
            if (!TryReadDates("the Member list was not read", out FromDate, out ToDate))
            {
                ddlMember.Items.Clear();
                return;
            }

            DataTable dtMember = new DataTable();
            dtMember = AttendanceMgr.GetAttendanceMembersByDesignId(-1, FromDate, ToDate);

            Common.LoadDDLwithAllNew(ddlMember, dtMember, "MemberName", "MemberId", true);

            if (chosenValue != string.Empty && chosenValue != "-1")
            {
                ListItem still = ddlMember.Items.FindByValue(chosenValue);
                if (still != null)
                    ddlMember.SelectedValue = chosenValue;
                else
                    MsgDisplay(chosenName + " has no sitting fee from " + FromDate.ToString("dd-MMM-yyyy") + " to "
                        + ToDate.ToString("dd-MMM-yyyy") + ", so the Member list shows - All - instead.");
            }
        }
        #endregion

        #region txtDate_TextChanged (step SX4, R6)
        // Step SX4 (R6): From Date or To Date changed (the calendar raises the change): with Individual, the Member list
        // is read for the new period
        protected void txtDate_TextChanged(object sender, EventArgs e)
        {
            MsgHide();
            if (pnlIndividual.Visible)
                LoadMember();
        }
        #endregion

        #region LoadDesignation
        public void LoadDesignation()
        {
            DataTable dtDesignation = new DataTable();
            dtDesignation = DesignationMgr.GetDesignationList(1);

            Common.LoadDropdownlist(ddlDesignation, dtDesignation, "DesignationName", "DesignationId", true);
        }
        #endregion


        #region LoadCommittee
        public void LoadCommittee()
        {
            DataTable dtCommittee = new DataTable();
            dtCommittee = CommitteeMgr.GetCommitteeList(1);

            Common.LoadDDLwithAllNew(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
        }
        #endregion


        #region rdoReportType_SelectedIndexChanged
        protected void rdoReportType_SelectedIndexChanged(object sender, EventArgs e)
        {
            MsgHide();
            pnlIndividual.Visible = false;
            pnlDesignation.Visible = false;
            pnlConsolidated.Visible = false;

            switch (rdoReportType.SelectedValue)
            {
                case "Individual":
                    btnGenerateReport.Visible = true;
                    pnlIndividual.Visible = true;
                    LoadMember();
                    break;
                case "Designation":
                    btnGenerateReport.Visible = false;
                    pnlDesignation.Visible = true;
                    LoadDesignation();
                    break;
                case "Consolidated":
                    btnGenerateReport.Visible = true;
                    pnlConsolidated.Visible = true;
                    LoadCommittee();
                    break;
            }
        }
        #endregion

        #region ddlDepartment_SelectedIndexChanged
        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {

        }
        #endregion

        #region ddlMember_SelectedIndexChanged
        protected void ddlMember_SelectedIndexChanged(object sender, EventArgs e)
        {

        }
        #endregion

        #region ddlDesignation_SelectedIndexChanged
        protected void ddlDesignation_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlDesignation.SelectedValue.ToString() == "0")
                btnGenerateReport.Visible = false;
            else
                btnGenerateReport.Visible = true;
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {

        }
        #endregion

    }
}
