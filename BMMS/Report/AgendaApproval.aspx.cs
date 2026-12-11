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
        // order of the procedure); each page shows the item's status and the meeting date, time and venue as they
        // stand in the Print details boxes
        private byte[] CreatePDF()
        {
            byte[] pdf = null;

            // Step AP2: the meeting time is printed as HH:MM; any other value refuses the PDF and builds nothing
            string meetingTime;
            if (!TryNormaliseTime(txtMeetingTime.Text, out meetingTime))
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "msg",
                    "alert('Meeting Time must be HH:MM, for example 10:00. No PDF was made.');", true);
                ScriptManager.GetCurrent(this).SetFocus(txtMeetingTime.ClientID);
                return null;
            }
            txtMeetingTime.Text = meetingTime;

            DataTable dtAgenda = GetAgendaDetails();

            // Plain text from the Print details boxes, as they stand now (CreateCell prints plain text: no encoding)
            string meetingDate = txtMeetingDate.Text.Trim();
            string meetingVenue = txtMeetingVenue.Text.Trim();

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

                        // Subject No is given at the Controller's approval; an item without one has no label
                        string subjectNo = dtAgenda.Rows[j]["SubjectNo"].ToString().Trim();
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

                            if (SafeFileName.IsPlainName(storedName))
                                PDFUtilities.AddAgendaText(pdfDocument, writer, MapPath("~/Files/AgendaText/") + storedName);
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

        #region TryNormaliseTime
        // Step AP2: the meeting time as HH:MM with a two-digit hour (00:00 to 23:59). Empty stays empty (no label in
        // the PDF). Without a colon, 3 or 4 digits are read as H MM or HH MM (930 -> 09:30, 1000 -> 10:00); with a
        // colon, only H:MM or HH:MM. False for any other value.
        private static bool TryNormaliseTime(string value, out string time)
        {
            time = string.Empty;
            string text = (value ?? string.Empty).Trim();

            if (text == string.Empty)
                return true;

            string hourText, minuteText;
            int colon = text.IndexOf(':');

            if (colon < 0)
            {
                if (text.Length < 3 || text.Length > 4)
                    return false;
                hourText = text.Substring(0, text.Length - 2);
                minuteText = text.Substring(text.Length - 2);
            }
            else
            {
                hourText = text.Substring(0, colon);
                minuteText = text.Substring(colon + 1);
                if (hourText.Length < 1 || hourText.Length > 2 || minuteText.Length != 2)
                    return false;
            }

            int hour, minute;
            if (!int.TryParse(hourText, NumberStyles.None, CultureInfo.InvariantCulture, out hour)
                || !int.TryParse(minuteText, NumberStyles.None, CultureInfo.InvariantCulture, out minute)
                || hour > 23 || minute > 59)
                return false;

            time = hour.ToString("00", CultureInfo.InvariantCulture) + ":" + minute.ToString("00", CultureInfo.InvariantCulture);
            return true;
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
        // meeting date, time and venue of the Print details boxes. An uploaded agenda text file is a PDF; its
        // bytes are not text and are not checked.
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
                ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(1000,600,'ViewReport.aspx?pdf=1','Agenda Approval');", true);
                pnlAgendaDetailsDownload.Visible = true;
            }
            else
            {
                // Step AP2: a refusal (Meeting Time, no item, Tamil or Hindi text) never keeps the line of an earlier PDF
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

                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingByMeetingId(int.Parse(ddlMeeting.SelectedValue));

                ViewState["dtMeeting"] = dtMeeting;

                txtMeetingVenue.Text = dtMeeting.Rows[0]["Venue"].ToString();
                txtMeetingDate.Text = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);   // a meeting with no date opens (step AP2)
                txtMeetingTime.Text = dtMeeting.Rows[0]["MeetingTime"].ToString();

                rdoViewFormat_SelectedIndexChanged(this, e);
            }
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
