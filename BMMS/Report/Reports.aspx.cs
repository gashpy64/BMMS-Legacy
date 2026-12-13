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
using iTextSharp.text;
using iTextSharp.text.pdf;
using System.IO;

namespace BMMS.Report
{
    public partial class Reports : System.Web.UI.Page
    {
        private string reportCode = "Reports";

        // Step RA1b: the Minutes report in every minutes status (Controller and Management), decided in Page_Load
        // from the role read from the database for every request; never from the address or ViewState
        private bool allStatus = false;
        private int allStatusReason = 0;

        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): the Reason of the report procedure GetReportDetails called (every
        // report reads one with the acting user now); 0 when allowed, 8 or 4 when refused (then no rows)
        private int reportReason = 0;

        // Step SX4 (R11): the files the Agenda Details PDF had to leave out ("agenda [no] ([what])"), for the message
        private System.Collections.Generic.List<string> leftOutFiles = new System.Collections.Generic.List<string>();

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1b: the report code decides who may open the page, checked on the server with the role read
            // from the database: Minutes for the Controller, the Manager and Management; the other three reports for
            // the Controller and the Manager only; any other code (or none) is refused
            string rc = Request.QueryString["rc"];
            if (rc != "minutes" && rc != "minutes_extract" && rc != "agenda_summary" && rc != "agenda_details")
                BMMS.Security.PageAccessModule.RefuseRequest("unknown report code");
            if (rc == "minutes")
                BMMS.Security.PageAccessModule.RequireRole("controller", "manager", "mgmt");
            else
                BMMS.Security.PageAccessModule.RequireRole("controller", "manager");
            allStatus = rc == "minutes" && BMMS.Security.PageAccessModule.HasRole("controller", "mgmt");

            ViewState["reportCode"] = rc;
            reportCode = rc;

            Common.InitSetup(reportCode);

            switch (reportCode)
            {
                case "minutes":
                    lblPageHeader.Text = "Minutes";
                    break;
                case "minutes_extract":
                    lblPageHeader.Text = "Minutes Extract";
                    break;
                case "agenda_summary":
                    lblPageHeader.Text = "Agenda Summary";
                    break;
                case "agenda_details":
                    lblPageHeader.Text = "Agenda Details";
                    break;

            }

            // Step SX9 (D2): "Sort by" for Agenda Summary and Agenda Details only; Agenda No is selected every time the page
            // opens (the markup default; the choice is not kept between visits)
            pnlSortBy.Visible = IsAgendaReport();

            if (!IsPostBack)
            {
                LoadCommittee();
                LoadDepartment();

                MeetingNoSearchChanged();

            }
            else if (Session["RoleCode"].ToString() == "manager" && ddlDepartment.Enabled)
            {
                // Step SX10 (G7): the "(inactive)" marks of the Department filter follow a fresh read on every postback
                // (a read that throws goes to the error log; the marks stay and the postback goes on)
                try
                {
                    int departmentReason;
                    DataTable dtMine = DepartmentMgr.GetManagerDepartments(int.Parse(Session["UserId"].ToString()), out departmentReason);
                    if (departmentReason == 0)
                        DepartmentMgr.RefreshManagerDepartmentTexts(ddlDepartment, dtMine);
                }
                catch (System.Threading.ThreadAbortException)
                {
                    throw;
                }
                catch (Exception ex)
                {
                    Utilities.WriteErrorLog("Reports", "Page_Load (department marks)", ex.ToString());
                }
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

        #region LoadDepartment
        public void LoadDepartment()
        {
            // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): a Manager chooses among his departments (fn_ManagerDepartments,
            // read in the database), "All my departments" first; the home department marked, an inactive one too. The
            // report procedures check the chosen department again with the acting user, so a posted value is never
            // trusted. Before, the drop-down was fixed to Users.DepartmentId. The other roles are unchanged.
            if (Session["RoleCode"].ToString() == "manager")
            {
                int departmentReason;
                DataTable dtMine = DepartmentMgr.GetManagerDepartments(int.Parse(Session["UserId"].ToString()), out departmentReason);

                ddlDepartment.Items.Clear();
                ddlDepartment.Items.Add(new System.Web.UI.WebControls.ListItem(DepartmentMgr.AllMyDepartmentsText, "-1"));
                if (departmentReason == 0)
                    foreach (DataRow row in dtMine.Rows)
                        ddlDepartment.Items.Add(new System.Web.UI.WebControls.ListItem(DepartmentMgr.ManagerDepartmentText(row), Convert.ToString(row["DepartmentId"])));
                ddlDepartment.SelectedIndex = 0;
                ddlDepartment.Enabled = departmentReason == 0;

                // Step UD1c review: the departments could not be read (session no longer valid, or no longer a Manager):
                // the page says so and offers no report
                if (departmentReason != 0)
                {
                    MsgDisplay(ReportsMgr.ReportRefusedMessage(departmentReason));
                    btnView.Enabled = false;
                    btnGenerateReport.Enabled = false;
                }
            }
            else
            {
                DataTable dtDepartment = new DataTable();
                dtDepartment = DepartmentMgr.GetDepartmentList(1);

                Common.LoadDDLwithAllNew(ddlDepartment, dtDepartment, "DepartmentName", "DepartmentId", true);

                ddlDepartment.Text = "All";
                ddlDepartment.Enabled = true;
            }
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewReport.Visible = false;

            MeetingNoSearchChanged();
            SubjectNoSearchChanged();
        }
        #endregion

        #region MeetingNoSearchChanged
        private void MeetingNoSearchChanged()
        {
            pnlViewReport.Visible = false;

            int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());

            rdoSubjectNoSearch.Enabled = false;
            ddlSubjectNoFrom.Items.Clear();
            ddlSubjectNoTo.Items.Clear();
            ddlSubjectNoFrom.Enabled = false;
            ddlSubjectNoTo.Enabled = false;

            pnlMeetingNoParticular.Visible = true;
            pnlMeetingNoBetween.Visible = false;
            ddlMeetingNo.Enabled = false;

            if (CommitteeId <= 0)
            {
                rdoMeatingNoSearch.Enabled = false;
            }
            else
            {
                rdoMeatingNoSearch.Enabled = true;
                if (rdoMeatingNoSearch.SelectedValue == "0")
                {
                    ddlMeetingNo.Enabled = true;

                    DataTable dtMeetingNo = GetReportMeetings(CommitteeId);
                    Common.LoadDDLwithAllNew(ddlMeetingNo, dtMeetingNo, "MeetingNo", "MeetingId", true);

                    if (dtMeetingNo.Rows.Count > 0)
                        ddlMeetingNo.SelectedIndex = 0;

                    if (IsMinutesReport() && dtMeetingNo.Rows.Count <= 0)
                        MsgDisplay(EmptyMinutesListMessage());

                }
                if (rdoMeatingNoSearch.SelectedValue == "1")
                {
                    pnlMeetingNoParticular.Visible = false;
                    pnlMeetingNoBetween.Visible = true;
                    ddlMeetingNoFrom.Enabled = true;
                    ddlMeetingNoTo.Enabled = true;

                    DataTable dtMeetingNo = GetReportMeetings(CommitteeId);
                    Common.LoadDDLwithAllNew(ddlMeetingNoFrom, dtMeetingNo, "MeetingNo", "MeetingId", false);
                    Common.LoadDDLwithAllNew(ddlMeetingNoTo, dtMeetingNo, "MeetingNo", "MeetingId", false);

                    if (dtMeetingNo.Rows.Count > 0)
                    {
                        ddlMeetingNoFrom.SelectedIndex = 0;
                        ddlMeetingNoTo.SelectedIndex = ddlMeetingNoTo.Items.Count - 1;
                    }

                    if (IsMinutesReport() && dtMeetingNo.Rows.Count <= 0)
                        MsgDisplay(EmptyMinutesListMessage());
                }
            }
        }
        #endregion

        #region IsMinutesReport
        // Minutes and Minutes Extract: only meetings with finalized or confirmed minutes (BMMS-Fix-MinutesGating-Step22.sql)
        private bool IsMinutesReport()
        {
            return reportCode == "minutes" || reportCode == "minutes_extract";
        }

        // Step SX9: Agenda Summary and Agenda Details, the two reports with "Sort by"
        private bool IsAgendaReport()
        {
            return reportCode == "agenda_summary" || reportCode == "agenda_details";
        }
        #endregion

        #region GetReportMeetings
        // The meeting lists: finalized or confirmed meetings for the minutes reports, every meeting for the agenda reports
        private DataTable GetReportMeetings(int CommitteeId)
        {
            // Step RA1b: the Controller's and Management's Minutes report lists every meeting that has minutes rows,
            // in any status (BMMS-Fix-ReportAccess-Step41.sql); a refusal (Reason 8 or 4) gives an empty list
            if (allStatus)
                return ReportsMgr.GetMinutesReportMeetingsAllStatus(CommitteeId, int.Parse(Session["UserId"].ToString()), out allStatusReason);

            if (IsMinutesReport())
                return MeetingMgr.GetMinutesReportMeetings(CommitteeId);

            return MeetingMgr.GetMeetingByCommitteeId(CommitteeId);
        }
        #endregion

        #region EmptyMinutesListMessage
        // Step RA1b: the message for an empty meeting list of the Minutes reports
        private string EmptyMinutesListMessage()
        {
            if (!allStatus)
                return MeetingChangeReason.NoMinutesFinalizedMessage;
            if (allStatusReason != 0)
                return ReportsMgr.ReportRefusedMessage(allStatusReason);
            return ReportsMgr.NoMeetingsWithMinutesMessage;
        }
        #endregion

        #region StatusMarkText
        // Step RA1b: the Minutes status column of the grid (the every-status report only)
        protected string StatusMarkText(object DataItem)
        {
            DataRowView row = DataItem as DataRowView;
            return row == null ? string.Empty : HttpUtility.HtmlEncode(ReportsMgr.StatusMarkOf(row.Row));
        }
        #endregion

        #region ddlMeetingNo_SelectedIndexChanged
        protected void ddlMeetingNo_SelectedIndexChanged(object sender, EventArgs e)
        {
            SubjectNoSearchChanged();
        }
        #endregion

        #region SubjectNoSearchChanged
        private void SubjectNoSearchChanged()
        {
            pnlViewReport.Visible = false;

            int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());
            int DepartmentId = int.Parse(ddlDepartment.SelectedValue.ToString());

            if (CommitteeId > 0 && ddlMeetingNo.SelectedIndex > 0)
            {
                rdoSubjectNoSearch.Enabled = true;

                if (rdoSubjectNoSearch.SelectedValue == "0")
                {
                    ddlSubjectNoFrom.Items.Clear();
                    ddlSubjectNoTo.Items.Clear();
                    ddlSubjectNoFrom.Enabled = false;
                    ddlSubjectNoTo.Enabled = false;
                }
                if (rdoSubjectNoSearch.SelectedValue == "1")
                {
                    ddlSubjectNoFrom.Items.Clear();
                    ddlSubjectNoTo.Items.Clear();
                    ddlSubjectNoFrom.Enabled = true;
                    ddlSubjectNoTo.Enabled = true;

                    int MeetingId = int.Parse(ddlMeetingNo.SelectedValue.ToString());

                    // Step UD1c: read with the acting user (a Manager: only his departments' subject numbers)
                    int subjectReason;
                    DataTable dtSubjectNo = ReportsMgr.GetReportSubjectNos(int.Parse(Session["UserId"].ToString()), MeetingId, DepartmentId, out subjectReason);
                    if (subjectReason != 0)
                    {
                        // Step UD1c review: no subject numbers to choose from; the From / To lists stay off
                        MsgDisplay(ReportsMgr.ReportRefusedMessage(subjectReason));
                        ddlSubjectNoFrom.Enabled = false;
                        ddlSubjectNoTo.Enabled = false;
                    }

                    Common.LoadDDLwithAll(ddlSubjectNoFrom, dtSubjectNo, "SubjectNo", "SubjectNo", false);
                    Common.LoadDDLwithAll(ddlSubjectNoTo, dtSubjectNo, "SubjectNo", "SubjectNo", false);

                    if (dtSubjectNo.Rows.Count > 0)
                    {
                        ddlSubjectNoFrom.SelectedIndex = 0;
                        ddlSubjectNoTo.SelectedIndex = ddlSubjectNoTo.Items.Count - 1;
                    }
                }
            }

        }
        #endregion

        #region ddlDepartment_SelectedIndexChanged
        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {

            SubjectNoSearchChanged();
        }
        #endregion

        #region rdoMeatingNoSearch_SelectedIndexChanged
        protected void rdoMeatingNoSearch_SelectedIndexChanged(object sender, EventArgs e)
        {
            MeetingNoSearchChanged();
        }
        #endregion

        #region rdoSubjectNoSearch_SelectedIndexChanged
        protected void rdoSubjectNoSearch_SelectedIndexChanged(object sender, EventArgs e)
        {
            SubjectNoSearchChanged();
        }
        #endregion

        private const string SortChangedMessage = "Sort order changed. Press View to list the items.";

        #region ddlSortBy_SelectedIndexChanged
        // Step SX9: a list already shown is in the old order; it is hidden, so the page never shows an order other than the
        // one Generate prints (View shows it again). The focus stays on Sort by.
        // Step SX10 (W8, owner W-D2): the change is said on the page; no automatic refresh (the Warning look, C6).
        // Gate B (G3): only when a list was shown before the change; with no list shown nothing on the page changes.
        protected void ddlSortBy_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (pnlViewReport.Visible)
            {
                MsgHide();
                pnlViewReport.Visible = false;
                MsgDisplay(SortChangedMessage, MessageKind.Warning);
            }
            ScriptManager.GetCurrent(this).SetFocus(ddlSortBy.ClientID);
        }
        #endregion


        #region CheckValidataion
        private bool CheckValidataion()
        {
            bool result = true;

            try
            {
                if (ddlCommittee.SelectedValue.ToString() == "0")
                {
                    MsgDisplay("Select committee name.");
                    ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                    result = false;
                }
                else if (IsMinutesReport())
                {
                    // Minutes and Minutes Extract only after Finalize Minutes (BMMS-Fix-MinutesGating-Step22.sql);
                    // the procedure leaves the other meetings out anyway
                    bool particular = rdoMeatingNoSearch.SelectedValue == "0";

                    if ((particular && ddlMeetingNo.Items.Count <= 1) || (!particular && ddlMeetingNoFrom.Items.Count <= 0))
                    {
                        MsgDisplay(EmptyMinutesListMessage());
                        result = false;
                    }
                    // Step RA1b: the every-status Minutes report (Controller, Management) takes a meeting in any status
                    else if (!allStatus && particular && int.Parse(ddlMeetingNo.SelectedValue) > 0
                             && !MeetingMgr.IsMinutesFinalized(int.Parse(ddlMeetingNo.SelectedValue)))
                    {
                        MsgDisplay(MeetingChangeReason.MinutesNotFinalizedMessage);
                        ScriptManager.GetCurrent(this).SetFocus(ddlMeetingNo.ClientID);
                        result = false;
                    }
                }
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(reportCode, "CheckValidataion", ex.ToString());
            }
            return result;
        }
        #endregion

        #region btnView_Click
        protected void btnView_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewReport.Visible = false;

            if (CheckValidataion())
            {
                pnlViewReport.Visible = true;

                DataTable dtReportDetails = GetReportDetails();

                // Step RA1b: a refusal of the every-status procedure (Reason 8 or 4) shows its message, no grid.
                // Step UD1c: the same for every report procedure (a Manager's department that is not his: Reason 4).
                if (reportReason != 0)
                {
                    pnlViewReport.Visible = false;
                    MsgDisplay(ReportsMgr.ReportRefusedMessage(reportReason));
                    return;
                }

                // Step RA1b: the Minutes status column (last) only in the every-status report
                grvMinutes.Columns[grvMinutes.Columns.Count - 1].Visible = allStatus;
                // Step SX9: in the order of the report (the grid has no header sort since step SX9; step SF2 kept the rows
                // in ViewState for that sort, which is no longer needed)
                grvMinutes.DataSource = dtReportDetails;
                grvMinutes.DataBind();
            }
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


        #region btnGenerateReport_Click
        protected void btnGenerateReport_Click(object sender, EventArgs e)
        {
            if (CheckValidataion())
            {
                try
                {
                    MsgHide();
                    DataTable dtReportsDetails = new DataTable();
                    dtReportsDetails = GetReportDetails();

                    if (reportReason != 0)
                    {
                        // Step RA1b: the every-status procedure refused (Reason 8 or 4); step UD1c: any report procedure
                        MsgDisplay(ReportsMgr.ReportRefusedMessage(reportReason));
                    }
                    else if (dtReportsDetails.Rows.Count <= 0)
                    {
                        MsgDisplay(Session["NoRecord"].ToString());
                        ScriptManager.GetCurrent(this).SetFocus(ddlMeetingNoFrom.ClientID);
                    }
                    else
                    {
                        GenReport(dtReportsDetails);
                    }
                }
                catch (Exception ex)
                {
                    BMMSBAL.Utilities.GoToErrPage(reportCode, "btnGenerateReport_Click", ex);
                }
            }
        }
        #endregion



        #region GetReportDetails
        private DataTable GetReportDetails()
        {
            DataTable dtReportsDetails = null;
            dtReportsDetails = new DataTable();

            int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString().Trim());
            int DepartmentId = int.Parse(ddlDepartment.SelectedValue.ToString().Trim());

            int MeetingNoSearch = int.Parse(rdoMeatingNoSearch.SelectedValue.ToString().Trim());

            int MeetingId = 0;
            int FromMeetingId = 0;
            int ToMeetingId = 0;

            if (MeetingNoSearch == 0)
                MeetingId = int.Parse(ddlMeetingNo.SelectedValue.ToString().Trim());

            if (MeetingNoSearch == 1)
            {
                FromMeetingId = int.Parse(ddlMeetingNoFrom.SelectedValue.ToString().Trim());
                ToMeetingId = int.Parse(ddlMeetingNoTo.SelectedValue.ToString().Trim());
            }

            int SubjectNoSearch = int.Parse(rdoSubjectNoSearch.SelectedValue.ToString().Trim());
            int FromSubjectNo = 0;
            int ToSubjectNo = 0;

            if (SubjectNoSearch == 1)
            {
                if (ddlSubjectNoFrom.Items.Count > 0)
                {
                    FromSubjectNo = int.Parse(ddlSubjectNoFrom.SelectedValue.ToString().Trim());
                    ToSubjectNo = int.Parse(ddlSubjectNoTo.SelectedValue.ToString().Trim());
                }
            }

            reportCode = ViewState["reportCode"].ToString();

            // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): every report reads a procedure with the acting user; the
            // procedure limits the rows by the role and a Manager's departments. Print, PDF and Word are built from these rows.
            int actingUserId = int.Parse(Session["UserId"].ToString());
            reportReason = 0;

            // Step SX9 (D2, D5): the sort of Agenda Summary and Agenda Details, from the fixed list of ReportsMgr; a value
            // not in it is refused here (Reason 47, no rows) and the procedure checks the number again
            int sortBy = 0;
            if (IsAgendaReport() && !ReportsMgr.TryGetReportSort(ddlSortBy.SelectedValue, out sortBy))
            {
                reportReason = ReportsMgr.ReportSortRefusedReason;
                return dtReportsDetails;
            }

            switch (reportCode)
            {
                case "minutes":
                    // Step RA1b: every minutes status for the Controller and Management (BMMS-Fix-ReportAccess-Step41.sql)
                    if (allStatus)
                    {
                        dtReportsDetails = ReportsMgr.GetMinutesReportAllStatus(CommitteeId, DepartmentId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId,
                            SubjectNoSearch, FromSubjectNo, ToSubjectNo, actingUserId, out allStatusReason);
                        reportReason = allStatusReason;
                    }
                    else
                        dtReportsDetails = ReportsMgr.GetMinutesReport(actingUserId, CommitteeId, DepartmentId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId,
                            SubjectNoSearch, FromSubjectNo, ToSubjectNo, out reportReason);
                    break;
                case "minutes_extract":
                    dtReportsDetails = ReportsMgr.GetMinutesExtractReport(actingUserId, CommitteeId, DepartmentId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId,
                        SubjectNoSearch, FromSubjectNo, ToSubjectNo, out reportReason);
                    break;
                case "agenda_summary":

                    if (MeetingNoSearch == 1 || (MeetingNoSearch == 0 && MeetingId <= 0))
                        dtReportsDetails = ReportsMgr.GetAgendaSummaryFullReport(actingUserId, CommitteeId, DepartmentId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId,
                            SubjectNoSearch, FromSubjectNo, ToSubjectNo, sortBy, out reportReason);
                    else
                        dtReportsDetails = ReportsMgr.GetAgendaSummaryReport(actingUserId, CommitteeId, DepartmentId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId,
                            SubjectNoSearch, FromSubjectNo, ToSubjectNo, sortBy, out reportReason);
                    break;
                case "agenda_details":
                    dtReportsDetails = ReportsMgr.GetAgendaDetailsReport(actingUserId, CommitteeId, DepartmentId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId,
                        SubjectNoSearch, FromSubjectNo, ToSubjectNo, sortBy, out reportReason);
                    break;
            }

            // Step SF2: no longer kept in ViewState["dtReportsDetails"] (nothing read it); View keeps the rows it shows

            return dtReportsDetails;
        }
        #endregion

        #region GenReport
        private void GenReport(DataTable dtReportsDetails)
        {
            reportCode = ViewState["reportCode"].ToString();

            // Step RA1b: which report ViewReport.aspx shows; it lets Management open only its own report kinds. Cleared
            // first and set again only once the report is stored below, so a failed build leaves no kind (refused)
            Session.Remove("ViewReportKind");

            // The PDF file name for ViewReport.aspx (Export to Pdf); the agenda PDFs are built in memory,
            // kept in Session["ReportPdf"] and streamed by ViewReport.aspx?pdf=1, not written to ~/Files/PDF (step 25)
            switch (reportCode)
            {
                case "minutes":
                    Session["ViewReport"] = CreateMinutesReportHTML(dtReportsDetails);
                    Session["ViewReportName"] = "Minutes";
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(" + Common.GetReportSettings("MinutesReport_Width") + ",500,'ViewReport.aspx','Minutes Report');", true);
                    break;
                case "minutes_extract":
                    Session["ViewReport"] = CreateMinutesExtractReportHTML(dtReportsDetails);
                    Session["ViewReportName"] = "MinutesExtract";
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(" + Common.GetReportSettings("MinutesExtractReport_Width") + ",500,'ViewReport.aspx','Minutes Extract Report');", true);
                    break;
                case "agenda_summary":
                    int MeetingNoSearch = int.Parse(rdoMeatingNoSearch.SelectedValue.ToString().Trim());
                    string fromMNO = string.Empty;
                    string toMNO = string.Empty;
                    int MeetingId = 0;

                    if (MeetingNoSearch == 0)
                    {
                        MeetingId = int.Parse(ddlMeetingNo.SelectedValue.ToString().Trim());
                        if (MeetingId <= 0)
                        {
                            fromMNO = ddlMeetingNo.Items[1].Text.ToString();
                            toMNO = ddlMeetingNo.Items[ddlMeetingNo.Items.Count - 1].Text.ToString();
                        }
                    }
                    else if (MeetingNoSearch == 1)
                    {
                        fromMNO = ddlMeetingNoFrom.SelectedItem.Text.ToString().Trim();
                        toMNO = ddlMeetingNoTo.SelectedItem.Text.ToString().Trim();
                    }

                    // Tamil or Hindi text in what the PDF prints: no PDF (step U1b)
                    if (PdfFonts.HasIndicText(dtReportsDetails, "CommitteeName", "MeetingNo", "MeetingTime", "Place", "SubjectNo", "DepartmentName", "ShortText")
                        || PdfFonts.HasIndicText(fromMNO, toMNO) || PdfFonts.OrganisationHasIndicText())
                    {
                        MsgDisplay(PdfFonts.IndicTextMessageFor("use View on this page"));
                        break;
                    }

                    if (MeetingNoSearch == 1 || (MeetingNoSearch == 0 && MeetingId <= 0))
                        Session["ReportPdf"] = CreateAgendaSummaryFullPDF(dtReportsDetails, fromMNO, toMNO);
                    else
                        Session["ReportPdf"] = CreateAgendaSummaryPDF(dtReportsDetails);
                    Session["ReportPdfName"] = "AgendaSummary";

                    ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(1000,600,'ViewReport.aspx?pdf=1','Agenda Summary Report');", true);
                    break;
                case "agenda_details":
                    // Tamil or Hindi text in what the PDF prints: no PDF (step U1b). An agenda text uploaded
                    // as a PDF file is copied page by page and is not checked.
                    if (PdfFonts.HasIndicText(dtReportsDetails, "CommitteeName", "SubjectNo", "SubjectTypeName", "DepartmentName", "ShortText")
                        || AgendaTextHasIndicText(dtReportsDetails) || PdfFonts.OrganisationHasIndicText())
                    {
                        MsgDisplay(PdfFonts.IndicTextMessageFor("use View on this page"));
                        break;
                    }

                    Session["ReportPdf"] = CreateAgendaDetailsPDF(dtReportsDetails);
                    Session["ReportPdfName"] = "AgendaDetails";
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(1000,600,'ViewReport.aspx?pdf=1','Agenda Details Report');", true);

                    // Step SX4 (R11): the report was made; the files left out are named in the message block
                    if (leftOutFiles.Count > 0)
                        MsgDisplay(HttpUtility.HtmlEncode(PDFUtilities.LeftOutFilesMessage("Agenda Details report", leftOutFiles)));
                    break;
            }

            // Step RA1b: the report is stored; now ViewReport.aspx may show it (see above)
            Session["ViewReportKind"] = reportCode;
        }
        #endregion




        #region CreateMinutesReportHTML
        private string CreateMinutesReportHTML(DataTable dtMinutes)
        {
            int MeetingIdFrom = 0;
            int MeetingIdTo = 0;

            if (rdoMeatingNoSearch.SelectedValue == "0")
            {
                MeetingIdFrom = int.Parse(ddlMeetingNo.SelectedValue.ToString().Trim());
                MeetingIdTo = MeetingIdFrom;
            }
            if (rdoMeatingNoSearch.SelectedValue == "1")
            {
                MeetingIdFrom = int.Parse(ddlMeetingNoFrom.SelectedValue.ToString().Trim());
                MeetingIdTo = int.Parse(ddlMeetingNoTo.SelectedValue.ToString().Trim());
            }

            int CommitteeId = int.Parse(ddlCommittee.SelectedValue);

            DataTable dtMeetingList = MeetingMgr.GetMeetingByMeetingNoFromTo(CommitteeId, MeetingIdFrom, MeetingIdTo);

            CommitteeBAL commiteeBal = CommitteeMgr.GetCommitteeByCommitteeId(CommitteeId);
            bool IsBoard = false;
            if (commiteeBal.Board == 1)
                IsBoard = true;

            string htmlTxt = string.Empty;


            try
            {
                for (int i = 0; i < dtMeetingList.Rows.Count; i++)
                {

                    int MeetingId = int.Parse(dtMeetingList.Rows[i]["MeetingId"].ToString());

                    DataTable dtMinutesFilter = new DataTable();

                    DataView dv = new DataView(dtMinutes);
                    dv.RowFilter = "MeetingId = " + MeetingId;
                    dtMinutesFilter = dv.ToTable();

                    if (dtMinutesFilter.Rows.Count > 0)
                    {
                        DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);

                        DataTable dtPresentCommitteeMember = CommitteeMemberMgr.GetPresentCommitteeMemberByCommitteeId(CommitteeId, MeetingId); // MemberMgr.GetMemberByMemberType("Director", CommitteeId, MeetingId);

                        DataTable dtInviteeMember = MeetingMemberMgr.GetMeetingMemberByMeetingIdMemberTypeId(MeetingId, 2);  // 2 for Invitee

                        DataTable dtSpecialInviteeMember = MeetingMemberMgr.GetMeetingMemberByMeetingIdMemberTypeId(MeetingId, 6); // 6 for Special Invitee


                        DataTable dtMeetingChairman = MeetingMgr.GetMeetingChairman(MeetingId);

                        string MeetingChairman = string.Empty;
                        string MeetingChairmanDesign = string.Empty;

                        if (dtMeetingChairman.Rows.Count > 0)
                        {
                            MeetingChairman = dtMeetingChairman.Rows[0]["MeetingChairman"].ToString();
                            MeetingChairmanDesign = dtMeetingChairman.Rows[0]["DesignationName"].ToString();
                        }

                        DataTable dtCompanySecretary = UserMgr.GetCompanySecretary(MeetingId);
                        string CompanySecretary = string.Empty;
                        string CompanySecretaryDesign = string.Empty;

                        if (dtCompanySecretary.Rows.Count > 0)
                        {
                            CompanySecretary = dtCompanySecretary.Rows[0]["CompanySecretary"].ToString();
                            CompanySecretaryDesign = dtCompanySecretary.Rows[0]["DesignationName"].ToString();
                        }

                        htmlTxt += "<div style='font-size:12pt; font-family: Times New Roman; width: " + Common.GetReportSettings("MinutesReport_Width") + "px;'>";

                        if (OrganisationDetails.Current.HeaderLine != string.Empty)
                            htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:11pt; padding-top:10px;'>" + OrganisationDetails.Html(OrganisationDetails.Current.HeaderLine) + "</div>";

                        htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:11pt;'><br /></div>";

                        htmlTxt += "<div style='float:left; width:100%; border-bottom-style:dashed; border-bottom-width:thin'></div>";

                        string para = "Minutes of the  " + BMMSBAL.Utilities.ConvertOrdinalValue(int.Parse(dtMeeting.Rows[0]["MeetingNo"].ToString())) + " meeting of the " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["CommitteeName"].ToString());

                        para += " held on " + Convert.ToDateTime(dtMeeting.Rows[0]["MeetingDate"].ToString()).ToString("dddd") + " the " + BMMSBAL.Utilities.ConvertOrdinalValue(Convert.ToInt32(Convert.ToDateTime(dtMeeting.Rows[0]["MeetingDate"].ToString()).ToString("dd"))) + " " + Convert.ToDateTime(dtMeeting.Rows[0]["MeetingDate"].ToString()).ToString("MMMM yyyy") +
                                    " at " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["MeetingTime"].ToString()) + "Hrs. at " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["Place"].ToString()) + ".</b>";

                        htmlTxt += "<div style='float:left; width:100%; text-align:justify; font-size:12pt;font-weight: bold; padding-top: 5px; padding-bottom: 5px;'>" + para + "</div>";

                        // Step RA1b: the minutes status of this meeting (every-status report: Controller, Management);
                        // a draft also gets the bordered note here and at the end of the meeting
                        string statusMark = ReportsMgr.StatusMarkOf(dtMinutesFilter.Rows[0]);
                        if (statusMark.Length > 0)
                        {
                            htmlTxt += HTML_Report.MinutesStatusLine(statusMark);
                            if (HTML_Report.IsDraftMark(statusMark))
                                htmlTxt += HTML_Report.DraftNote();
                        }

                        htmlTxt += "<div style='float:left; width:100%; border-bottom-style:dashed; border-bottom-width:thin'></div>";

                        //htmlTxt += "<table>";
                        //htmlTxt += "<tr>";
                        //htmlTxt += "<td>";
                        //htmlTxt += "</td>";
                        //htmlTxt += "</tr>";
                        //htmlTxt += "</table>";

                        //htmlTxt += "<br />";

                        htmlTxt += "<table style='float:left; width:100%;'>";

                        htmlTxt += "<tr>";
                        htmlTxt += "<td style='width:40%'>";
                        htmlTxt += "</td>";
                        htmlTxt += "<td style='width:60%'>";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        htmlTxt += "<tr>";
                        htmlTxt += "<td colspan='2'>";
                        htmlTxt += "<b><u>PRESENT</u></b><br />";
                        htmlTxt += "<b><u>Sarvashree</u></b>";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        htmlTxt += "<tr>";
                        htmlTxt += "<td>";
                        htmlTxt += HttpUtility.HtmlEncode(MeetingChairman);
                        htmlTxt += "</td>";
                        htmlTxt += "<td>";

                        if (IsBoard)
                        {
                            if (MeetingChairmanDesign.ToLower().Trim() == "chairman")
                                htmlTxt += "-  Chairman";
                            else
                                htmlTxt += "-  Chairman of the Meeting";
                        }
                        else
                        {
                            if (MeetingChairmanDesign.ToLower().Trim() == "chairman")
                                htmlTxt += "-  Chairman";
                            else
                                htmlTxt += "-  Chairman of the Committee";
                        }

                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        for (int j = 0; j < dtPresentCommitteeMember.Rows.Count; j++)
                        {
                            if (MeetingChairman != dtPresentCommitteeMember.Rows[j]["MemberName"].ToString())
                            {
                                htmlTxt += "<tr>";
                                htmlTxt += "<td>";
                                htmlTxt += HttpUtility.HtmlEncode(dtPresentCommitteeMember.Rows[j]["MemberName"].ToString());
                                htmlTxt += "</td>";

                                htmlTxt += "<td>";
                                if (IsBoard)
                                    htmlTxt += "-  " + HttpUtility.HtmlEncode(dtPresentCommitteeMember.Rows[j]["DesignationName"].ToString());
                                else
                                    htmlTxt += "-  " + HttpUtility.HtmlEncode(dtPresentCommitteeMember.Rows[j]["MemberTypeName"].ToString());
                                htmlTxt += "</td>";
                                htmlTxt += "</tr>";
                            }
                        }

                        htmlTxt += "<tr>";
                        htmlTxt += "<td colspan='2'>";
                        htmlTxt += "<br />";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        // ON INVITATION: the Invitees (type 2, where it exists), then the Special Invitees (type 6),
                        // each in the order tagged (BMMS-Fix-AgendaRouting-Step20.sql)
                        DataTable[] dtInvitationLists = { dtInviteeMember, dtSpecialInviteeMember };
                        int InvitationCount = dtInviteeMember.Rows.Count + dtSpecialInviteeMember.Rows.Count;

                        if (InvitationCount > 0)
                        {
                            htmlTxt += "<tr>";
                            htmlTxt += "<td colspan='2'>";
                            htmlTxt += "<b><u>ON INVITATION</u></b><br />";
                            htmlTxt += "</td>";
                            htmlTxt += "</tr>";
                        }

                        foreach (DataTable dtInvitation in dtInvitationLists)
                        {
                            for (int n1 = 0; n1 < dtInvitation.Rows.Count; n1++)
                            {
                                if (CompanySecretary != dtInvitation.Rows[n1]["MemberName"].ToString())
                                {
                                    htmlTxt += "<tr>";
                                    htmlTxt += "<td>";
                                    htmlTxt += HttpUtility.HtmlEncode(dtInvitation.Rows[n1]["MemberName"].ToString());
                                    htmlTxt += "</td>";
                                    htmlTxt += "<td>";
                                    htmlTxt += "-  " + HttpUtility.HtmlEncode(dtInvitation.Rows[n1]["DesignationName"].ToString());
                                    htmlTxt += "</td>";
                                    htmlTxt += "</tr>";
                                }
                            }
                        }

                        if (InvitationCount > 0)
                        {
                            htmlTxt += "<tr>";
                            htmlTxt += "<td colspan='2'>";
                            htmlTxt += "<br /><br />";
                            htmlTxt += "</td>";
                            htmlTxt += "</tr>";
                        }

                        if (CompanySecretary != string.Empty)
                        {
                            htmlTxt += "<tr>";
                            htmlTxt += "<td colspan='2'>";
                            htmlTxt += "<b><u>IN ATTENDANCE</u></b><br />";
                            htmlTxt += "</td>";
                            htmlTxt += "</tr>";

                            // Every In Attendance member, the first tagged first; the first one also signs below
                            for (int n2 = 0; n2 < dtCompanySecretary.Rows.Count; n2++)
                            {
                                htmlTxt += "<tr>";
                                htmlTxt += "<td>";
                                htmlTxt += HttpUtility.HtmlEncode(dtCompanySecretary.Rows[n2]["CompanySecretary"].ToString());
                                htmlTxt += "</td>";
                                htmlTxt += "<td>";
                                htmlTxt += "-  " + HttpUtility.HtmlEncode(dtCompanySecretary.Rows[n2]["DesignationName"].ToString());
                                htmlTxt += "</td>";
                                htmlTxt += "</tr>";
                            }

                        }

                        htmlTxt += "<tr>";
                        htmlTxt += "<td colspan='2'>";
                        htmlTxt += "<br />";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        htmlTxt += "</table>";



                        for (int k = 0; k < dtMinutesFilter.Rows.Count; k++)
                        {
                            htmlTxt += "<table style='float:left; width:100%;'>";
                            htmlTxt += "<tr>";
                            htmlTxt += "<td valign='top' style='width:5%;'>";
                            htmlTxt += HttpUtility.HtmlEncode(AgendaMgr.SubjectNoText(dtMinutesFilter.Rows[k]["SubjectNo"]));   // step SX4 (S0)
                            htmlTxt += "</td>";
                            htmlTxt += "<td style='width:95%; text-align: justify;'><b>";
                            htmlTxt += HttpUtility.HtmlEncode(dtMinutesFilter.Rows[k]["ShortText"].ToString());
                            htmlTxt += "</b></td>";
                            htmlTxt += "</tr>";
                            //htmlTxt += "<tr>";
                            //htmlTxt += "<td>&nbsp;</td>";
                            //htmlTxt += "<td style='text-align:justify;'>" + Common.ReplaceFont(dtMinutesFilter.Rows[k]["ActualResolution"].ToString().Trim()) + "</td>";
                            //htmlTxt += "</tr>";
                            htmlTxt += "<tr style='height:5px'><td colspan='2'></td>";
                            htmlTxt += "</tr>";
                            htmlTxt += "</table>";

                            //htmlTxt += "<table style='float:left; width:100%;'>";
                            //htmlTxt += "<tr>";
                            //htmlTxt += "<td>&nbsp;</td>";
                            //htmlTxt += "<td style='text-align:justify;'>" + Common.ReplaceFont(dtMinutesFilter.Rows[k]["ActualResolution"].ToString().Trim()) + "</td>";
                            //htmlTxt += "</tr>";
                            //htmlTxt += "</table>";

                            htmlTxt += "<div style='text-align:justify; padding-left:35px;'>";
                            htmlTxt += HTML_Report.ReplaceRichTextFont(HtmlCleaner.Clean(dtMinutesFilter.Rows[k]["ActualResolution"].ToString()));
                            htmlTxt += "</div>";
                            htmlTxt += "<br />";

                        }


                        htmlTxt += "<br />";

                        htmlTxt += "<table style='float:left; width:100%;'>";
                        htmlTxt += "<tr>";
                        htmlTxt += "<td colspan='2' valign='top' style='text-align: center'>";
                        htmlTxt += "THE MEETING ENDED WITH A VOTE OF THANKS TO THE CHAIR.";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        htmlTxt += "<tr>";
                        htmlTxt += "<td colspan='2'>";
                        htmlTxt += "<br /><br /><br />";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";

                        htmlTxt += "<tr>";
                        htmlTxt += "<td style='text-align: center'>";

                        if (CompanySecretary != string.Empty)
                            htmlTxt += "(" + HttpUtility.HtmlEncode(CompanySecretary) + ")";
                        else
                            htmlTxt += HttpUtility.HtmlEncode(CompanySecretary);

                        htmlTxt += "<br />" + HttpUtility.HtmlEncode(CompanySecretaryDesign);
                        htmlTxt += "</td>";

                        htmlTxt += "<td style='text-align: center'>";
                        if (MeetingChairman != string.Empty)
                            htmlTxt += "(" + HttpUtility.HtmlEncode(MeetingChairman) + ")";
                        else
                            htmlTxt += HttpUtility.HtmlEncode(MeetingChairman);

                        htmlTxt += "<br />";

                        if (IsBoard)
                        {
                            if (MeetingChairmanDesign.ToLower().Trim() == "chairman")
                                htmlTxt += "CHAIRMAN";
                            else
                                htmlTxt += "CHAIRMAN OF THE MEETING";
                        }
                        else
                        {
                            if (MeetingChairmanDesign.ToLower().Trim() == "chairman")
                                htmlTxt += "CHAIRMAN";
                            else
                                htmlTxt += "CHAIRMAN OF THE COMMITTEE";

                        }

                        htmlTxt += "</td></tr>";

                        htmlTxt += "</table><br />";

                        // Step RA1b: the draft note again at the end of a draft meeting
                        if (HTML_Report.IsDraftMark(statusMark))
                            htmlTxt += HTML_Report.DraftNote();

                        htmlTxt += "</div>";

                        if (i != dtMeetingList.Rows.Count-1)
                            htmlTxt += HTML_Report.HTML_PageBreak();
                    }

                }

            }
            catch (Exception)
            {
                throw;
            }
            finally
            {

            }

            return htmlTxt;

        }
        #endregion

        #region CreateMinutesExtractReportHTML
        protected string CreateMinutesExtractReportHTML(DataTable dtMinutes)
        {
            int MeetingIdFrom = 0;
            int MeetingIdTo = 0;

            if (rdoMeatingNoSearch.SelectedValue == "0")
            {
                MeetingIdFrom = int.Parse(ddlMeetingNo.SelectedValue.ToString().Trim());
                MeetingIdTo = MeetingIdFrom;
            }
            if (rdoMeatingNoSearch.SelectedValue == "1")
            {
                MeetingIdFrom = int.Parse(ddlMeetingNoFrom.SelectedValue.ToString().Trim());
                MeetingIdTo = int.Parse(ddlMeetingNoTo.SelectedValue.ToString().Trim());
            }

            int CommitteeId = int.Parse(ddlCommittee.SelectedValue);

            Document pdfDocument = new Document(PageSize.A4, 100f, 75f, 50f, 50f);

            string htmlTxt = string.Empty;

            try
            {
                DataTable dtMeetingList = MeetingMgr.GetMeetingByMeetingNoFromTo(CommitteeId, MeetingIdFrom, MeetingIdTo);


                string para = string.Empty;

                for (int j = 0; j < dtMeetingList.Rows.Count; j++)
                {

                    int MeetingId = int.Parse(dtMeetingList.Rows[j]["MeetingId"].ToString());

                    // No rows for this meeting (its minutes are not finalized): no heading for it (BMMS-Fix-MinutesGating-Step22.sql)
                    if (dtMinutes.Select("MeetingId = " + MeetingId).Length == 0)
                        continue;

                    DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);

                    DataTable dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberByMeetingId(MeetingId); // MemberMgr.GetMemberByMemberType("Director", CommitteeId, MeetingId);

                    DataTable dtMeetingMember = MeetingMemberMgr.GetMeetingMemberByMeetingId(MeetingId); // MemberMgr.GetMemberByMemberType("Invitee", CommitteeId, MeetingId);

                    DataTable dtMeetingChairman = MeetingMgr.GetMeetingChairman(MeetingId);

                    string MeetingChairman = string.Empty;
                    string MeetingChairmanDesign = string.Empty;

                    if (dtMeetingChairman.Rows.Count > 0)
                    {
                        MeetingChairman = dtMeetingChairman.Rows[0]["MeetingChairman"].ToString();
                        MeetingChairmanDesign = dtMeetingChairman.Rows[0]["DesignationName"].ToString();
                    }

                    string mailSub = "<b>Minutes Extract of the  " + BMMSBAL.Utilities.ConvertOrdinalValue(int.Parse(dtMeeting.Rows[0]["MeetingNo"].ToString())) + " meeting of the " + dtMeeting.Rows[0]["CommitteeName"].ToString();

                    ViewState["MailSubject"] = mailSub.Substring(3, mailSub.Length - 3);

                    htmlTxt += "<div style='font-size:12pt; font-family: Times New Roman; width: " + Common.GetReportSettings("MinutesExtractReport_Width") + "px;'>";

                    for (int i = 0; i < dtMinutes.Rows.Count; i++)
                    {
                        htmlTxt += OrganisationDetails.ReportBannerHtml();

                        if (OrganisationDetails.Current.Name != string.Empty)
                            htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:13pt;'>" + OrganisationDetails.Html(OrganisationDetails.Current.NameUpper) + "</div>";

                        if (OrganisationDetails.Current.OfficeLabel != string.Empty)
                            htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:11pt;'>" + OrganisationDetails.Html(OrganisationDetails.Current.OfficeLabelUpper) + "</div>";

                        if (OrganisationDetails.Current.Address != string.Empty)
                            htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:11pt;'>" + OrganisationDetails.Html(OrganisationDetails.Current.AddressUpper) + "<br /></div>";

                        htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:11pt;'><br /></div>";

                        htmlTxt += "<div style='float:left; width:100%; border-bottom-style:dashed; border-bottom-width:thin'></div>";

                        htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:13pt;'><br />CERTIFIED TRUE COPY OF THE RESOLUTION</div>";

                        para = "PASSED BY THE " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["CommitteeName"].ToString());

                        htmlTxt += "<div style='float:left; width:100%; text-align:center; font-size:13pt;'>" + para + "</div>";

                        htmlTxt += "<div style='float:left; width:100%;'>";

                        htmlTxt += "<table>";
                        htmlTxt += "<tr>";
                        htmlTxt += "<td>";
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";
                        htmlTxt += "</table>";

                        htmlTxt += "<br /><br />";

                        htmlTxt += "<table style='float:left; width:100%;'>";
                        htmlTxt += "<tr>";
                        htmlTxt += "<td style='width:40%'>";
                        htmlTxt += "MEETING NO : " + int.Parse(dtMeeting.Rows[0]["MeetingNo"].ToString());
                        htmlTxt += "</td>";
                        htmlTxt += "<td style='width:30%'>";
                        htmlTxt += "DATE : " + Convert.ToDateTime(dtMeeting.Rows[0]["MeetingDate"].ToString()).ToString("dd-MMM-yyyy");
                        htmlTxt += "</td>";
                        htmlTxt += "<td style='width:30%; text-align: right'>";
                        htmlTxt += "PLACE : " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["Place"].ToString());
                        htmlTxt += "</td>";
                        htmlTxt += "</tr>";
                        htmlTxt += "</table>";

                        htmlTxt += "<br /><br /><br />";

                        htmlTxt += "<table style='float:left; width:100%;'>";
                        htmlTxt += "<tr>";
                        htmlTxt += "<td valign='top' style='width:5%;'>";
                        htmlTxt += HttpUtility.HtmlEncode(AgendaMgr.SubjectNoText(dtMinutes.Rows[i]["SubjectNo"]));   // step SX4 (S0)
                        htmlTxt += "</td>";
                        htmlTxt += "<td style='width:95%; text-align: justify;'><b>";
                        htmlTxt += HttpUtility.HtmlEncode(dtMinutes.Rows[i]["ShortText"].ToString());
                        htmlTxt += "</b></td>";
                        htmlTxt += "</tr>";
                        htmlTxt += "<tr>";
                        htmlTxt += "<td>&nbsp;</td>";
                        htmlTxt += "<td><br />";
                        htmlTxt += HTML_Report.ReplaceRichTextFont(HtmlCleaner.Clean(dtMinutes.Rows[i]["ActualResolution"].ToString()));
                        htmlTxt += "<br /><br /></td>";
                        htmlTxt += "</tr>";
                        htmlTxt += "</table><br />";
                        //htmlTxt += dtMinutes.Rows[i]["ActualResolution"].ToString();

                        htmlTxt += "</div>";
                        htmlTxt += HTML_Report.HTML_PageBreak();
                    }
                    htmlTxt += "</div>";
                }
            }
            catch (Exception)
            {
                throw;
            }
            finally
            {

            }

            return htmlTxt;

        }
        #endregion

        #region CreateAgendaSummaryPDF
        // Built in memory; the bytes are returned (step 25)
        private byte[] CreateAgendaSummaryPDF(DataTable dtAgenda)
        {

            Document pdfDocument = new Document(PageSize.A4, 45f, 45f, 30f, 30f);
            MemoryStream pdfStream = new MemoryStream();

            try
            {
                int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());

                Font fnt12Normal = PdfFonts.Get(12, Font.NORMAL);
                Font fnt10Normal = PdfFonts.Get(10, Font.NORMAL);
                Font fnt12Bold = PdfFonts.Get(12, Font.BOLD);

                PdfWriter writer = PdfWriter.GetInstance(pdfDocument, pdfStream);
                pdfDocument.Open();

                Paragraph paragraph = new Paragraph(" ");
                pdfDocument.Add(paragraph);

                PDFUtilities.AddCompanyLogo(pdfDocument);

                PDFUtilities.AddHeaderPageNo(pdfDocument);

                HeaderFooter header = new HeaderFooter(PdfFonts.Phrase("Page No: ", fnt12Normal), true);
                header.Border = Rectangle.NO_BORDER;
                header.Alignment = Element.ALIGN_RIGHT;
                pdfDocument.Header = header;

                if (OrganisationDetails.Current.HeaderLine != string.Empty)
                    PDFUtilities.AddParagraph(pdfDocument, OrganisationDetails.Current.HeaderLine, fnt12Normal, Element.ALIGN_CENTER);


                PDFUtilities.AddParagraph(pdfDocument, "-".PadRight(150, '-'), fnt10Normal, Element.ALIGN_CENTER);

                string htmlTxt = "Agenda of the  " + BMMSBAL.Utilities.ConvertOrdinalValue(int.Parse(dtAgenda.Rows[0]["MeetingNo"].ToString())) + " meeting of the " + dtAgenda.Rows[0]["CommitteeName"].ToString();

                PDFUtilities.AddParagraph(pdfDocument, htmlTxt, fnt12Bold, Element.ALIGN_CENTER);

                htmlTxt = " held on " + Convert.ToDateTime(dtAgenda.Rows[0]["MeetingDate"].ToString()).ToString("dd-MMM-yyyy") +   // step SX4 (R20)
                        " at " + dtAgenda.Rows[0]["MeetingTime"].ToString() + " Hrs." +
                        " at " + dtAgenda.Rows[0]["Place"].ToString() + ".";

                PDFUtilities.AddParagraph(pdfDocument, htmlTxt, fnt12Bold, Element.ALIGN_CENTER);

                pdfDocument.Add(new Paragraph(Environment.NewLine));

                PdfPTable table = new PdfPTable(2);
                table.DefaultCell.Border = 0;
                table.WidthPercentage = 100;
                table.SetWidths(new float[] { 10, 90 });
                table.HorizontalAlignment = 0;

                PdfPCell cell = new PdfPCell(PdfFonts.Phrase("S. No.", fnt12Bold));
                cell.Colspan = 1;
                cell.BorderWidthRight = 0.0f;
                cell.BorderWidthLeft = 0.0f;
                cell.BorderWidthTop = 0.5f;
                cell.BorderWidthBottom = 0.5f;
                cell.HorizontalAlignment = 1; //0=Left, 1=Centre, 2=Right

                table.AddCell(cell);

                cell = new PdfPCell(PdfFonts.Phrase("Subject in brief", fnt12Bold));
                cell.Colspan = 1;
                cell.BorderWidthRight = 0.0f;
                cell.BorderWidthLeft = 0.0f;
                cell.BorderWidthTop = 0.5f;
                cell.BorderWidthBottom = 0.5f;
                cell.HorizontalAlignment = 1; //0=Left, 1=Centre, 2=Right

                table.AddCell(cell);

                table.HeaderRows = 1;

                int _sNo = 1;
                string PrevDept = string.Empty;

                for (int j = 0; j < dtAgenda.Rows.Count; j++)
                {
                    cell = new PdfPCell(new Phrase(""));
                    cell.Colspan = 2;
                    cell.BorderWidth = 0.0f;
                    cell.FixedHeight = 10.0f;
                    table.AddCell(cell);

                    string AgendaNo = AgendaMgr.SubjectNoText(dtAgenda.Rows[j]["SubjectNo"]);   // step SX4 (S0)
                    table.AddCell(PDFUtilities.CreateDesignCell(AgendaNo, 0.0f, 1, 1, fnt12Normal));

                    string DeptName = dtAgenda.Rows[j]["DepartmentName"].ToString().ToUpper();
                    if (PrevDept == DeptName)
                        table.AddCell(PDFUtilities.CreateDesignCell(" ", 0.0f, 0, 1, fnt12Normal));
                    else
                    {
                        table.AddCell(PDFUtilities.CreateDesignCell(DeptName, 0.0f, 0, 1, fnt12Normal));
                        PrevDept = DeptName;
                    }

                    string space = "";
                    table.AddCell(PDFUtilities.CreateCell(space, 0.0f, 1, 1));

                    string ShortText = dtAgenda.Rows[j]["ShortText"].ToString();
                    table.AddCell(PDFUtilities.CreateDesignCell(ShortText, 0.0f, 0, 1, fnt12Normal));

                    _sNo += 1;

                }

                cell = new PdfPCell(PdfFonts.Phrase(" ", fnt12Normal));
                cell.Colspan = 2;
                cell.BorderWidth = 0.0f;
                cell.FixedHeight = 10.0f;
                table.AddCell(cell);

                cell = new PdfPCell(PdfFonts.Phrase(" ", fnt12Normal));
                cell.Colspan = 2;
                cell.BorderWidthRight = 0.0f;
                cell.BorderWidthLeft = 0.0f;
                cell.BorderWidthTop = 0.0f;
                cell.BorderWidthBottom = 0.5f;
                cell.HorizontalAlignment = 0; //0=Left, 1=Centre, 2=Right

                table.AddCell(cell);

                pdfDocument.Add(table);

                pdfDocument.Add(new Paragraph(Environment.NewLine));

                if (OrganisationDetails.Current.City != string.Empty)
                {
                    paragraph = PdfFonts.Paragraph(OrganisationDetails.Current.CityUpper, fnt12Normal);
                    pdfDocument.Add(paragraph);
                }

                paragraph = PdfFonts.Paragraph(System.DateTime.Now.ToString("dd-MMM-yyyy"), fnt12Normal);   // step SX4 (R20)
                pdfDocument.Add(paragraph);

                PDFUtilities.AddParagraph(pdfDocument, "Company Secretary", fnt12Normal, Element.ALIGN_RIGHT);

                pdfDocument.NewPage();

            }
            catch (Exception)
            {
                throw;
            }
            finally
            {
                pdfDocument.Close();
            }

            return pdfStream.ToArray();
        }
        #endregion

        #region CreateAgendaSummaryFullPDF
        // Built in memory; the bytes are returned (step 25)
        private byte[] CreateAgendaSummaryFullPDF(DataTable dtAgenda, string fromMNO, string toMNO)
        {

            // One page per department, in the order the rows come (step SX9: Department.OrderNo, then the meeting, then the
            // chosen sort, all from spr_GetAgendaReport); ToTable keeps the first appearance of each department
            DataTable dtDepartment = new DataTable();
            DataView dv = new DataView(dtAgenda);
            dtDepartment = dv.ToTable("dtAgenda", true, "DepartmentId", "DepartmentName");

            string htmlTxt = string.Empty;

            Document pdfDocument = new Document(PageSize.A4, 45f, 45f, 30f, 30f);
            MemoryStream pdfStream = new MemoryStream();

            try
            {
                PdfWriter writer = PdfWriter.GetInstance(pdfDocument, pdfStream);

                pdfDocument.Open();

                Paragraph paragraph = new Paragraph(" ");
                pdfDocument.Add(paragraph);

                for (int i = 0; i < dtDepartment.Rows.Count; i++)
                {
                    DataTable dtAgendaFilter = new DataTable();
                    DataView dvAgenda = new DataView(dtAgenda);
                    dvAgenda.RowFilter = "DepartmentId = " + int.Parse(dtDepartment.Rows[i]["DepartmentId"].ToString());
                    dtAgendaFilter = dvAgenda.ToTable("dtAgenda");

                    PDFUtilities.AddCompanyLogo(pdfDocument);

                    Paragraph para = PdfFonts.Paragraph(OrganisationDetails.Current.OfficeLineUpper);
                    para.Alignment = Element.ALIGN_CENTER;
                    if (OrganisationDetails.Current.OfficeLineUpper != string.Empty)
                        pdfDocument.Add(para);

                    htmlTxt = "<div style='float:left; width:100%; text-align:center'>";
                    htmlTxt += "Subject wise report for the Department : " + HttpUtility.HtmlEncode(dtDepartment.Rows[i]["DepartmentName"].ToString());

                    // Step SX4 (R19): "Meeting No." for every committee (was "Board No."; the values are meeting numbers)
                    if (fromMNO == toMNO)
                        htmlTxt += "<br />Meeting No. :  " + HttpUtility.HtmlEncode(fromMNO);   // step SP2: HTMLWorker
                    else
                        htmlTxt += "<br />Meeting No. from  " + HttpUtility.HtmlEncode(fromMNO) + "  to  " + HttpUtility.HtmlEncode(toMNO);

                    htmlTxt += "</div>";

                    PDFUtilities.AddHTMLText(pdfDocument, htmlTxt);


                    pdfDocument.Add(new Paragraph(Environment.NewLine));

                    PdfPTable table = new PdfPTable(4);
                    table.DefaultCell.Border = 0;
                    table.WidthPercentage = 100;
                    table.SetWidths(new float[] { 8, 12, 8, 70 });
                    table.HorizontalAlignment = 0;


                    Font fnt12Bold = PdfFonts.Get(12, Font.BOLD);
                    Font fnt12Normal = PdfFonts.Get(12, Font.NORMAL);

                    PdfPCell cell = new PdfPCell(PdfFonts.Phrase("M.No.", fnt12Bold));
                    cell.Colspan = 1;
                    cell.BorderWidth = 0.5f;
                    cell.HorizontalAlignment = 1; //0=Left, 1=Centre, 2=Right
                    table.AddCell(cell);

                    table.AddCell(PDFUtilities.CreateDesignCell("Date", 0.5f, 1, 1, fnt12Bold));

                    table.AddCell(PDFUtilities.CreateDesignCell("S.No.", 0.5f, 1, 1, fnt12Bold));

                    table.AddCell(PDFUtilities.CreateDesignCell("Subject", 0.5f, 1, 1, fnt12Bold));

                    table.HeaderRows = 1;

                    string PrevMeetingNo = string.Empty;

                    for (int j = 0; j < dtAgendaFilter.Rows.Count; j++)
                    {

                        string currentMeetingNo = dtAgendaFilter.Rows[j]["MeetingNo"].ToString();

                        if (PrevMeetingNo == currentMeetingNo)
                        {
                            table.AddCell(PDFUtilities.CreateDesignCell("", 0.5f, 1, 1, fnt12Normal));
                            table.AddCell(PDFUtilities.CreateDesignCell("", 0.5f, 1, 1, fnt12Normal));
                        }
                        else
                        {
                            if (j != 0)
                            {
                                table.AddCell(PDFUtilities.CreateDesignCell(" ", 0.5f, 1, 1, fnt12Normal));
                                table.AddCell(PDFUtilities.CreateDesignCell(" ", 0.5f, 1, 1, fnt12Normal));
                                table.AddCell(PDFUtilities.CreateDesignCell(" ", 0.5f, 1, 1, fnt12Normal));
                                table.AddCell(PDFUtilities.CreateDesignCell(" ", 0.5f, 1, 1, fnt12Normal));
                            }
                            table.AddCell(PDFUtilities.CreateDesignCell(dtAgendaFilter.Rows[j]["MeetingNo"].ToString(), 0.5f, 1, 1, fnt12Normal));
                            table.AddCell(PDFUtilities.CreateDesignCell(Convert.ToDateTime(dtAgendaFilter.Rows[j]["MeetingDate"].ToString()).ToString("dd-MMM-yyyy"), 0.5f, 1, 1, fnt12Normal));   // step SX4 (R20)

                            PrevMeetingNo = currentMeetingNo;
                        }

                        table.AddCell(PDFUtilities.CreateDesignCell(AgendaMgr.SubjectNoText(dtAgendaFilter.Rows[j]["SubjectNo"]), 0.5f, 1, 1, fnt12Normal));   // step SX4 (S0)
                        table.AddCell(PDFUtilities.CreateDesignCell(dtAgendaFilter.Rows[j]["ShortText"].ToString(), 0.5f, 0, 1, fnt12Normal));

                    }

                    pdfDocument.Add(table);

                    pdfDocument.NewPage();
                }

            }
            catch (Exception)
            {
                throw;
            }
            finally
            {
                pdfDocument.Close();
            }

            return pdfStream.ToArray();
        }
        #endregion

        #region AgendaTextHasIndicText
        // The agenda text typed on Agenda Entry (AgendaType Entry) of the Agenda Details PDF (step U1b)
        private bool AgendaTextHasIndicText(DataTable dtAgenda)
        {
            foreach (DataRow row in dtAgenda.Rows)
            {
                if (row["AgendaType"].ToString() == "Entry" && PdfFonts.HasIndicText(row["AgendaText"].ToString()))
                    return true;
            }

            return false;
        }
        #endregion

        #region CreateAgendaDetailsPDF
        // Built in memory; the bytes are returned (step 25)
        // Step N2: one error-log line for a stored file name that is not a plain file name; the PDF goes on
        private void LogRefusedFileName(DataRow agenda, string column, string storedName)
        {
            string item = agenda.Table.Columns.Contains("AgendaNo") ? "Agenda " + agenda["AgendaNo"].ToString()
                : agenda.Table.Columns.Contains("AgendaId") ? "AgendaId " + agenda["AgendaId"].ToString()
                : "Agenda (" + agenda["ShortText"].ToString() + ")";

            Utilities.WriteErrorLog(reportCode, "CreateAgendaDetailsPDF",
                item + ": file name refused (" + column + "), left out of the PDF: "
                + (storedName.Length > 300 ? storedName.Substring(0, 300) + "..." : storedName));
        }

        // Step SX4 (R11): the item as the report and the message name it: its Agenda No, or its Subject No when the
        // rows carry no Agenda No
        private static string AgendaName(DataRow agenda)
        {
            if (agenda.Table.Columns.Contains("AgendaNo") && agenda["AgendaNo"].ToString().Trim() != string.Empty)
                return agenda["AgendaNo"].ToString().Trim();
            return "with Subject No " + AgendaMgr.SubjectNoText(agenda["SubjectNo"]);
        }

        private byte[] CreateAgendaDetailsPDF(DataTable dtAgenda)
        {
            Document pdfDocument = new Document(PageSize.A4, 45f, 45f, 30f, 30f);
            MemoryStream pdfStream = new MemoryStream();

            try
            {
                string htmlTxt = string.Empty;

                PdfWriter writer = PdfWriter.GetInstance(pdfDocument, pdfStream);
                pdfDocument.Open();

                for (int j = 0; j < dtAgenda.Rows.Count; j++)
                {
                    Paragraph paragraph = new Paragraph(" ");
                    pdfDocument.Add(paragraph);

                    PDFUtilities.AddCompanyLogo(pdfDocument);

                    Paragraph para = PdfFonts.Paragraph(OrganisationDetails.Current.OfficeLineUpper);
                    para.Alignment = Element.ALIGN_CENTER;
                    if (OrganisationDetails.Current.OfficeLineUpper != string.Empty)
                        pdfDocument.Add(para);

                    pdfDocument.Add(new Paragraph(Environment.NewLine));
                    pdfDocument.Add(new Paragraph(Environment.NewLine));

                    PdfPTable table = new PdfPTable(3);
                    table.DefaultCell.Border = 0;
                    table.WidthPercentage = 100;
                    table.SetWidths(new float[] { 60, 20, 20 });
                    table.HorizontalAlignment = 0;

                    string CommitteeName = "Note to the " + dtAgenda.Rows[j]["CommitteeName"].ToString();

                    ViewState["MailSubject"] = "Agenda Details of Next Meeting of the " + dtAgenda.Rows[j]["CommitteeName"].ToString();

                    Font fnt12Bold = PdfFonts.Get(12, Font.BOLD);

                    PdfPCell cell = new PdfPCell(PdfFonts.Phrase(CommitteeName, fnt12Bold));
                    cell.Colspan = 1;
                    cell.BorderWidth = 0;
                    cell.HorizontalAlignment = 0; //0=Left, 1=Centre, 2=Right
                    table.AddCell(cell);

                    table.AddCell(PDFUtilities.CreateDesignCell("Subject No.", 1, 0, 1, fnt12Bold));

                    string SubjectNo = AgendaMgr.SubjectNoText(dtAgenda.Rows[j]["SubjectNo"]);   // step SX4 (S0)
                    table.AddCell(PDFUtilities.CreateCell(SubjectNo, 1, 0, 1));

                    string SubjectType = "(" + dtAgenda.Rows[j]["SubjectTypeName"].ToString() + ")";
                    table.AddCell(PDFUtilities.CreateCell(SubjectType, 0, 0, 1));

                    table.AddCell(PDFUtilities.CreateDesignCell("Meeting Date", 1, 0, 1, fnt12Bold));

                    string MeetingNo = Convert.ToDateTime(dtAgenda.Rows[j]["MeetingDate"].ToString()).ToString("dd-MMM-yyyy");   // step SX4 (R20)
                    table.AddCell(PDFUtilities.CreateCell(MeetingNo, 1, 0, 1));

                    string EmptyString = "";
                    table.AddCell(PDFUtilities.CreateCell(EmptyString, 0, 0, 1));

                    table.AddCell(PDFUtilities.CreateDesignCell("Department", 1, 0, 1, fnt12Bold));

                    string DepartmentName = dtAgenda.Rows[j]["DepartmentName"].ToString();
                    table.AddCell(PDFUtilities.CreateCell(DepartmentName, 1, 0, 1));

                    table.AddCell(PDFUtilities.CreateCell(EmptyString, 0, 0, 2));

                    pdfDocument.Add(table);

                    pdfDocument.Add(new Paragraph(Environment.NewLine));

                    string htmlText = "<div style='width:100px; text-align:justify;'>";
                    htmlText += HttpUtility.HtmlEncode(dtAgenda.Rows[j]["ShortText"].ToString());
                    htmlText += "</div>";

                    PDFUtilities.AddHTMLText(pdfDocument, htmlText);

                    pdfDocument.Add(new Paragraph(Environment.NewLine));

                    #region Agenda Text

                    if (dtAgenda.Rows[j]["AgendaType"].ToString() == "Entry")
                    {
                        htmlText = "<div style='width:100px; text-align:justify; font-famil: Times New Roman; font-size:10pt;'>";
                        htmlText += HTML_Report.ReplaceRichTextFont(HtmlCleaner.Clean(dtAgenda.Rows[j]["AgendaText"].ToString()));
                        htmlText += "</div>";

                        PDFUtilities.AddHTMLText(pdfDocument, htmlText);
                        pdfDocument.NewPage();
                    }
                    else
                    {
                        string fPath = MapPath("~/Files/AgendaText/");
                        string storedName = dtAgenda.Rows[j]["AgendaTextPath"].ToString();

                        // Step N2: only a plain file name inside the folder; any other is left out and logged. Step SX4
                        // (R11): a missing or unreadable file is left out with a line in its place; the report goes on
                        if (SafeFileName.IsPlainName(storedName))
                        {
                            if (!PDFUtilities.TryAddAgendaText(pdfDocument, writer, fPath + storedName, "The agenda text",
                                    AgendaName(dtAgenda.Rows[j]), reportCode, "CreateAgendaDetailsPDF"))
                                leftOutFiles.Add("agenda " + AgendaName(dtAgenda.Rows[j]) + " (agenda text)");
                        }
                        else
                            LogRefusedFileName(dtAgenda.Rows[j], "AgendaTextPath", storedName);
                    }
                    #endregion

                    #region AgendaAttach

                    string[] attFiles = dtAgenda.Rows[j]["FilePath"].ToString().Split(',');

                    for (int i = 0; i < attFiles.Length; i++)
                    {
                        if (attFiles[i].ToString() != string.Empty)
                        {
                            string fPath = MapPath("~/Files/AgendaAttach/");

                            // Step N2: only a plain file name inside the folder; any other is left out and logged. Step
                            // SX4 (R11): a missing or unreadable file is left out with a line in its place
                            if (SafeFileName.IsPlainName(attFiles[i]))
                            {
                                string what = "Attachment " + (i + 1);
                                if (!PDFUtilities.TryAddAgendaText(pdfDocument, writer, fPath + attFiles[i], what,
                                        AgendaName(dtAgenda.Rows[j]), reportCode, "CreateAgendaDetailsPDF"))
                                    leftOutFiles.Add("agenda " + AgendaName(dtAgenda.Rows[j]) + " (attachment " + (i + 1) + ")");
                            }
                            else
                                LogRefusedFileName(dtAgenda.Rows[j], "FilePath", attFiles[i]);
                        }
                    }
                    #endregion

                    //pdfDocument.Add(new Paragraph(Environment.NewLine));

                    //htmlText = dtAgenda.Rows[j]["ProposedResolution"].ToString();
                    //PDFUtilities.AddHTMLText(pdfDocument, htmlText);

                    //pdfDocument.Add(new Paragraph(Environment.NewLine));
                    //pdfDocument.Add(new Paragraph(Environment.NewLine));

                    //_sNo += 1;

                    ////PDFUtilities.AddFooterPageNo(pdfDocument);
                    //pdfDocument.NewPage();
                }


            }
            catch (Exception)
            {
                throw;
            }
            finally
            {
                pdfDocument.Close();
            }

            return pdfStream.ToArray();
        }
        #endregion

    }
}
