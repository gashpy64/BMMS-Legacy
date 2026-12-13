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
    public partial class Notice : System.Web.UI.Page
    {
        private string className = "Notice";

        // The look of the outcome CreateBodyText returns (step B3): Success when every member with an address
        // got the notice, Warning when some have no address or some mails failed, Error when none was sent
        private MessageKind noticeKind = MessageKind.Warning;

        // Step SP2: a failure of Send Mail shows this fixed text; the detail is in the error log
        // Step SX10 (W2, owner C2): no word of the error log. The failure text follows SentBeforeFailureText: when no
        // notice went out the Controller may try again; when some members already have it, "Try again" is not said
        // (a new Send Mail mails every member again), only what to check. The Admin keeps SMTP Configuration.
        private const string NoticeNoneSentEnding = "Try again. If it happens again, tell your Admin.";
        private const string NoticeSomeSentEnding = "Check with the members which of them have the notice before you press "
            + "Send Mail again. If it happens again, tell your Admin.";

        // Step SP3b2 (owner decision D6): no notice for a meeting whose date is before today (business date); on the
        // meeting date and before it, allowed. The meeting is read again by its id at the click.
        private const string NoticeNotSentDatePassedMessage =
            "The notice was not sent: the meeting date ({0}) has passed. A notice can be sent up to and on the meeting date.";
        private const string NoticeNotCreatedDatePassedMessage =
            "The notice was not created: the meeting date ({0}) has passed. A notice can be created up to and on the meeting date.";

        // Step SX4 (R3): the meeting is read again at each click; one that no longer exists makes and sends nothing
        private const string MeetingGoneMessage =
            "This meeting no longer exists, so no notice was made or sent. Choose the committee and the meeting again.";

        // Step SX4 (R1): Send Mail sends one mail per member (Mail_Mgr.SendWebEmail in the member loop, step ML2c). The
        // members with an address and the mails sent so far, so a failure can say what went out before it. A failed
        // mail itself is counted in CreateBodyText; this exception path is only for a failure outside SendWebEmail
        // (the meeting, member or company-secretary read, the mail text), which comes before the first mail.
        private int noticeMembersWithMail = 0;
        private int noticeSent = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                LoadCommittee();
            }
        }

        #region btnSendMail_Click
        protected void btnSendMail_Click(object sender, EventArgs e)
        {
            MsgHide();

            // Never silent (step 28): the click is an UpdatePanel postback, so an error would otherwise
            // show nothing and leave no log entry
            try
            {
                // Step SX4 (R3): the meeting as saved now (Meeting Master), read once for the date rule and the notice
                DataTable dtMeeting = ReadMeetingNow();
                if (dtMeeting == null)
                {
                    MsgDisplay(MeetingGoneMessage);
                    return;
                }

                // Step SP3b2: the meeting date, read again now (step SX4: from that same read, not from ViewState)
                string datePassed = MeetingDatePassedText(dtMeeting, NoticeNotSentDatePassedMessage);
                if (datePassed != string.Empty)
                {
                    MsgDisplay(datePassed);
                    return;
                }

                string result = CreateBodyText(dtMeeting);

                if (result != string.Empty)
                    MsgDisplay(result, noticeKind);
            }
            catch (Exception ex)
            {
                BMMSBAL.Utilities.WriteErrorLog(className, "btnSendMail_Click", ex.ToString());
                // Step SP2: fixed text only; the exception text stays in the error log (line above). Step SX4 (R1): a
                // first sentence says what was and was not sent; the SP2 text follows unchanged.
                MsgDisplay(SentBeforeFailureText() + " " + (noticeSent <= 0 ? NoticeNoneSentEnding : NoticeSomeSentEnding), MessageKind.Error);
            }
        }
        #endregion

        #region CreateBodyText
        // Sends the notice to each member with an e-mail address and returns the outcome for the page;
        // string.Empty when the meeting has no members (the alert says so) (step 28). Step SX4 (R3): dtMeeting is the
        // meeting read at the click (ReadMeetingNow), not the copy kept when the meeting was chosen.
        private string CreateBodyText(DataTable dtMeeting)
        {
            string result = string.Empty;

            int MeetingId = int.Parse(ddlMeeting.SelectedValue);
            int CommitteeId = int.Parse(ddlCommittee.SelectedValue);

            // The same members as the printed notice (Create PDF): on the committee on the meeting date, or with
            // attendance (BMMS-Fix-MeetingLocks-Step16.sql), with address, city and state (View_Member) (step 28)
            DataTable dtCommitteeMember = new DataTable();
            dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberByMeetingId(MeetingId);

            DataTable dtCompanySecretary = UserMgr.GetCompanySecretary(MeetingId);
            string CompanySecretary = string.Empty;
            string CompanySecretaryDesign = string.Empty;

            if (dtCompanySecretary.Rows.Count > 0)
            {
                CompanySecretary = dtCompanySecretary.Rows[0]["CompanySecretary"].ToString();
                CompanySecretaryDesign = dtCompanySecretary.Rows[0]["DesignationName"].ToString();
            }

            if (dtCommitteeMember.Rows.Count <= 0)
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "msg", "alert('No Committee-Member or Meeting-Members Available');", true);
                ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
            }
            else
            {
                try
                {
                    CommitteeBAL commiteeBal = CommitteeMgr.GetCommitteeByCommitteeId(CommitteeId);
                    bool IsBoard = false;
                    if (commiteeBal.Board == 1)
                        IsBoard = true;

                    // The procedure already leaves out members not on the committee on the meeting date, so there
                    // is no cessation check here; each send is counted for the page (step 28)
                    int membersWithMail = 0;
                    int sent = 0;
                    int failed = 0;
                    System.Collections.Generic.List<string> noMail = new System.Collections.Generic.List<string>();

                    // Step SX4 (R1): the members with an address, counted before the first mail
                    for (int i = 0; i < dtCommitteeMember.Rows.Count; i++)
                    {
                        if (dtCommitteeMember.Rows[i]["EmailId"].ToString().Trim() != string.Empty)
                            noticeMembersWithMail += 1;
                    }

                    for (int i = 0; i < dtCommitteeMember.Rows.Count; i++)
                    {
                        string ToMailId = dtCommitteeMember.Rows[i]["EmailId"].ToString().Trim();

                        if (ToMailId == string.Empty)
                            noMail.Add(dtCommitteeMember.Rows[i]["MemberName"].ToString());

                        if (ToMailId != string.Empty)
                        {
                            membersWithMail += 1;

                            string BodyText = string.Empty;


                            //pdfDocument.Add((PDFUtilities.PrintCompanyLogo()));

                            BodyText += "<table>";

                            BodyText += OrganisationDetails.Current.MailHeaderRowHtml();

                            BodyText += "<tr>";
                            BodyText += "<td colspan='2' style='text-align:right'>";
                            BodyText += "Date : " + System.DateTime.Now.ToString("dd-MMM-yyyy");
                            BodyText += "</td>";
                            BodyText += "</tr>";

                            BodyText += "<tr>";
                            BodyText += "<td colspan='2' style='text-align:left'>";
                            BodyText += "To <br />";
                            BodyText += "<br />";
                            BodyText += HttpUtility.HtmlEncode(dtCommitteeMember.Rows[i]["MemberName"].ToString()) + " <br />";
                            if (dtCommitteeMember.Rows[i]["Address1"].ToString().Trim() != string.Empty)
                                BodyText += HttpUtility.HtmlEncode(dtCommitteeMember.Rows[i]["Address1"].ToString()) + " <br />";
                            if (dtCommitteeMember.Rows[i]["Address2"].ToString().Trim() != string.Empty)
                                BodyText += HttpUtility.HtmlEncode(dtCommitteeMember.Rows[i]["Address2"].ToString()) + " <br />";
                            if (dtCommitteeMember.Rows[i]["Address3"].ToString().Trim() != string.Empty)
                                BodyText += HttpUtility.HtmlEncode(dtCommitteeMember.Rows[i]["Address3"].ToString()) + " <br />";
                            if (dtCommitteeMember.Rows[i]["CityName"].ToString().Trim() != string.Empty)
                                BodyText += HttpUtility.HtmlEncode(dtCommitteeMember.Rows[i]["CityName"].ToString()) + " <br />";
                            if (dtCommitteeMember.Rows[i]["State_Name"].ToString().Trim() != string.Empty)
                                BodyText += HttpUtility.HtmlEncode(dtCommitteeMember.Rows[i]["State_Name"].ToString()) + " <br />";
                            BodyText += "<br /><br />";
                            BodyText += "Dear Sir/Madam,<br />";
                            BodyText += "<br /><br />";

                            BodyText += "<b>Subject : Notice of Next Meeting of the " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["CommitteeName"].ToString());

                            BodyText += "</b><br />";

                            BodyText += "<br />";
                            BodyText += "The next meeting of the " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["CommitteeName"].ToString()) +
                                " is scheduled to be held on " + Convert.ToDateTime(dtMeeting.Rows[0]["MeetingDate"].ToString()).ToString("dd-MMM-yyyy") +
                                " at " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["MeetingTime"].ToString()) + " Hrs. at " + HttpUtility.HtmlEncode(dtMeeting.Rows[0]["Venue"].ToString()) + "<br />";
                            BodyText += "<br />";
                            BodyText += "The Agenda Note will be sent to you in due course.<br />";
                            BodyText += "<br />";
                            BodyText += "You are requested to kindly make it convenient to attend the above meeting.<br />";
                            BodyText += "<br />";
                            BodyText += "<br />";
                            BodyText += "Thanking You,<br />";
                            BodyText += "<br />";
                            BodyText += "Yours faithfully,<br />";
                            BodyText += "<br />";
                            BodyText += "<br />";
                            BodyText += "<br />";

                            if (CompanySecretary != string.Empty)
                            {
                                BodyText += "<b>(" + HttpUtility.HtmlEncode(CompanySecretary) + ")</b><br />";
                                BodyText += "<b>" + HttpUtility.HtmlEncode(CompanySecretaryDesign) + "</b>";
                            }
                            else
                            {
                                BodyText += "<b>Authorized Signatory</b>";
                            }

                            BodyText += "<br />";
                            BodyText += "</td>";
                            BodyText += "</tr>";
                            BodyText += "</table>";


                            string Subject = "Notice of Next Meeting of the " + dtMeeting.Rows[0]["CommitteeName"].ToString();

                            // "Success", or "Error: ..." already written to the error log by Mail_Mgr
                            // Step ML2c: ToRequired: one mail per member; without a valid To address it fails and is counted
                            if (Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, null, true) == "Success")
                            {
                                sent += 1;
                                noticeSent = sent;   // step SX4 (R1)
                            }
                            else
                                failed += 1;
                        }
                    }

                    // Step SX4 (R1): a mail that fails inside Mail_Mgr.SendWebEmail (SMTP settings, server, address;
                    // it catches and logs every exception and returns "Error: ...") is counted here, so this is the
                    // message of a mail failure. Nothing records who got the notice: Send Mail again mails every member
                    // with an address again. A member address that is not valid also fails here (ToRequired, step ML2c).
                    // SMTP Configuration is Admin only, hence "your BMMS Admin"; Member Master is the Controller's own.
                    if (failed > 0 && sent == 0)
                        result = "No notice was sent: " + failed + " mail(s) could not be sent. Ask your BMMS Admin to "
                            + "check SMTP Configuration, or check the members' e-mail addresses in Member Master, then "
                            + "press Send Mail again.";
                    else
                    {
                        result = "Notice sent to " + sent + " of " + membersWithMail + " members.";
                        if (failed > 0)
                            result += " " + failed + " mail(s) could not be sent. Check those members' e-mail addresses "
                                + "in Member Master, or ask your BMMS Admin to check SMTP Configuration, then press Send "
                                + "Mail again; every member gets the notice again, including those who already have it.";
                    }

                    if (noMail.Count > 0)
                        result += " " + noMail.Count + " member(s) have no e-mail address: "
                                + HttpUtility.HtmlEncode(string.Join(", ", noMail.ToArray())) + ".";

                    if (failed > 0 && sent == 0)
                        noticeKind = MessageKind.Error;
                    else if (failed > 0 || noMail.Count > 0)
                        noticeKind = MessageKind.Warning;
                    else
                        noticeKind = MessageKind.Success;
                }
                catch (Exception)
                {
                    throw;
                }
                finally
                {

                }
            }
            //System.Diagnostics.Process.Start(sFilePDF);

            return result;
        }
        #endregion

        #region btnCreatePDF_Click
        protected void btnCreatePDF_Click(object sender, EventArgs e)
        {
            // Built in memory and opened by ViewReport.aspx?pdf=1; nothing is written to ~/Files/PDF (step 26).
            // Two pop-ups of the same user at once: the last one built wins.
            MsgHide();
            pnlNoticeDownload.Visible = false;

            // Step SX4 (R3): the meeting as saved now (Meeting Master), read once for the date rule and the letters
            DataTable dtMeeting = ReadMeetingNow();
            if (dtMeeting == null)
            {
                MsgDisplay(MeetingGoneMessage);
                return;
            }

            // Step SP3b2: the meeting date, read again now; no PDF is built (step SX4: from that same read)
            string datePassed = MeetingDatePassedText(dtMeeting, NoticeNotCreatedDatePassedMessage);
            if (datePassed != string.Empty)
            {
                MsgDisplay(datePassed);
                return;
            }

            byte[] pdf = CreatePDF(dtMeeting);

            if (pdf != null)
            {
                Session["ReportPdf"] = pdf;
                Session["ReportPdfName"] = "Notice";
                // Step SX4 (R5): the report kind names only a Minutes or Followup report; this one is not
                Session.Remove("ViewReportKind");
                ScriptManager.RegisterStartupScript(this, this.GetType(), "r", "javascript:popup(825,500,'ViewReport.aspx?pdf=1','Notice');", true);
                pnlNoticeDownload.Visible = true;
            }
        }
        #endregion

        #region CreatePDF
        // The notice letters as PDF bytes; null when the meeting has no members (step 26). Step SX4 (R3): dtMeeting is
        // the meeting read at the click (ReadMeetingNow): the venue, date and time as saved in Meeting Master.
        private byte[] CreatePDF(DataTable dtMeeting)
        {
            int MeetingId = int.Parse(ddlMeeting.SelectedValue);
            int CommitteeId = int.Parse(ddlCommittee.SelectedValue);

            Document pdfDocument = new Document();
            MemoryStream pdfStream = new MemoryStream();
            byte[] pdf = null;

            DataTable dtCommitteeMember = new DataTable();
            dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberByMeetingId(MeetingId); // MeetingMgr.GetMeetingFullMember(MeetingId, CommitteeId);

            DataTable dtCompanySecretary = UserMgr.GetCompanySecretary(MeetingId);
            string CompanySecretary = string.Empty;
            string CompanySecretaryDesign = string.Empty;

            if (dtCompanySecretary.Rows.Count > 0)
            {
                CompanySecretary = dtCompanySecretary.Rows[0]["CompanySecretary"].ToString();
                CompanySecretaryDesign = dtCompanySecretary.Rows[0]["DesignationName"].ToString();
            }

            if (dtCommitteeMember.Rows.Count <= 0)
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "msg", "alert('No Committee-Member or Meeting-Members Available');", true);
                ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
            }
            else if (PdfFonts.HasIndicText(dtCommitteeMember, "MemberName", "Address1", "Address2", "Address3", "CityName", "State_Name")
                || PdfFonts.HasIndicText(dtMeeting, "CommitteeName", "MeetingTime", "Venue")
                || PdfFonts.HasIndicText(CompanySecretary, CompanySecretaryDesign) || PdfFonts.OrganisationHasIndicText())
            {
                // Tamil or Hindi text: no PDF; the notice by Send Mail shows it (step U1b)
                MsgDisplay(PdfFonts.IndicTextMessageFor("use Send Mail"));
            }
            //else if (CompanySecretary == string.Empty)
            //{
            //    ScriptManager.RegisterStartupScript(this, this.GetType(), "msg", "alert('No such `In Attendance` meeting member tagging record for this meeting.');", true);
            //    ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
            //}
            else
            {
                try
                {
                    PdfWriter writer = PdfWriter.GetInstance(pdfDocument, pdfStream);
                    pdfDocument.Open();
                    pdfDocument.SetMargins(45f, 45f, 60f, 60f);

                    CommitteeBAL commiteeBal = CommitteeMgr.GetCommitteeByCommitteeId(CommitteeId);
                    bool IsBoard = false;
                    if (commiteeBal.Board == 1)
                        IsBoard = true;

                    for (int i = 0; i < dtCommitteeMember.Rows.Count; i++)
                    {
                        Paragraph paragraph = PdfFonts.Paragraph(" ");
                        pdfDocument.Add(paragraph);

                        PDFUtilities.AddCompanyLogo(pdfDocument);

                        Paragraph para = PdfFonts.Paragraph(OrganisationDetails.Current.OfficeLineUpper);
                        para.Alignment = Element.ALIGN_CENTER;
                        if (OrganisationDetails.Current.OfficeLineUpper != string.Empty)
                            pdfDocument.Add(para);

                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));

                        para = PdfFonts.Paragraph("Date : " + System.DateTime.Now.ToString("dd-MMM-yyyy"));
                        para.Alignment = Element.ALIGN_RIGHT;
                        pdfDocument.Add(para);

                        pdfDocument.Add(PdfFonts.Paragraph("To"));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph(dtCommitteeMember.Rows[i]["MemberName"].ToString()));
                        pdfDocument.Add(PdfFonts.Paragraph(dtCommitteeMember.Rows[i]["Address1"].ToString()));
                        pdfDocument.Add(PdfFonts.Paragraph(dtCommitteeMember.Rows[i]["Address2"].ToString()));
                        pdfDocument.Add(PdfFonts.Paragraph(dtCommitteeMember.Rows[i]["Address3"].ToString()));
                        pdfDocument.Add(PdfFonts.Paragraph(dtCommitteeMember.Rows[i]["CityName"].ToString()));
                        pdfDocument.Add(PdfFonts.Paragraph(dtCommitteeMember.Rows[i]["State_Name"].ToString()));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph("Dear Sir/Madam,"));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));

                        string strSubject = string.Empty;
                        strSubject = "Subject : Notice of Next Meeting of the " + dtMeeting.Rows[0]["CommitteeName"].ToString();

                        pdfDocument.Add(PdfFonts.Paragraph(strSubject));

                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        //string test = dtMeeting.Rows[0]["Venue"].ToString();
                        //string tes1t = dtMeeting.Rows[0]["Venue"].ToString().Replace("\n", " ");
                        pdfDocument.Add(PdfFonts.Paragraph("The next meeting of the " + dtMeeting.Rows[0]["CommitteeName"].ToString() +
                            " is scheduled to be held on " + Convert.ToDateTime(dtMeeting.Rows[0]["MeetingDate"].ToString()).ToString("dd-MMM-yyyy") +
                            " at " + dtMeeting.Rows[0]["MeetingTime"].ToString() + " Hrs. at " + dtMeeting.Rows[0]["Venue"].ToString().Replace("\n", " ")));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph("The Agenda Note will be sent to you in due course."));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph("You are requested to kindly make it convenient to attend the above meeting."));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph("Thanking You,"));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph("Yours faithfully,"));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));

                        if (CompanySecretary != string.Empty)
                        {
                            pdfDocument.Add(PdfFonts.Paragraph("(" + CompanySecretary + ")"));
                            pdfDocument.Add(PdfFonts.Paragraph(CompanySecretaryDesign));
                        }
                        else
                        {
                            pdfDocument.Add(PdfFonts.Paragraph("Authorized Signatory"));
                        }

                        pdfDocument.Add(PdfFonts.Paragraph(Environment.NewLine));
                        pdfDocument.Add(new Paragraph());
                        pdfDocument.Add(PdfFonts.Paragraph(""));
                        pdfDocument.Add(PdfFonts.Paragraph(""));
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

                pdf = pdfStream.ToArray();
            }

            return pdf;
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
            MsgHide();
            if (ddlCommittee.SelectedIndex <= 0)
            {
                ddlMeeting.Items.Clear();
                pnlNoticeDownload.Visible = false;
                pnlNoticeDetails.Visible = false;
            }
            if (ddlCommittee.SelectedIndex > 0)
            {
                LoadMeeting(Convert.ToInt32(ddlCommittee.SelectedValue));
                pnlNoticeDetails.Visible = false;
                pnlNoticeDownload.Visible = false;
            }
        }
        #endregion

        #region ddlMeeting_SelectedIndexChanged
        protected void ddlMeeting_SelectedIndexChanged(object sender, EventArgs e)
        {
            MsgHide();
            pnlNoticeDetails.Visible = false;
            pnlNoticeDownload.Visible = false;
            if (ddlMeeting.SelectedIndex > 0)
            {
                // Step SX4 (R3): shown for information; the clicks read the meeting again (ReadMeetingNow), so nothing
                // is kept in ViewState
                if (ReadMeetingNow() == null)
                {
                    MsgDisplay(MeetingGoneMessage);
                    return;
                }

                pnlNoticeDetails.Visible = true;
                pnlNoticeDownload.Visible = false;
            }
        }
        #endregion

        #region ReadMeetingNow, ShowMeeting (step SX4, R3)
        // Step SX4 (R3, owner decision): the chosen meeting as saved in Meeting Master, read now; the three boxes are
        // filled from it (they are read-only and never read back). Null when no meeting is chosen or it no longer exists.
        private DataTable ReadMeetingNow()
        {
            int MeetingId;
            if (!int.TryParse(ddlMeeting.SelectedValue, out MeetingId) || MeetingId <= 0)
                return null;

            DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);
            if (dtMeeting == null || dtMeeting.Rows.Count == 0)
                return null;

            ShowMeeting(dtMeeting);
            return dtMeeting;
        }

        private void ShowMeeting(DataTable dtMeeting)
        {
            object meetingDate = dtMeeting.Rows[0]["MeetingDate"];
            txtMeetingVenue.Text = dtMeeting.Rows[0]["Venue"].ToString();
            txtMeetingDate.Text = meetingDate == DBNull.Value || meetingDate.ToString().Trim() == string.Empty
                ? string.Empty : Convert.ToDateTime(meetingDate).ToString("dd-MMM-yyyy");
            txtMeetingTime.Text = dtMeeting.Rows[0]["MeetingTime"].ToString();
        }
        #endregion

        #region SentBeforeFailureText (step SX4, R1)
        // Step SX4 (R1): what Send Mail sent before an unexpected failure, as the first sentence of the failure message
        private string SentBeforeFailureText()
        {
            if (noticeSent <= 0)
                return "No notice was sent.";

            if (noticeSent >= noticeMembersWithMail)
                return "The notice went to all " + noticeSent + " members with an e-mail address before the failure; "
                    + "a new Send Mail sends it to every member again.";

            return "The notice went to " + noticeSent + " of " + noticeMembersWithMail + " members with an e-mail address before "
                + "the failure; the others were not sent it, and a new Send Mail sends it to every member again.";
        }
        #endregion

        #region MeetingDatePassedText
        // Step SP3b2: the refusal text (Format holds {0} for the meeting date, dd-MMM-yyyy as on this page) when the
        // selected meeting's saved date is before the business date (Common.BusinessToday, the date of the procedures);
        // empty when the notice is allowed (on or before the meeting date, or a meeting with no date: the rule of
        // MeetingMgr.IsMeetingOpenForChange). Step SX4 (R3): dtMeeting is the meeting read at the click (ReadMeetingNow),
        // the same read the notice then uses.
        private string MeetingDatePassedText(DataTable dtMeeting, string Format)
        {
            object meetingDate = dtMeeting.Rows[0]["MeetingDate"];
            if (MeetingMgr.IsMeetingOpenForChange(meetingDate, Common.BusinessToday()))
                return string.Empty;

            return string.Format(Format, Convert.ToDateTime(meetingDate).ToString("dd-MMM-yyyy"));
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
