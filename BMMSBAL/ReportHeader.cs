using System;
using System.Collections;
using System.Globalization;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using iTextSharp.text;
using iTextSharp.text.pdf;

namespace BMMSBAL
{
    /// <summary>
    /// Step SX12: the one print header of every output (browser Print, PDF, Word). The organisation logo on
    /// the left in a box of at most 18 mm high and 50 mm wide, its proportions kept (scaled up or down to fit
    /// the box, never stretched); the organisation name (bold) and the address line to its right; a rule
    /// line under it. Without a logo the name and the address stand at the left margin, the same sizes.
    ///
    /// Two builders, the same sizes: Html (browser Print and Word; the HTML is kept between two marker
    /// comments) and AddToPdf (every PDF; HtmlReportToPdf puts it in place of the marked HTML header).
    /// The logo size is computed here, in points, and written into the markup, because Word ignores
    /// max-width, max-height and object-fit.
    /// </summary>
    public static class ReportHeader
    {
        #region Sizes
        public const float LogoMaxHeightMm = 18f;
        public const float LogoMaxWidthMm = 50f;
        public const float GapMm = 4f;           // logo to text
        public const float RuleGapMm = 2f;       // logo and text to the rule line
        public const float SpaceAfterMm = 4f;    // rule line to what follows
        public const float NameSizePt = 13f;
        public const float AddressSizePt = 10f;
        public const float RuleWidthPt = 0.75f;
        public const float LineHeight = 1.2f;    // leading, as a multiple of the font size

        /// <summary>The logo as linked from the HTML reports (pages under ~/Report).</summary>
        public const string LogoReportSrc = "../Files/Branding/report-logo.png";

        /// <summary>Around the HTML header, so the PDF and Word exports can find it again.</summary>
        public const string StartMarker = "<!--BMMS-REPORT-HEADER-->";
        public const string EndMarker = "<!--/BMMS-REPORT-HEADER-->";

        private const string LogoCacheKey = "BMMS.ReportHeader.Logo";

        public static float Pt(float Mm)
        {
            return Mm * 72f / 25.4f;
        }

        private static string PtText(float Points)
        {
            return Points.ToString("0.##", CultureInfo.InvariantCulture) + "pt";
        }
        #endregion

        #region Logo
        /// <summary>The logo file and its printed size in points, or Present = false (no file, or not readable).</summary>
        public class LogoInfo
        {
            public bool Present;
            public string FilePath = string.Empty;
            public int PixelWidth;
            public int PixelHeight;
            public float WidthPt;
            public float HeightPt;
        }

        /// <summary>The logo of this request (read once per request).</summary>
        public static LogoInfo Logo
        {
            get
            {
                HttpContext context = HttpContext.Current;
                if (context != null && context.Items[LogoCacheKey] is LogoInfo)
                    return (LogoInfo)context.Items[LogoCacheKey];

                LogoInfo info = ReadLogo(OrganisationDetails.HasLogo ? OrganisationDetails.LogoFilePath : string.Empty);
                if (context != null)
                    context.Items[LogoCacheKey] = info;
                return info;
            }
        }

        /// <summary>The size of the logo in a file: its pixels fitted into the logo box.</summary>
        public static LogoInfo ReadLogo(string FilePath)
        {
            LogoInfo info = new LogoInfo();
            if (string.IsNullOrEmpty(FilePath) || !File.Exists(FilePath))
                return info;

            try
            {
                // iTextSharp reads it as the PDF will: a file it cannot read is no logo anywhere
                iTextSharp.text.Image image = iTextSharp.text.Image.GetInstance(FilePath);
                info.PixelWidth = (int)Math.Round(image.Width);
                info.PixelHeight = (int)Math.Round(image.Height);
            }
            catch
            {
                return info;
            }

            if (info.PixelWidth < 1 || info.PixelHeight < 1)
                return info;

            float boxWidth = Pt(LogoMaxWidthMm);
            float boxHeight = Pt(LogoMaxHeightMm);
            float scale = Math.Min(boxWidth / info.PixelWidth, boxHeight / info.PixelHeight);

            info.WidthPt = info.PixelWidth * scale;
            info.HeightPt = info.PixelHeight * scale;
            info.FilePath = FilePath;
            info.Present = true;
            return info;
        }
        #endregion

        #region Text
        private static string NameText
        {
            get { return OrganisationDetails.Current.Name; }
        }

        // The address line; "City - PIN" at its end is kept on one line (owner, step SX12): its spaces are
        // no-break spaces and its hyphens no-break hyphens (U+2011, in Noto Serif and Times New Roman),
        // because the browser, Word and iTextSharp all break a line after a plain "-".
        private static string AddressText
        {
            get
            {
                OrganisationDetails org = OrganisationDetails.Current;
                string address = org.HeaderAddressLine;
                string cityPin = org.CityPin;
                if (cityPin == string.Empty || !address.EndsWith(cityPin, StringComparison.Ordinal))
                    return address;
                return address.Substring(0, address.Length - cityPin.Length)
                     + cityPin.Replace(' ', '\u00A0').Replace('-', '\u2011');
            }
        }
        #endregion

        #region HTML (browser Print and Word)
        /// <summary>
        /// The header for an HTML report, between StartMarker and EndMarker; empty when there is no logo,
        /// no name and no address. The logo link carries the file's time, so a new logo is not taken from
        /// the browser's cache.
        /// </summary>
        public static string Html()
        {
            LogoInfo logo = Logo;
            string src = LogoReportSrc;
            if (logo.Present)
                src += "?v=" + File.GetLastWriteTimeUtc(logo.FilePath).Ticks.ToString(CultureInfo.InvariantCulture);
            return Html(logo, src);
        }

        /// <summary>The header with the logo linked as LogoSrc (Word: the part of the single-file document).</summary>
        public static string Html(LogoInfo Logo, string LogoSrc)
        {
            string name = NameText;
            string address = AddressText;

            if (!Logo.Present && name == string.Empty && address == string.Empty)
                return string.Empty;

            // Every element states its margin, padding and line height inline (owner, step SX12). Word reads
            // margin 0 as "not set" unless mso-margin-*-alt says 0 too, and Word gives a table's bottom margin
            // to each paragraph inside its cells and none after the table: so the space under the rule is
            // the bottom margin of a <div> around the table, and the table itself has no margin. No empty
            // paragraph and no <br>.
            string rule = "border:none; border-bottom:" + PtText(RuleWidthPt) + " solid #000000; mso-border-bottom-alt:"
                        + PtText(RuleWidthPt) + " solid #000000;";
            string cellPad = "margin:0; padding:0 0 " + PtText(Pt(RuleGapMm)) + " 0; mso-padding-alt:0pt 0pt "
                           + PtText(Pt(RuleGapMm)) + " 0pt;";
            string noSpace = "margin:0; padding:0; mso-margin-top-alt:0pt; mso-margin-bottom-alt:0pt;";

            StringBuilder html = new StringBuilder();
            html.Append(StartMarker);
            html.Append("<div class='bmms-report-header' style='margin:0 0 ").Append(PtText(Pt(SpaceAfterMm)))
                .Append(" 0; padding:0; mso-margin-top-alt:0pt; mso-margin-bottom-alt:").Append(PtText(Pt(SpaceAfterMm)))
                .Append("; line-height:normal; page-break-inside:avoid; font-family:\"Times New Roman\", Times, serif; color:#000000;'>");
            html.Append("<table cellpadding='0' cellspacing='0' border='0'")
                .Append(" style='width:100%; border-collapse:collapse; margin:0; padding:0; mso-padding-alt:0pt 0pt 0pt 0pt;")
                .Append(" line-height:normal; page-break-inside:avoid;'><tr style='margin:0; padding:0; line-height:normal;'>");

            if (Logo.Present)
            {
                // width and height attributes in pixels at 96 per inch, and the same size in points: Word, the
                // browser and the print all draw the computed size
                int pxWidth = (int)Math.Round(Logo.WidthPt * 96f / 72f);
                int pxHeight = (int)Math.Round(Logo.HeightPt * 96f / 72f);
                float columnWidth = Logo.WidthPt + Pt(GapMm);

                // the picture's line keeps the normal height: Word cuts a picture on a line of exact height
                html.Append("<td style='width:").Append(PtText(columnWidth)).Append("; vertical-align:middle; text-align:left; ")
                    .Append(cellPad).Append(" line-height:normal; ").Append(rule).Append("' width='").Append((int)Math.Round(columnWidth * 96f / 72f)).Append("' valign='middle'>")
                    .Append("<img src='").Append(HttpUtility.HtmlAttributeEncode(LogoSrc)).Append("' alt='' width='").Append(pxWidth)
                    .Append("' height='").Append(pxHeight).Append("' style='display:block; width:").Append(PtText(Logo.WidthPt))
                    .Append("; height:").Append(PtText(Logo.HeightPt)).Append("; max-width:none; border:0; margin:0; padding:0; line-height:normal;' />")
                    .Append("</td>");
            }

            html.Append("<td style='vertical-align:middle; text-align:left; ").Append(cellPad).Append(" line-height:normal; ").Append(rule).Append("' valign='middle'>");
            if (name != string.Empty)
                html.Append("<div style='").Append(noSpace).Append(" font-size:").Append(PtText(NameSizePt)).Append("; font-weight:bold; line-height:")
                    .Append(PtText(NameSizePt * LineHeight)).Append("; mso-line-height-rule:exactly;'>")
                    .Append(HttpUtility.HtmlEncode(name)).Append("</div>");
            if (address != string.Empty)
                html.Append("<div style='").Append(noSpace).Append(" font-size:").Append(PtText(AddressSizePt)).Append("; font-weight:normal; line-height:")
                    .Append(PtText(AddressSizePt * LineHeight)).Append("; mso-line-height-rule:exactly;'>")
                    .Append(HttpUtility.HtmlEncode(address)).Append("</div>");
            html.Append("</td></tr></table></div>");
            html.Append(EndMarker);

            return html.ToString();
        }

        /// <summary>Each marked HTML header replaced by Replacement.</summary>
        public static string ReplaceMarked(string Html, string Replacement)
        {
            if (string.IsNullOrEmpty(Html))
                return Html == null ? string.Empty : Html;

            return Regex.Replace(Html, Regex.Escape(StartMarker) + ".*?" + Regex.Escape(EndMarker),
                                 delegate (Match m) { return Replacement; }, RegexOptions.Singleline);
        }
        #endregion

        #region PDF
        /// <summary>The header at the current place of the PDF; false (nothing added) when there is no logo, no name and no address.</summary>
        public static bool AddToPdf(Document Pdf_Document)
        {
            PdfPTable table = PdfTable(Pdf_Document);
            if (table == null)
                return false;   // nothing to show: no logo, no name, no address
            Pdf_Document.Add(table);
            return true;
        }

        /// <summary>The header as a table the width of the page's text, or null.</summary>
        public static PdfPTable PdfTable(Document Pdf_Document)
        {
            LogoInfo logo = Logo;
            string name = NameText;
            string address = AddressText;

            if (!logo.Present && name == string.Empty && address == string.Empty)
                return null;

            float textWidth = Pdf_Document.PageSize.Width - Pdf_Document.LeftMargin - Pdf_Document.RightMargin;

            iTextSharp.text.Image image = null;
            if (logo.Present)
            {
                try
                {
                    image = iTextSharp.text.Image.GetInstance(logo.FilePath);
                    image.ScaleAbsolute(logo.WidthPt, logo.HeightPt);
                }
                catch
                {
                    image = null;   // unreadable now: the header without the logo
                }
            }

            if (image == null && name == string.Empty && address == string.Empty)
                return null;

            PdfPTable table = new PdfPTable(image != null ? 2 : 1);
            table.TotalWidth = textWidth;
            table.LockedWidth = true;
            table.HorizontalAlignment = Element.ALIGN_LEFT;
            table.SpacingBefore = 0f;
            table.SpacingAfter = Pt(SpaceAfterMm);
            table.SplitLate = false;

            if (image != null)
            {
                float columnWidth = logo.WidthPt + Pt(GapMm);
                table.SetWidths(new float[] { columnWidth, textWidth - columnWidth });

                PdfPCell logoCell = new PdfPCell(image, false);
                RuleCell(logoCell);
                logoCell.HorizontalAlignment = Element.ALIGN_LEFT;
                table.AddCell(logoCell);
            }

            PdfPCell textCell = new PdfPCell();
            RuleCell(textCell);
            if (name != string.Empty)
            {
                Paragraph p = PdfFonts.Paragraph(name, PdfFonts.Get(NameSizePt, Font.BOLD));
                p.Leading = NameSizePt * LineHeight;
                textCell.AddElement(p);
            }
            if (address != string.Empty)
            {
                Paragraph p = PdfFonts.Paragraph(address, PdfFonts.Get(AddressSizePt, Font.NORMAL));
                p.Leading = AddressSizePt * LineHeight;
                textCell.AddElement(p);
            }
            textCell.UseAscender = true;
            textCell.UseDescender = true;
            table.AddCell(textCell);

            return table;
        }

        private static void RuleCell(PdfPCell Cell)
        {
            Cell.Border = Rectangle.BOTTOM_BORDER;
            Cell.BorderWidthBottom = RuleWidthPt;
            Cell.BorderColor = Color.BLACK;
            Cell.PaddingLeft = 0f;
            Cell.PaddingRight = 0f;
            Cell.PaddingTop = 0f;
            Cell.PaddingBottom = Pt(RuleGapMm);
            Cell.VerticalAlignment = Element.ALIGN_MIDDLE;
        }
        #endregion

        #region Word (single-file web page)
        /// <summary>
        /// A report HTML document as a single-file web page (MHTML) that Word opens: the HTML part, and the
        /// logo as a second part, so the logo shows on any computer and no server path is in the file.
        /// The marked headers are written again with the logo linked to that part.
        /// </summary>
        public static byte[] WordMhtml(string HtmlDocument)
        {
            const string boundary = "----=_NextPart_BMMS_Report";
            const string htmlLocation = "file:///C:/BMMS-Report/Report.htm";
            const string logoName = "Report_files/logo.png";
            const string logoLocation = "file:///C:/BMMS-Report/" + logoName;

            LogoInfo logo = Logo;
            byte[] logoBytes = null;
            if (logo.Present)
            {
                try
                {
                    logoBytes = File.ReadAllBytes(logo.FilePath);
                }
                catch (IOException)
                {
                    logoBytes = null;
                }
                catch (UnauthorizedAccessException)
                {
                    logoBytes = null;
                }
            }

            LogoInfo usedLogo = logoBytes != null ? logo : new LogoInfo();
            string html = ReplaceMarked(HtmlDocument, Html(usedLogo, logoName));

            StringBuilder mime = new StringBuilder();
            mime.Append("MIME-Version: 1.0\r\n");
            mime.Append("Content-Type: multipart/related; boundary=\"").Append(boundary).Append("\"; type=\"text/html\"\r\n\r\n");
            mime.Append("This is a multi-part message in MIME format.\r\n\r\n");

            mime.Append("--").Append(boundary).Append("\r\n");
            mime.Append("Content-Type: text/html; charset=\"utf-8\"\r\n");
            mime.Append("Content-Transfer-Encoding: quoted-printable\r\n");
            mime.Append("Content-Location: ").Append(htmlLocation).Append("\r\n\r\n");
            mime.Append(QuotedPrintable(Encoding.UTF8.GetBytes(html))).Append("\r\n\r\n");

            if (logoBytes != null)
            {
                mime.Append("--").Append(boundary).Append("\r\n");
                mime.Append("Content-Type: image/png\r\n");
                mime.Append("Content-Transfer-Encoding: base64\r\n");
                mime.Append("Content-Location: ").Append(logoLocation).Append("\r\n\r\n");
                mime.Append(Convert.ToBase64String(logoBytes, Base64FormattingOptions.InsertLineBreaks)).Append("\r\n\r\n");
            }

            mime.Append("--").Append(boundary).Append("--\r\n");

            return Encoding.ASCII.GetBytes(mime.ToString());
        }

        // RFC 2045 quoted-printable: lines of at most 76 characters (soft break "="), "=" and every byte
        // outside printable ASCII as =XX; line breaks of the text become CRLF.
        private static string QuotedPrintable(byte[] Data)
        {
            StringBuilder sb = new StringBuilder(Data.Length + Data.Length / 4);
            int lineLength = 0;

            for (int i = 0; i < Data.Length; i++)
            {
                byte b = Data[i];

                if (b == (byte)'\r' && i + 1 < Data.Length && Data[i + 1] == (byte)'\n')
                    continue;   // the \n that follows writes the line break
                if (b == (byte)'\n')
                {
                    sb.Append("\r\n");
                    lineLength = 0;
                    continue;
                }

                string piece;
                bool lineEndFollows = i + 1 >= Data.Length || Data[i + 1] == (byte)'\n' || Data[i + 1] == (byte)'\r';
                if ((b >= 33 && b <= 126 && b != (byte)'=') || ((b == (byte)' ' || b == (byte)'\t') && !lineEndFollows))
                    piece = ((char)b).ToString();
                else
                    piece = "=" + b.ToString("X2", CultureInfo.InvariantCulture);

                if (lineLength + piece.Length > 75)
                {
                    sb.Append("=\r\n");
                    lineLength = 0;
                }
                sb.Append(piece);
                lineLength += piece.Length;
            }

            return sb.ToString();
        }
        #endregion
    }
}
