using System;
using System.Collections.Generic;
using System.Text;
using System.IO;
using System.Web;
using System.Data;
using iTextSharp.text.pdf;
using iTextSharp.text;
using iTextSharp.text.html.simpleparser;
using System.Collections;
using iTextSharp.text.html;
using System.Xml;
using PDFBuilder;

namespace BMMSBAL
{
    public class PDFUtilities
    {

        #region CreateCell
        // In Noto Serif 12 (PdfFonts, step U1b)
        public static PdfPCell CreateCell(string TextValue, float BorderWidth, int AlignText, int ColSpan)
        {
            PdfPCell cell = new PdfPCell(PdfFonts.Phrase(TextValue, PdfFonts.Get(12, Font.NORMAL)));
            cell.Colspan = ColSpan;

            cell.BorderWidth = BorderWidth;

            cell.HorizontalAlignment = AlignText; //0=Left, 1=Centre, 2=Right
            return cell;
        }
        #endregion

        #region CreateDesignCell
        public static PdfPCell CreateDesignCell(string TextValue, float BorderWidth, int AlignText, int ColSpan, Font fnt)
        {
            PdfPCell cell = new PdfPCell(PdfFonts.Phrase(TextValue, fnt));
            cell.Colspan = ColSpan;

            cell.BorderWidth = BorderWidth;

            cell.HorizontalAlignment = AlignText; //0=Left, 1=Centre, 2=Right
            return cell;
        }
        #endregion

        #region AddHTMLText
        // The HTML in Noto Serif, whatever font it names (PdfFonts, step U1b)
        public static void AddHTMLText(Document Pdf_Document, string HTML_Text)
        {
            ArrayList lt = HTMLWorker.ParseToList(new StringReader(PdfFonts.PrintableHtml(HTML_Text)), null, PdfFonts.HtmlWorkerProps());

            for (int l = 0; l < lt.Count; ++l)
            {

                try
                {
                    Pdf_Document.Add((IElement)lt[l]);
                }
                catch
                {
                }
            }

        }
        #endregion

        #region GenerateHTMLPdf
        public static void GenerateHTMLPdf(string fName, string fCSSName)
        {
            //Page sizes are found in iTextSharp.text.PageSize
            HtmlToPdfBuilder builder = new HtmlToPdfBuilder(PageSize.LETTER);

            HtmlPdfPage first = builder.AddPage();
            //also found at builder[0]

            HtmlPdfPage second = builder.AddPage();

            first.AppendHtml("<h1>Hello World</h1>");

            //you can also use params for formatting
            second.AppendHtml("<h1>{0}</h1><span>{0}</span>", "Hello Second Page", "Another Param");

            //add individual styles
            builder.AddStyle("H1", "color:#F00");
            builder.AddStyle("p", "font-weight:bold;text-decoration:underline;");

            //import an entire sheet
            builder.ImportStylesheet(fCSSName);

            byte[] file = builder.RenderPdf();
            File.WriteAllBytes(fName, file);

        }
        #endregion

        #region AddHeaderPageNo
        public static void AddHeaderPageNo(Document Pdf_Document)
        {

            HeaderFooter header = new HeaderFooter(PdfFonts.Phrase("Page No: ", PdfFonts.Get(12, Font.NORMAL)), true);
            header.Border = Rectangle.NO_BORDER;
            header.Alignment = Element.ALIGN_RIGHT;
            Pdf_Document.Header = header;

        }
        #endregion

        #region AddFooterPageNo
        public static void AddFooterPageNo(Document Pdf_Document)
        {

            HeaderFooter footer = new HeaderFooter(PdfFonts.Phrase("Page No: ", PdfFonts.Get(12, Font.NORMAL)), true);
            footer.Border = Rectangle.NO_BORDER;
            footer.Alignment = Element.ALIGN_RIGHT;
            Pdf_Document.Footer = footer;

        }
        #endregion

        #region AddAgendaText
        public static void AddAgendaText(Document pdfDocument, PdfWriter writer, string fileName)
        {

            int rotation;
            PdfContentByte cb = writer.DirectContent;
            PdfImportedPage page;

            PdfReader reader = new PdfReader(fileName);
            int n = reader.NumberOfPages;
            int i = 0;

            while (i < n)
            {
                i++;
                pdfDocument.SetPageSize(reader.GetPageSizeWithRotation(i));

                //PDFUtilities.AddFooterPageNo(pdfDocument);
                pdfDocument.NewPage();

                page = writer.GetImportedPage(reader, i);
                rotation = reader.GetPageRotation(i);
                if (rotation == 90 || rotation == 270)
                {
                    cb.AddTemplate(page, 0, -1f, 1f, 0, 0, reader.GetPageSizeWithRotation(i).Height);
                }
                else
                {
                    cb.AddTemplate(page, 1f, 0, 0, 1f, 0, 0);
                }
                n = reader.NumberOfPages;
            }

            //PDFUtilities.AddFooterPageNo(pdfDocument);
            pdfDocument.NewPage();


        }
        #endregion

        #region TryAddAgendaText (step SX4, R11)
        /// <summary>
        /// Step SX4 (R11): adds the pages of an agenda text or attachment PDF like AddAgendaText, but a file that is
        /// missing or cannot be read as a PDF does not stop the report: a line in its place says so
        /// ("[What] of agenda [AgendaNo] could not be added: the file is missing or is not a readable PDF."), one
        /// error-log line gives the file and the reason, and false is returned so the page can name the agenda.
        /// The file is opened, and each page imported, before a page is started, so a failure leaves no empty page;
        /// pages already copied before a later page fails stay in the report.
        /// </summary>
        public static bool TryAddAgendaText(Document pdfDocument, PdfWriter writer, string fileName, string What, string AgendaNo,
                                            string ClassName, string MethodName)
        {
            PdfReader reader;
            try
            {
                if (!File.Exists(fileName))
                    throw new FileNotFoundException("The file does not exist.");

                reader = new PdfReader(fileName);
                PdfContentByte cb = writer.DirectContent;
                int n = reader.NumberOfPages;

                for (int i = 1; i <= n; i++)
                {
                    PdfImportedPage page = writer.GetImportedPage(reader, i);
                    int rotation = reader.GetPageRotation(i);

                    pdfDocument.SetPageSize(reader.GetPageSizeWithRotation(i));
                    pdfDocument.NewPage();

                    if (rotation == 90 || rotation == 270)
                        cb.AddTemplate(page, 0, -1f, 1f, 0, 0, reader.GetPageSizeWithRotation(i).Height);
                    else
                        cb.AddTemplate(page, 1f, 0, 0, 1f, 0, 0);
                }

                pdfDocument.NewPage();
                return true;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(ClassName, MethodName, What + " of agenda " + AgendaNo + " left out of the PDF ("
                    + Path.GetFileName(fileName) + "): " + ex.GetType().Name + ": " + ex.Message);

                pdfDocument.SetPageSize(PageSize.A4);
                pdfDocument.NewPage();
                pdfDocument.Add(PdfFonts.Paragraph(What + " of agenda " + AgendaNo
                    + " could not be added: the file is missing or is not a readable PDF."));
                pdfDocument.NewPage();
                return false;
            }
            // The reader is not closed here (as AddAgendaText): the writer copies the imported pages when the document
            // is closed.
        }

        /// <summary>
        /// Step SX4 (R11): the page's message after a report was made without some files. LeftOut holds one entry per
        /// file, "agenda [no] ([what])". Plain text: the caller HTML-encodes it for a message block or
        /// JavaScriptStringEncodes it for a pop-up.
        /// </summary>
        public static string LeftOutFilesMessage(string ReportName, List<string> LeftOut)
        {
            bool one = LeftOut.Count == 1;
            return "The " + ReportName + " was made without " + (one ? "1 file" : LeftOut.Count + " files") + ": "
                + string.Join("; ", LeftOut.ToArray()) + ". "
                + (one ? "Its place in the PDF says so." : "Their places in the PDF say so.")
                + " The rest of the report is complete. Have the file" + (one ? "" : "s")
                + " attached again on Agenda Entry, or ask your BMMS support to put "
                + (one ? "it" : "them") + " back.";
        }
        #endregion

        #region AddParagraph
        public static void AddParagraph(Document pdfDocument, string strMessage, Font fntFormat, int intAlign)
        {
            Paragraph para = PdfFonts.Paragraph(strMessage, fntFormat);
            para.Alignment = intAlign;
            pdfDocument.Add(para);
        }
        #endregion

        #region HtmlReportToPdf
        // An HTML report (Session["ViewReport"]: minutes, minutes extract, followup; the Governance Matrix
        // exports) as PDF bytes, built in memory; nothing is written to disk. HTMLWorker keeps the text and
        // tables but not the page layout (widths, floats, borders); the browser's Print (Save as PDF) gives
        // the faithful copy. Each part between page breaks (HTML_Report.HTML_PageBreak) starts a new page,
        // and a part that cannot be converted is replaced by a note without losing the others.
        //
        // Step SX12: the HTML is cut at each print header (ReportHeader.Html, between its markers) and the
        // PDF header (ReportHeader.AddToPdf) is put at the cut. The tags still open at a cut are closed
        // before it and opened again after it, so HTMLWorker gives back everything before the header
        // before it, and everything after it after it (a header kept inside a <div> came out where that
        // <div> ended). The HTML header and its logo link never reach HTMLWorker.
        public static byte[] HtmlReportToPdf(string HtmlText)
        {
            string html = HtmlText == null ? string.Empty : HtmlText;

            MemoryStream pdfStream = new MemoryStream();
            Document pdfDocument = new Document(PageSize.A4, 50f, 50f, 40f, 40f);

            try
            {
                PdfWriter.GetInstance(pdfDocument, pdfStream);
                pdfDocument.Open();

                bool written = false;   // anything on any page
                string[] parts = html.Split(new string[] { HTML_Report.HTML_PageBreak() }, StringSplitOptions.None);

                for (int i = 0; i < parts.Length; i++)
                {
                    if (i > 0)
                        pdfDocument.NewPage();

                    List<string> pieces = SplitAtHeaders(parts[i]);
                    for (int k = 0; k < pieces.Count; k++)
                    {
                        if (k > 0)
                        {
                            if (ReportHeader.AddToPdf(pdfDocument))
                                written = true;
                        }

                        if (pieces[k].Trim() == string.Empty)
                            continue;

                        if (!AddHtmlPart(pdfDocument, pieces[k], ref written)
                            && !AddHtmlPart(pdfDocument, System.Text.RegularExpressions.Regex.Replace(pieces[k], "<img[^>]*>", string.Empty,
                                                             System.Text.RegularExpressions.RegexOptions.IgnoreCase), ref written))
                        {
                            pdfDocument.Add(PdfFonts.Paragraph("[This part of the report could not be converted to PDF. Use Print instead.]"));
                            written = true;
                        }
                    }
                }

                // A document needs at least one element. Step SX12: added only when the report gave nothing; it
                // used to come first and stood as an empty line above the print header.
                if (!written)
                    pdfDocument.Add(PdfFonts.Paragraph(" "));
            }
            finally
            {
                pdfDocument.Close();
            }

            return pdfStream.ToArray();
        }

        // False when the part cannot be parsed (for example an image that cannot be read). In Noto Serif (step U1b).
        // Written becomes true when an element is added (step SX12).
        private static bool AddHtmlPart(Document Pdf_Document, string HTML_Text, ref bool Written)
        {
            ArrayList lt;

            try
            {
                lt = HTMLWorker.ParseToList(new StringReader(PdfFonts.PrintableHtml(HTML_Text)), null, PdfFonts.HtmlWorkerProps());
            }
            catch
            {
                return false;
            }

            for (int l = 0; l < lt.Count; ++l)
            {
                try
                {
                    Pdf_Document.Add((IElement)lt[l]);
                    Written = true;
                }
                catch
                {
                }
            }

            return true;
        }

        private static readonly System.Text.RegularExpressions.Regex HeaderBlock = new System.Text.RegularExpressions.Regex(
            System.Text.RegularExpressions.Regex.Escape(ReportHeader.StartMarker) + ".*?" + System.Text.RegularExpressions.Regex.Escape(ReportHeader.EndMarker),
            System.Text.RegularExpressions.RegexOptions.Singleline);

        private static readonly System.Text.RegularExpressions.Regex TagPattern = new System.Text.RegularExpressions.Regex(
            "<!--.*?-->|<(/?)([A-Za-z][A-Za-z0-9]*)\\b[^>]*?(/?)>", System.Text.RegularExpressions.RegexOptions.Singleline);

        private static readonly string[] VoidTags = { "area", "base", "br", "col", "hr", "img", "input", "link", "meta", "param", "wbr" };

        // The HTML cut at each marked print header (the header itself left out). The tags open at a cut
        // are closed at the end of the piece before it and opened again, as they were, at the start of the
        // piece after it.
        private static List<string> SplitAtHeaders(string Html)
        {
            List<string> pieces = new List<string>();
            System.Text.RegularExpressions.MatchCollection headers = HeaderBlock.Matches(Html);
            if (headers.Count == 0)
            {
                pieces.Add(Html);
                return pieces;
            }

            List<KeyValuePair<string, string>> open = new List<KeyValuePair<string, string>>();   // name, opening tag
            string reopen = string.Empty;
            int from = 0;

            foreach (System.Text.RegularExpressions.Match header in headers)
            {
                string piece = Html.Substring(from, header.Index - from);
                TrackOpenTags(piece, open);

                StringBuilder close = new StringBuilder();
                StringBuilder again = new StringBuilder();
                for (int i = open.Count - 1; i >= 0; i--)
                    close.Append("</").Append(open[i].Key).Append(">");
                for (int i = 0; i < open.Count; i++)
                    again.Append(open[i].Value);

                pieces.Add(reopen + piece + close.ToString());
                reopen = again.ToString();
                from = header.Index + header.Length;
            }

            pieces.Add(reopen + Html.Substring(from));
            return pieces;
        }

        // The open tags after Html, given those open before it (a closing tag closes the last open tag of its name)
        private static void TrackOpenTags(string Html, List<KeyValuePair<string, string>> Open)
        {
            foreach (System.Text.RegularExpressions.Match m in TagPattern.Matches(Html))
            {
                if (!m.Groups[2].Success || m.Groups[2].Value == string.Empty)
                    continue;   // a comment

                string name = m.Groups[2].Value.ToLowerInvariant();
                if (Array.IndexOf(VoidTags, name) >= 0 || m.Groups[3].Value == "/")
                    continue;

                if (m.Groups[1].Value == "/")
                {
                    for (int i = Open.Count - 1; i >= 0; i--)
                    {
                        if (Open[i].Key == name)
                        {
                            Open.RemoveRange(i, Open.Count - i);
                            break;
                        }
                    }
                }
                else
                {
                    Open.Add(new KeyValuePair<string, string>(name, m.Value));
                }
            }
        }
        #endregion

        #region GeneratePayRollStatement(DataTable dt)
        public static void GeneratePayRollStatement(DataTable dt)
        {

            string XMLFileName = HttpContext.Current.Server.MapPath(@"~/ReportXML/PayRollStatement.xml");

            XmlDocument xmlDocument = null;
            XmlNode xmlNode = null;

            string sFilePDF = HttpContext.Current.Server.MapPath(@"~/Downloads/PDF/PayRollStatement.pdf");

            Document document = new Document(PageSize.A4.Rotate(), 10, 10, 10, 10);

            try
            {
                xmlDocument = new XmlDocument();

                xmlDocument.Load(XMLFileName);

                PdfWriter writer = PdfWriter.GetInstance(document,
                                 new FileStream(sFilePDF, FileMode.Create));
                PdfPTable datatable = null;

                document.Open();

                Font fontCompanyName = FontFactory.GetFont(FontFactory.HELVETICA, 12, Font.BOLD);
                Font fontAddress = FontFactory.GetFont(FontFactory.HELVETICA, 8, Font.NORMAL);
                Font fontTitle = FontFactory.GetFont(FontFactory.HELVETICA, 10, Font.BOLD);
                Font fontHeadBold = FontFactory.GetFont(FontFactory.HELVETICA, 7, Font.BOLD);
                Font fontInnerNormal = FontFactory.GetFont(FontFactory.HELVETICA, 7, Font.NORMAL);
                Font fontInnerBold = FontFactory.GetFont(FontFactory.HELVETICA, 7, Font.BOLD);
                Font fontWhite = FontFactory.GetFont(FontFactory.HELVETICA, 10, Font.BOLD, Color.WHITE);

                xmlNode = xmlDocument.SelectSingleNode("PayRollStatement");
                foreach (XmlNode xmlNode1 in xmlNode)
                {
                    if (xmlNode1.Name == "MySetting")
                    {
                        foreach (XmlNode childNode in xmlNode1)
                        {

                            string strColSpan = childNode.Attributes["ColSpan"].Value;
                            string strName = childNode.Attributes["Name"].Value;
                            string strAddress = childNode.Attributes["Address"].Value;
                            string strLogoUrl = childNode.Attributes["LogoUrl"].Value;
                            string strLogoVisible = childNode.Attributes["LogoVisible"].Value;
                            string strPeriodname = childNode.Attributes["Periodname"].Value;
                            string strGrade = childNode.Attributes["Grade"].Value;

                            datatable = new PdfPTable(1);
                            datatable.DefaultCell.Padding = 3;
                            datatable.WidthPercentage = 100; // percentage
                            datatable.DefaultCell.BorderWidth = 0.0f;
                            datatable.DefaultCell.HorizontalAlignment = Element.ALIGN_CENTER;
                            datatable.DefaultCell.VerticalAlignment = Element.ALIGN_MIDDLE;

                            datatable.AddCell(new Phrase(strName, fontCompanyName));
                            datatable.AddCell(new Phrase(strAddress, fontAddress));
                            datatable.AddCell(new Phrase("", fontHeadBold));
                            datatable.AddCell(new Phrase("PayRoll Statement for the period of " + strPeriodname, fontTitle));

                            datatable.DefaultCell.HorizontalAlignment = Element.ALIGN_LEFT;
                            datatable.DefaultCell.VerticalAlignment = Element.ALIGN_MIDDLE;
                            datatable.AddCell(new Phrase("Grade : " + strGrade, fontHeadBold));

                            document.Add(datatable);
                        }
                    }
                }


                int NumColumns = dt.Columns.Count;

                Table table = new Table(NumColumns);

                table.Padding = 2;
                table.Spacing = 0;

                int valCol = NumColumns - 7;
                float valWidth = 65 / valCol;

                float[] headerwidths = new float[NumColumns]; // = { 9, 4, 8, 10, 8, 11, 9, 7, 9, 10, 4, 10 }; // percentage

                headerwidths[0] = 3.0f;
                headerwidths[1] = 5.0f;
                headerwidths[2] = 8.0f;
                headerwidths[3] = 3.0f;
                headerwidths[4] = 4.0f;
                headerwidths[5] = 4.0f;

                for (int w = 6; w < NumColumns - 1; w++)
                    headerwidths[w] = valWidth;

                headerwidths[NumColumns - 1] = 8;

                table.Widths = headerwidths;
                table.WidthPercentage = 100;

                table.BorderWidth = 0.5f;

                xmlNode = xmlDocument.SelectSingleNode("PayRollStatement/MyFirstHead");
                foreach (XmlNode childNode in xmlNode)
                {
                    string strName = childNode.Attributes["Name"].Value;
                    string strRowSpan = childNode.Attributes["RowSpan"].Value;
                    string strColSpan = childNode.Attributes["ColSpan"].Value;

                    Cell cell = new Cell(new Phrase(strName, fontHeadBold));
                    cell.Header = true;
                    cell.Rowspan = int.Parse(strRowSpan);
                    cell.Colspan = int.Parse(strColSpan);
                    cell.HorizontalAlignment = Element.ALIGN_CENTER;
                    cell.VerticalAlignment = Element.ALIGN_MIDDLE;
                    table.AddCell(cell);
                }

                xmlNode = xmlDocument.SelectSingleNode("PayRollStatement/MySecondHead");
                foreach (XmlNode childNode in xmlNode)
                {
                    string strName = childNode.Attributes["Name"].Value;

                    Cell cell = new Cell(new Phrase(strName, fontHeadBold));
                    cell.Header = true;
                    cell.HorizontalAlignment = Element.ALIGN_CENTER;
                    cell.VerticalAlignment = Element.ALIGN_MIDDLE;
                    table.AddCell(cell);
                }

                table.EndHeaders();

                table.DefaultHorizontalAlignment = Element.ALIGN_CENTER;
                table.DefaultVerticalAlignment = Element.ALIGN_MIDDLE;
                int rowCount = 0;

                xmlNode = xmlDocument.SelectSingleNode("PayRollStatement");
                foreach (XmlNode xmlNode1 in xmlNode)
                {
                    if (xmlNode1.Name == "Myrow")
                    {
                        if (rowCount % 2 == 1)
                        {
                            //table.DefaultCellGrayFill = 0.9f;
                        }

                        foreach (XmlNode childNode in xmlNode1)
                        {

                            string strAlign = childNode.Attributes["Align"].Value;
                            string tableRow = childNode.Attributes["Value"].Value;

                            if (strAlign == "AlignCenter")
                            {
                                Cell cell = new Cell(new Phrase(tableRow, fontInnerNormal));
                                cell.HorizontalAlignment = Element.ALIGN_CENTER;
                                table.AddCell(cell);
                            }
                            if (strAlign == "AlignLeft")
                            {
                                Cell cell = new Cell(new Phrase(tableRow, fontInnerNormal));
                                cell.HorizontalAlignment = Element.ALIGN_LEFT;
                                table.AddCell(cell);
                            }
                            if (strAlign == "AlignRight")
                            {
                                Cell cell = new Cell(new Phrase(tableRow, fontInnerNormal));
                                cell.HorizontalAlignment = Element.ALIGN_RIGHT;
                                table.AddCell(cell);
                            }
                            if (strAlign == "AlignRightBold")
                            {
                                Cell cell = new Cell(new Phrase(tableRow, fontInnerBold));
                                cell.HorizontalAlignment = Element.ALIGN_RIGHT;
                                table.AddCell(cell);
                            }
                            if (strAlign == "AlignSpace")
                            {
                                string strSpace = "_".PadLeft(30, '_');
                                Cell cell = new Cell(new Phrase(strSpace, fontWhite));
                                table.AddCell(cell);
                            }
                        }

                        if (rowCount % 2 == 1)
                        {
                            table.DefaultCellGrayFill = 1.0f;
                        }

                        rowCount += 1;
                    }
                }


                Cell cell1 = new Cell(new Phrase("Total", fontInnerBold));
                cell1.HorizontalAlignment = Element.ALIGN_CENTER;
                cell1.Rowspan = 1;
                cell1.Colspan = 6;
                table.AddCell(cell1);

                xmlNode = xmlDocument.SelectSingleNode("PayRollStatement/MyTotal");
                foreach (XmlNode childNode in xmlNode)
                {
                    string tableRow = childNode.Attributes["Value"].Value;

                    if (tableRow != ".")
                    {
                        Cell cell = new Cell(new Phrase(tableRow, fontInnerBold));
                        cell.HorizontalAlignment = Element.ALIGN_RIGHT;
                        cell.Rowspan = 1;
                        cell.Colspan = 1;
                        table.AddCell(cell);
                    }
                    else
                        table.AddCell(" ");
                }

                document.Add(table);

            }
            catch (Exception ex)
            {
                //VictoryBO.Utilities.GoToErrPage(className, "GeneratePayRollStatement", ex);
            }
            finally
            {
                document.Close();
            }

        }
        #endregion
    }
}
