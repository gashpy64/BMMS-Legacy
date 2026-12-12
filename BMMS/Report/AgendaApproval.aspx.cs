using System;
using System.Data;
using System.Globalization;
using System.Linq;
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
    public partial class AgendaApproval : System.Web.UI.Page
    {
        private string className = "AgendaApproval";

        // Step SX4 (R4): the meeting is read again at Create PDF; one that no longer exists makes no PDF
        private const string MeetingGoneMessage =
            "This meeting no longer exists, so no PDF was made. Choose the committee and the meeting again.";

        // Step SX4 (R11): the files CreatePDF had to leave out ("agenda [no] ([what])"), for the pop-up after the PDF
        private System.Collections.Generic.List<string> leftOutFiles = new System.Collections.Generic.List<string>();

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                LoadCommittee();
            }
        }

        #region CreatePDF
        // The agenda notes as PDF bytes; null when there is no agenda. Built in memory: nothing is written
        // to ~/Files/PDF (step 26; it used to overwrite AgendaDetails.pdf behind a link to AgendaApproval.pdf)
        // Step AP2: every agenda item of the meeting, whatever its status, in Agenda No order (the grid keeps the
        // order of the procedure); each page shows the item's status and the meeting date, time and venue.
        // Step SX4 (R4, owner decision; reverses AP2's boxes): the date, time and venue are the meeting's as saved in
        // Meeting Master, read again now; the Print details boxes are read-only, refilled from that read and never
        // read back. An empty saved value leaves its label out (the AP2 rule).
        private byte[] CreatePDF()
        {
            byte[] pdf = null;

            DataTable dtMeeting = ReadMeetingNow();
            if (dtMeeting == null)
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "msg",
                    "alert('" + HttpUtility.JavaScriptStringEncode(MeetingGoneMessage) + "');", true);
                return null;
            }

            DataTable dtAgenda = GetAgendaDetails();

            // Plain text as saved (CreateCell prints plain text: no encoding)
            string meetingDate = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);
            string meetingTime = dtMeeting.Rows[0]["MeetingTime"].ToString().Trim();
            string meetingVenue = dtMeeting.Rows[0]["Venue"].ToString().Trim();

            if (dtAgenda.Rows.Count <= 0)
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "msg", "alert('This meeting has no agenda items.');", true);
                ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
            }
            else if (HasIndicText(dtAgenda, meetingDate, meetingTime, meetingVenue))
            {
                // Tamil or Hindi text: no PDF (step U1b)
                ScriptManager.RegisterStartupScript(this, this.GetType(), "msg",
                    "alert('" + HttpUtility.JavaScriptStringEncode(PdfFonts.IndicTextMessageFor("choose View on this page")) + "');", true);
            }
            else
            {
                dtAgenda = SortByAgendaNo(dtAgenda);

                Document pdfDocument = new Document();
                MemoryStream pdfStream = new MemoryStream();

                try
                {
                    string htmlTxt = string.Empty;

                    PdfWriter writer = PdfWriter.GetInstance(pdfDocument, pdfStream);
                    pdfDocument.Open();
                    pdfDocument.SetMargins(45f, 45f, 60f, 60f);

                    int _sNo = 1;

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

                        PdfPTable table = new PdfPTable(2);
                        table.DefaultCell.Border = 0;
                        table.WidthPercentage = 100;
                        table.SetWidths(new float[] { 60, 40 });
                        table.HorizontalAlignment = 0;

                        string CommitteeName = "Note to the " + dtAgenda.Rows[j]["CommitteeName"].ToString();
                        table.AddCell(PDFUtilities.CreateCell(CommitteeName, 0, 0, 1));

                        string AgendaNo = "Agenda No : " + AgendaSerial(dtAgenda.Rows[j]["AgendaNo"].ToString());
                        table.AddCell(PDFUtilities.CreateCell(AgendaNo, 0, 0, 1));

                        string EmptyString = "";

                        // Step AP2: an empty box leaves its cell blank, with no label
                        table.AddCell(PDFUtilities.CreateCell(meetingDate == string.Empty ? EmptyString : "Meeting Date : " + meetingDate, 0, 0, 1));

                        // Subject No is given at the Controller's approval; an item without one has no label. Step SX4
                        // (S0): an old 0 counts as none (AgendaMgr.SubjectNoText)
                        string subjectNo = AgendaMgr.SubjectNoText(dtAgenda.Rows[j]["SubjectNo"]);
                        table.AddCell(PDFUtilities.CreateCell(subjectNo == string.Empty ? EmptyString : "Subject No : " + subjectNo, 0, 0, 1));

                        table.AddCell(PDFUtilities.CreateCell(meetingTime == string.Empty ? EmptyString : "Meeting Time : " + meetingTime + " Hrs.", 0, 0, 1));

                        string MeetingNo = "Meeting No : " + dtAgenda.Rows[j]["MeetingNo"].ToString();
                        table.AddCell(PDFUtilities.CreateCell(MeetingNo, 0, 0, 1));

                        table.AddCell(PDFUtilities.CreateCell(meetingVenue == string.Empty ? EmptyString : "Meeting Venue : " + meetingVenue, 0, 0, 1));

                        string DepartmentName = "Department : " + dtAgenda.Rows[j]["DepartmentName"].ToString();
                        table.AddCell(PDFUtilities.CreateCell(DepartmentName, 0, 0, 1));

                        table.AddCell(PDFUtilities.CreateCell(EmptyString, 0, 0, 1));

                        string Status = "Status : " + dtAgenda.Rows[j]["AgendaStatusName"].ToString();
                        table.AddCell(PDFUtilities.CreateCell(Status, 0, 0, 1));

                        table.AddCell(PDFUtilities.CreateCell(EmptyString, 0, 0, 2));

                        pdfDocument.Add(table);

                        pdfDocument.Add(new Paragraph(Environment.NewLine));

                        // Short Text is plain text: encoded for HTMLWorker (step A1a)
                        string htmlText = HttpUtility.HtmlEncode(dtAgenda.Rows[j]["ShortText"].ToString());
                        PDFUtilities.AddHTMLText(pdfDocument, htmlText);

                        pdfDocument.Add(new Paragraph(Environment.NewLine));

                        if (dtAgenda.Rows[j]["AgendaType"].ToString() == "Entry")
                        {
                            htmlText = HtmlCleaner.Clean(dtAgenda.Rows[j]["AgendaText"].ToString());
                        }
                        else
                        {
                            // Step N2: only a plain file name inside ~/Files/AgendaText; any other is left out and logged.
                            // Step AP1: the uploaded agenda text is a PDF; its pages are added as in the Agenda Details report
                            string storedName = dtAgenda.Rows[j]["AgendaTextPath"].ToString();
                            htmlText = string.Empty;

                            // Step SX4 (R11): a missing or unreadable file is left out with a line in its place; the
                            // other items are still printed
                            if (SafeFileName.IsPlainName(storedName))
                            {
                                string agendaNo = dtAgenda.Rows[j]["AgendaNo"].ToString();
                                if (!PDFUtilities.TryAddAgendaText(pdfDocument, writer, MapPath("~/Files/AgendaText/") + storedName,
                                        "The agenda text", agendaNo, className, "CreatePDF"))
                                    leftOutFiles.Add("agenda " + agendaNo + " (agenda text)");
                            }
                            else
                            {
                                Utilities.WriteErrorLog(className, "CreatePDF",
                                    "Agenda " + dtAgenda.Rows[j]["AgendaNo"].ToString() + ": file name refused (AgendaTextPath), left out of the PDF: "
                                    + (storedName.Length > 300 ? storedName.Substring(0, 300) + "..." : storedName));
                            }
                        }
                        PDFUtilities.AddHTMLText(pdfDocument, htmlText);

                        pdfDocument.Add(new Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph("Proposed Resolution : "));

                        htmlText = HtmlCleaner.Clean(dtAgenda.Rows[j]["ProposedResolution"].ToString());
                        PDFUtilities.AddHTMLText(pdfDocument, htmlText);

                        pdfDocument.Add(new Paragraph(Environment.NewLine));
                        pdfDocument.Add(new Paragraph(Environment.NewLine));


                        //htmlText = UserMgr.GetCompanySecretary();

                        //if (htmlText != string.Empty)
                        //    PDFUtilities.AddHTMLText(pdfDocument, "(" + htmlText + ")");

                        //htmlText = "Company Secretary";
                        //PDFUtilities.AddHTMLText(pdfDocument, htmlText);

                        _sNo += 1;

                        pdfDocument.NewPage();
                    }
                }
                catch (Exception ex)
                {
                    throw ex;
                }
                finally
                {
                    pdfDocument.Close();
                }

                pdf = pdfStream.ToArray();
            }

            return pdf;
        }
        #endregion

        #region SortByAgendaNo
        // Step AP2: the PDF's order, by the number after the last "-" of the Agenda No; the Agenda No itself
        // (ordinal) breaks a tie; an Agenda No without that number comes last
        private static DataTable SortByAgendaNo(DataTable dtAgenda)
        {
            if (dtAgenda.Rows.Count <= 0)
                return dtAgenda;

            return dtAgenda.AsEnumerable()
                .OrderBy(row => AgendaSerialNumber(row["AgendaNo"].ToString()))
                .ThenBy(row => row["AgendaNo"].ToString(), StringComparer.Ordinal)
                .CopyToDataTable();
        }
        #endregion

        #region AgendaSerial
        // The part of the Agenda No after its last "-" (the whole value when it has none), as printed in the PDF
        private static string AgendaSerial(string agendaNo)
        {
            return agendaNo.Substring(agendaNo.LastIndexOf('-') + 1).Trim();
        }

        // That part as a number; long.MaxValue when it is not a number, so that item sorts last
        private static long AgendaSerialNumber(string agendaNo)
        {
            long number;
            return long.TryParse(AgendaSerial(agendaNo), NumberStyles.None, CultureInfo.InvariantCulture, out number) ? number : long.MaxValue;
        }
        #endregion

        #region HasIndicText
        // True when the agenda notes would print Tamil or Hindi text (step U1b): the heading of each item, its
        // short text, typed agenda text and proposed resolution, the organisation details and (step AP2) the
        // meeting date, time and venue (step SX4: as saved in Meeting Master). An uploaded agenda text file is a PDF;
        // its bytes are not text and are not checked.
        private bool HasIndicText(DataTable dtAgenda, string meetingDate, string meetingTime, string meetingVenue)
        {
            if (PdfFonts.OrganisationHasIndicText()
                || PdfFonts.HasIndicText(meetingDate, meetingTime, meetingVenue)
                || PdfFonts.HasIndicText(dtAgenda, "CommitteeName", "AgendaNo", "MeetingNo", "DepartmentName", "AgendaStatusName", "ShortText", "ProposedResolution"))
                return true;

            foreach (DataRow row in dtAgenda.Rows)
            {
                if (row["AgendaType"].ToString() == "Entry" && PdfFonts.HasIndicText(row["AgendaText"].ToString()))
                    return true;
            }

            return false;
        }
        #endregion

        #region btnCreatePDF_Click
        protected void btnCreatePDF_Click(object sender, EventArgs e)
        {
            // Opened by ViewReport.aspx?pdf=1 (step 26). Two pop-ups of the same user at once: the last one built wins.
            byte[] pdf = CreatePDF();

            if (pdf != null)
            {
                Session["ReportPdf"] = pdf;
                Session["ReportPdfName"] = "AgendaApproval";
                // Step SX4 (R5): the report kind names only a Minutes or Followup report; this one is not
                Session.Remove("ViewReportKind");
                ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(1000,600,'ViewReport.aspx?pdf=1','Agenda Approval');", true);
                pnlAgendaDetailsDownload.Visible = true;

                // Step SX4 (R11): the files left out, after the PDF window is opened (this page has no message block)
                if (leftOutFiles.Count > 0)
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "leftout",
                        "alert('" + HttpUtility.JavaScriptStringEncode(PDFUtilities.LeftOutFilesMessage("agenda notes PDF", leftOutFiles)) + "');", true);
            }
            else
            {
                // Step AP2: a refusal (no item, Tamil or Hindi text; step SX4: a meeting that no longer exists) never
                // keeps the line of an earlier PDF
                pnlAgendaDetailsDownload.Visible = false;
            }
        }
        #endregion

        #region LoadMeeting
        public void LoadMeeting(int CommitteeId)
        {
            DataTable dtMeeting = new DataTable();
            dtMeeting = MeetingMgr.GetMeetingByCommitteeId(CommitteeId);

            Common.LoadDropdownlist(ddlMeeting, dtMeeting, "MeetingNo", "MeetingId", true);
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
            if (ddlCommittee.SelectedIndex <= 0)
            {
                ddlMeeting.Items.Clear();
                pnlAgendaDetailsDownload.Visible = false;
                pnlPrintReport.Visible = false;
                pnlViewReport.Visible = false;
            }
            if (ddlCommittee.SelectedIndex > 0)
            {
                LoadMeeting(Convert.ToInt32(ddlCommittee.SelectedValue));
                pnlPrintReport.Visible = false;
                pnlViewReport.Visible = false;
                pnlAgendaDetailsDownload.Visible = false;
            }
        }
        #endregion

        #region ddlMeeting_SelectedIndexChanged
        protected void ddlMeeting_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlMeeting.SelectedIndex <= 0)
            {
                pnlPrintReport.Visible = false;
                pnlViewReport.Visible = false;
                pnlAgendaDetailsDownload.Visible = false;
            }
            else
            {
                pnlPrintReport.Visible = true;
                pnlViewReport.Visible = false;
                pnlAgendaDetailsDownload.Visible = false;

                // Step SX4 (R4): shown for information; Create PDF reads the meeting again, so nothing is kept in
                // ViewState. A meeting with no date opens (step AP2).
                if (ReadMeetingNow() == null)
                {
                    pnlPrintReport.Visible = false;
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "msg",
                        "alert('" + HttpUtility.JavaScriptStringEncode(MeetingGoneMessage) + "');", true);
                    return;
                }

                rdoViewFormat_SelectedIndexChanged(this, e);
            }
        }
        #endregion

        #region ReadMeetingNow (step SX4, R4)
        // Step SX4 (R4, owner decision): the chosen meeting as saved in Meeting Master, read now; the three read-only
        // boxes are filled from it. Null when no meeting is chosen or it no longer exists.
        private DataTable ReadMeetingNow()
        {
            int MeetingId;
            if (!int.TryParse(ddlMeeting.SelectedValue, out MeetingId) || MeetingId <= 0)
                return null;

            DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);
            if (dtMeeting == null || dtMeeting.Rows.Count == 0)
                return null;

            txtMeetingVenue.Text = dtMeeting.Rows[0]["Venue"].ToString();
            txtMeetingDate.Text = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);
            txtMeetingTime.Text = dtMeeting.Rows[0]["MeetingTime"].ToString();
            return dtMeeting;
        }
        #endregion

        #region FormatDate
        // dd-MMM-yyyy, or empty when there is no date (the same as FormatDate of Attendance.aspx.cs)
        private static string FormatDate(object value)
        {
            return value == null || value == DBNull.Value || value.ToString().Trim() == string.Empty
                ? string.Empty : Convert.ToDateTime(value).ToString("dd-MMM-yyyy");
        }
        #endregion

        #region rdoViewFormat_SelectedIndexChanged
        protected void rdoViewFormat_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Step AP1: the line about the pop-up belongs to the last Create PDF only
            pnlAgendaDetailsDownload.Visible = false;

            if (ddlMeeting.Items.Count >= 1)
                if (ddlMeeting.Text != "0")
                {
                    if (rdoViewFormat.Text == "View")
                    {
                        pnlViewReport.Visible = true;
                        pnlPrintReport.Visible = false;

                        DataTable dtAgenda = new DataTable();
                        dtAgenda = GetAgendaDetails();
                        ViewState["dtAgenda"] = dtAgenda;

                        grvAgendaDetails.DataSource = dtAgenda;
                        grvAgendaDetails.DataBind();

                    }
                    if (rdoViewFormat.Text == "Print")
                    {
                        pnlViewReport.Visible = false;
                        pnlPrintReport.Visible = true;
                    }
                }

        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtAgenda"] = BMMSBAL.Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtAgenda"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                BMMSBAL.Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            DataTable dtAgenda = (DataTable)ViewState["dtAgenda"];

            grvAgendaDetails.DataSource = dtAgenda;
            grvAgendaDetails.DataBind();

        }
        #endregion

        #region GetAgendaDetails
        private DataTable GetAgendaDetails()
        {
            int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());

            DataTable dtAgenda = new DataTable();
            dtAgenda = AgendaMgr.GetAgendaByMeetingId(MeetingId);
            ViewState["dtAgenda"] = dtAgenda;

            return dtAgenda;

        }
        #endregion
    }
}
