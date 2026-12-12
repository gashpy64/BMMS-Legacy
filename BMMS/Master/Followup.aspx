<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="Followup.aspx.cs" Inherits="BMMS.Master.Followup" Title="Followup"
    MaintainScrollPositionOnPostback="true" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>
            <%-- Step UI2a: the title, the message box and the filter in the Masters' form look (Committee Master): one
                 column of label and field rows, View as the primary button and Cancel as the secondary one.
                 Step UI3a: the list, Submit and the three panels in the Masters' look too: the list is a second card
                 inside .wb-page (as the Masters' list card: wb-table in wb-table-scroll, the buttons in a wb-toolbar),
                 and each panel is a card (wb-dialog). Control IDs, events and the code-behind's rules are unchanged. --%>
            <div class="wb-page">
                <div class="wb-breadcrumb">
                    Minutes<span class="wb-breadcrumb-sep">/</span>Followup</div>
                <h1 class="wb-h1">
                    Followup</h1>
                <%-- Step UI3a (D5): tabindex -1, so the page can move the focus here after Submit and Reopen
                     (FollowupFocusMessage below) and the message is in view, not only above a long list --%>
                <div aria-live="polite">
                    <div id="divErrLogin" runat="server" class="divErrorHide" tabindex="-1">
                        <span id="spanErrLogin" runat="server" class="lblError"></span>
                    </div>
                </div>
                <asp:Panel ID="pnlFollowupFilter" runat="server">
                    <div class="wb-card">
                        <div class="wb-card-header">
                            Find followups</div>
                        <div class="wb-card-body">
                            <%-- Step UI3a (D3): one * for the pair. (D4): the date boxes take the focus and are read
                                 only (the HTML attribute, set in the code-behind), so the calendar fills them --%>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtFromDate">
                                    Meeting Date From / To <span class="wb-req">*</span></label>
                                <div class="wb-field">
                                    <asp:TextBox ID="txtFromDate" runat="server" CssClass="wb-date-picker" aria-describedby="hintFollowupDates"></asp:TextBox>
                                    <asp:ImageButton runat="Server" ID="imgFromDate" Width="18px" ImageUrl="~/Images/Common/calendar.png" AlternateText="Open the calendar for Meeting Date From" ToolTip="Open the calendar" />
                                    <cc1:CalendarExtender CssClass="cal_Theme1" ID="CalendarExtender1" runat="server"
                                        TargetControlID="txtFromDate" Animated="true" Format="dd-MMM-yyyy" PopupPosition="Right"
                                        PopupButtonID="imgFromDate">
                                    </cc1:CalendarExtender>
                                    <span class="wb-unit">to</span>
                                    <asp:TextBox ID="txtToDate" runat="server" CssClass="wb-date-picker" aria-label="Meeting Date To" aria-describedby="hintFollowupDates"></asp:TextBox>
                                    <asp:ImageButton runat="Server" ID="imgToDate" Width="18px" ImageUrl="~/Images/Common/calendar.png" AlternateText="Open the calendar for Meeting Date To" ToolTip="Open the calendar" />
                                    <cc1:CalendarExtender CssClass="cal_Theme1" ID="CalendarExtender2" runat="server"
                                        TargetControlID="txtToDate" Animated="true" Format="dd-MMM-yyyy" PopupPosition="Right"
                                        PopupButtonID="imgToDate">
                                    </cc1:CalendarExtender>
                                    <span class="wb-hint" id="hintFollowupDates">Pick the dates with the calendar buttons.</span>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlCommittee">
                                    Committee Name</label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlCommittee" runat="server" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlCommittee_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlDepartment">
                                    Department</label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlDepartment" runat="server">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <%-- Step UI3a: each radio list and the meeting number pickers are named by their label
                                 (role and aria-labelledby; the ids below are plain HTML ids) --%>
                            <div class="wb-row">
                                <div class="wb-label" id="lblMeetingNoSearchGroup">
                                    Meeting No. Search</div>
                                <div class="wb-field">
                                    <asp:RadioButtonList ID="rdoMeatingNoSearch" runat="server" RepeatDirection="Horizontal"
                                        CssClass="wb-radio-list" AutoPostBack="true" OnSelectedIndexChanged="rdoMeatingNoSearch_SelectedIndexChanged"
                                        role="radiogroup" aria-labelledby="lblMeetingNoSearchGroup">
                                        <asp:ListItem Text="Particular" Value="0" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Between" Value="1"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <div class="wb-label" id="lblMeetingNoGroup">
                                    Meeting No.</div>
                                <div class="wb-field" role="group" aria-labelledby="lblMeetingNoGroup">
                                    <asp:Panel ID="pnlMeetingNoParticular" runat="server">
                                        <asp:DropDownList ID="ddlMeetingNo" runat="server" CssClass="wb-filter-select wb-filter-meetno">
                                        </asp:DropDownList>
                                    </asp:Panel>
                                    <asp:Panel ID="pnlMeetingNoBetween" runat="server">
                                        <asp:DropDownList ID="ddlMeetingNoFrom" runat="server" CssClass="wb-filter-select wb-filter-meetno">
                                        </asp:DropDownList>
                                        <asp:Label ID="lblMeetingNo" runat="server" CssClass="wb-unit" Text=" to "></asp:Label>
                                        <asp:DropDownList ID="ddlMeetingNoTo" runat="server" CssClass="wb-filter-select wb-filter-meetno">
                                        </asp:DropDownList>
                                    </asp:Panel>
                                </div>
                            </div>
                            <div class="wb-row">
                                <div class="wb-label" id="lblConfirmStatusGroup">
                                    Confirmed Status</div>
                                <div class="wb-field">
                                    <asp:RadioButtonList ID="rdoConfirmStatus" runat="server" RepeatDirection="Horizontal" CssClass="wb-radio-list"
                                        role="radiogroup" aria-labelledby="lblConfirmStatusGroup">
                                        <asp:ListItem Text="Both" Value="-1" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Confirmed" Value="1"></asp:ListItem>
                                        <asp:ListItem Text="Pending" Value="0"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                            <div class="wb-actions">
                                <asp:Button ID="btnViewFollowup" runat="server" CssClass="wb-btn" Text="View" OnClick="btnViewFollowup_Click" />
                                <asp:Button ID="btnCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel" OnClick="btnCancel_Click" />
                            </div>
                        </div>
                    </div>
                </asp:Panel>
                <%-- Step UI3a (D1): the list card, as the Masters' list card. The read-only line (step UN6d, Executive)
                     and Submit each sit in a wb-toolbar, which takes no room while it holds nothing (bmms-workbench.css) --%>
                <asp:Panel ID="pnlViewFollowup" runat="server">
                    <div class="wb-card">
                        <div class="wb-card-header">
                            Followups</div>
                        <div class="wb-toolbar">
                            <p id="pFollowupReadOnly" runat="server" class="wb-dash-message" visible="false"></p>
                        </div>
                        <div class="wb-table-scroll">
                            <asp:GridView ID="grvFollowup" runat="server" SkinID="grvSkinNoPaging" AutoGenerateColumns="false"
                                CssClass="wb-table wb-table-wrap-head" AllowSorting="true" DataKeyNames="MinutesId" GridLines="None"
                                OnRowDataBound="grvFollowup_RowDataBound" OnSorting="grvRecord_Sorting" OnRowCommand="grvFollowup_RowCommand">
                                <Columns>
                                    <asp:TemplateField HeaderText="S.No.">
                                        <ItemTemplate>
                                            <%# Container.DataItemIndex+1 + "."%>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Committee Name">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCommitteeName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("CommitteeName")) %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-text" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Meeting No">
                                        <ItemTemplate>
                                            <asp:Label ID="lblMeetingNo" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingNo")) %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Meeting Date">
                                        <ItemTemplate>
                                            <asp:Label ID="lblMeetingDate" runat="server" Text='<%#Eval("MeetingDate","{0:dd/MM/yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Agenda No.">
                                        <ItemTemplate>
                                            <asp:Label ID="lblAgendaNo" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("AgendaNo")) %>'></asp:Label>
                                            <asp:Label ID="lblMinutesId" runat="server" Text='<%#Eval("MinutesId") %>' Visible="false"></asp:Label>
                                            <asp:Label ID="lblAgendaId" runat="server" Text='<%#Eval("AgendaId") %>' Visible="false"></asp:Label>
                                            <asp:Label ID="lblActionItemId" runat="server" Text='<%#Eval("ActionItemId") %>'
                                                Visible="false"></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Subject No.">
                                        <ItemTemplate>
                                            <asp:Label ID="lblSubjectNo" runat="server" Text='<%# HttpUtility.HtmlEncode(BMMSBAL.AgendaMgr.SubjectNoText(Eval("SubjectNo"))) %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Decision">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDecisionType" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("DecisionTypeName")) %>'
                                                Visible="true"></asp:Label>
                                            <asp:Label ID="lblDecisionTypeId" runat="server" Text='<%#Eval("DecisionTypeId") %>'
                                                Visible="false"></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <%--<asp:TemplateField HeaderText="Due Date">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDueDate" runat="server" Text='<%#Eval("DueDate", "{0:dd-MM-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="contentTabletd" VerticalAlign="Middle" HorizontalAlign="Center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Directions" Visible="false">
                                        <ItemTemplate>
                                            <asp:Button ID="btnDirections" CssClass="button" Text="View" CommandArgument='<%#Eval("ActionItemId")%>'
                                                runat="server" CommandName="ViewDirections" />
                                        </ItemTemplate>
                                        <ItemStyle CssClass="contentTabletd" VerticalAlign="Middle" HorizontalAlign="Center"
                                            Width="100px" />
                                    </asp:TemplateField>--%>
                                    <asp:TemplateField HeaderText="Actual Resolution">
                                        <ItemTemplate>
                                            <asp:Button ID="btnActualResolution" CssClass="wb-link-btn wb-link-edit" Text="View" CommandArgument='<%#Eval("ActionItemId")%>'
                                                runat="server" CommandName="ViewActualResolution" />
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Action Text">
                                        <ItemTemplate>
                                            <asp:Button ID="btnActionText" CssClass="wb-link-btn wb-link-edit" Text="Edit" CommandArgument='<%#Eval("ActionItemId")%>'
                                                runat="server" CommandName="ViewActionText" />
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action" />
                                    </asp:TemplateField>
                                    <%-- Step FU1: Status replaces the Is Confirmed tick. A Pending row of the Controller has the
                                         drop-down (Pending / Confirmed; Submit saves the rows changed to Confirmed); a Confirmed row
                                         is final: who and when, and for the Controller the Reopen button. The text is built and
                                         encoded in grvFollowup_RowDataBound. Step UI3a: the column width is wb-col-status
                                         (bmms-workbench.css, measured with the longest lines) --%>
                                    <asp:TemplateField HeaderText="Status">
                                        <ItemTemplate>
                                            <asp:Label ID="lblIsConfirmed" runat="server" Text='<%#Eval("IsConfirmed") %>' Visible="false"></asp:Label>
                                            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="wb-followup-status-ddl" ToolTip="Status of this followup">
                                                <asp:ListItem Text="Pending" Value="0" Selected="True"></asp:ListItem>
                                                <asp:ListItem Text="Confirmed" Value="1"></asp:ListItem>
                                            </asp:DropDownList>
                                            <asp:Literal ID="litStatus" runat="server" Mode="PassThrough"></asp:Literal>
                                            <asp:Button ID="btnReopen" CssClass="wb-link-btn wb-link-edit" Text="Reopen" CommandArgument='<%#Eval("ActionItemId")%>'
                                                runat="server" CommandName="Reopen" ToolTip="Reopen this followup (a reason is asked)" />
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-status" />
                                    </asp:TemplateField>
                                </Columns>
                                <EmptyDataTemplate>
                                    <div class="divNoRecord">
                                        <%#Session["NoRecord"].ToString()%>
                                    </div>
                                </EmptyDataTemplate>
                            </asp:GridView>
                        </div>
                        <div class="wb-toolbar">
                            <asp:Button ID="btnSubmit" runat="server" CssClass="wb-btn" Text="Submit" OnClick="btnSubmit_Click" />
                        </div>
                    </div>
                </asp:Panel>
            </div>
            <%-- Step UI3a: the three panels keep the shared popup frame (MyPopupOuter / MyPopupContent /
                 MyPopupContentInner, CommonHTML.css, also used by the Dashboard); inside, each is a card in .wb-page
                 (wb-dialog, bmms-workbench.css): the title in the card header, Save as the primary button and
                 Cancel / Close as the secondary one --%>
            <asp:Panel ID="pnlActualResolution" runat="server">
                <div class="MyPopupOuter">
                    <div class="MyPopupContent">
                        <div class="MyPopupContentInner wb-dialog">
                            <div class="wb-page wb-page-fit">
                                <div class="wb-card">
                                    <div class="wb-card-header">
                                        View Minute Actual Resolution</div>
                                    <div class="wb-card-body">
                                        <bmms:RichTextEditor ID="ftxtActualResolution" runat="server" Width="600px" Height="200px" ReadOnly="true" Label="Actual Resolution" />
                                        <div class="wb-actions wb-actions-flush">
                                            <asp:Button ID="btnActualResolutionCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel"
                                                OnClick="btnActualResolutionCancel_Click" />
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>
            <asp:Panel ID="pnlActionText" runat="server">
                <div class="MyPopupOuter">
                    <div class="MyPopupContent">
                        <div class="MyPopupContentInner wb-dialog">
                            <div class="wb-page wb-page-fit">
                                <div class="wb-card">
                                    <div class="wb-card-header">
                                        <asp:Literal ID="litActionTextTitle" runat="server" Text="Edit Action Text"></asp:Literal></div>
                                    <div class="wb-card-body">
                                        <%-- Width 600px: the same width is in ".wb-dialog .wb-dash-message" (CSS/bmms-workbench.css); change both together --%>
                                        <bmms:RichTextEditor ID="ftxtActionText" runat="server" Width="600px" Height="200px" Label="Action Text" />
                                        <%-- Step UN6d: the read-only line, or a save that failed, a busy server or a text that is too
                                             long (the page's message box lies under this panel), under the editor, as wide as it --%>
                                        <div aria-live="polite">
                                            <p id="pActionTextPanelMessage" runat="server" class="wb-dash-message" visible="false"></p>
                                        </div>
                                        <div class="wb-actions wb-actions-flush">
                                            <asp:Button ID="btnActionTextSave" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnActionTextSave_Click" />
                                            <asp:Button ID="btnActionTextCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel"
                                                OnClick="btnActionTextCancel_Click" />
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>
            <%-- Step FU1: the Reopen panel, Controller only, one confirmed followup at once (never part of Submit).
                 Step UI3a: the reason in a label and field row of the Masters' form --%>
            <asp:Panel ID="pnlReopen" runat="server">
                <div class="MyPopupOuter">
                    <div class="MyPopupContent">
                        <div class="MyPopupContentInner wb-dialog">
                            <div class="wb-page wb-page-fit">
                                <div class="wb-card">
                                    <div class="wb-card-header">
                                        Reopen Followup</div>
                                    <div class="wb-card-body">
                                        <p id="pReopenItem" runat="server" class="wb-dialog-text"></p>
                                        <div class="wb-row">
                                            <asp:Label ID="lblReopenReason" runat="server" AssociatedControlID="txtReopenReason" CssClass="wb-label">Reason for reopening <span class="wb-req">*</span></asp:Label>
                                            <div class="wb-field">
                                                <asp:TextBox ID="txtReopenReason" runat="server" TextMode="MultiLine" Rows="5"></asp:TextBox>
                                                <span class="wb-hint">At most 500 characters.</span>
                                                <%-- The check in the browser (a "<" that the server would refuse) and the server's
                                                     messages: blank, too long, refused, failed --%>
                                                <div class="wb-field-full" aria-live="polite">
                                                    <p id="pReopenCheck" class="wb-dash-message" role="alert" hidden="hidden"></p>
                                                    <p id="pReopenPanelMessage" runat="server" class="wb-dash-message" visible="false"></p>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="wb-actions">
                                            <asp:Button ID="btnReopenSave" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnReopenSave_Click" />
                                            <asp:Button ID="btnReopenCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel" OnClick="btnReopenCancel_Click" />
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>
            <asp:HiddenField ID="hdnMinutesId" runat="server" />
            <asp:HiddenField ID="hdnAgendaId" runat="server" />
        </ContentTemplate>
    </asp:UpdatePanel>

    <script type="text/javascript">
        // Step FU1 (decision D5): the server refuses a post with "<" followed by a letter, "!", "/" or "?", or with "&#"
        // (request validation), and the page would go to the error page. Checked here before the post; nothing is sent.
        function FollowupReopenCheck() {
            var box = document.getElementById("<%= txtReopenReason.ClientID %>");
            var line = document.getElementById("pReopenCheck");
            if (!box || !line) return true;
            if (/<[a-zA-Z!\/?]/.test(box.value) || /&#/.test(box.value)) {
                // Step FU2b (RA-2): one message only: the server's line of an earlier Save ("Enter the reason for
                // reopening.") is cleared
                var server = document.getElementById("<%= pReopenPanelMessage.ClientID %>");
                if (server) {
                    server.textContent = "";
                    server.style.display = "none";
                }
                line.textContent = "Remove the \"<\" or \"&#\" from the reason, then save again.";
                line.hidden = false;
                box.focus();
                return false;
            }
            line.textContent = "";
            line.hidden = true;
            return true;
        }

        // Step UI3a (D5): after Submit and Reopen the message box takes the focus, so it is in view after a long list
        // (registered by the code-behind, FocusMessage). After the page's own scroll restore of the partial postback
        // (MaintainScrollPositionOnPostback), which would scroll the message out of view again
        function FollowupFocusMessage() {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            var focusOnce = function () {
                prm.remove_endRequest(focusOnce);
                window.setTimeout(function () {
                    var box = document.getElementById("<%= divErrLogin.ClientID %>");
                    if (box) box.focus();
                }, 0);
            };
            prm.add_endRequest(focusOnce);
        }
    </script>
</asp:Content>
