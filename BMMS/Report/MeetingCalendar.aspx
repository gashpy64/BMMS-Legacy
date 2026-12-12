<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="MeetingCalendar.aspx.cs" Inherits="BMMS.Report.MeetingCalendar" Title="Meeting Calendar" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>
            <asp:Panel ID="pnlCommitteeMaster" runat="server">
                <%-- Step UI2b: the Masters' form look (Committee Master): breadcrumb and title as in the menu, a card with
                     label and field rows, Submit as the primary button. Step UI3d: the date boxes take the focus and stay
                     closed to typing (the HTML attribute readonly, set in Page_Load; wb-date-picker) with the hint under
                     them, as Minutes > Followup (UI3a); the Sort Option radio list is named by its label (a plain HTML
                     id). Control IDs, events and the handlers are unchanged. --%>
                <div class="wb-page">
                    <div class="wb-breadcrumb">
                        Reports<span class="wb-breadcrumb-sep">/</span>Meeting Calendar</div>
                    <h1 class="wb-h1">
                        Meeting Calendar</h1>
                    <%-- Step SX4 (R17): the standard message block, for a date box that holds no valid date --%>
                    <div aria-live="polite">
                        <div id="divErrLogin" runat="server" class="divErrorHide">
                            <span id="spanErrLogin" runat="server" class="lblError"></span>
                        </div>
                    </div>
                    <div class="wb-card">
                        <div class="wb-card-header">
                            Filter</div>
                        <div class="wb-card-body">
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtFromDate">
                                    From Date <span class="wb-req">*</span></label>
                                <div class="wb-field">
                                    <asp:TextBox ID="txtFromDate" runat="server" CssClass="wb-date-picker" aria-describedby="hintMeetingCalendarDates"></asp:TextBox>
                                    <asp:ImageButton runat="Server" ID="imgFromDate" Width="18px" ImageUrl="~/Images/Common/calendar.png" AlternateText="Open the calendar for From Date" ToolTip="Open the calendar" />
                                    <cc1:CalendarExtender CssClass="cal_Theme1" ID="CalendarExtender2" runat="server" TargetControlID="txtFromDate"
                                        Animated="true" Format="dd-MMM-yyyy" PopupPosition="Right" PopupButtonID="imgFromDate">
                                    </cc1:CalendarExtender>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtToDate">
                                    To Date</label>
                                <div class="wb-field">
                                    <asp:TextBox ID="txtToDate" runat="server" CssClass="wb-date-picker" aria-describedby="hintMeetingCalendarDates"></asp:TextBox>
                                    <asp:ImageButton runat="Server" ID="imgToDate" Width="18px" ImageUrl="~/Images/Common/calendar.png" AlternateText="Open the calendar for To Date" ToolTip="Open the calendar" />
                                    <cc1:CalendarExtender CssClass="cal_Theme1" ID="CalendarExtender1" runat="server" TargetControlID="txtToDate"
                                        Animated="true" Format="dd-MMM-yyyy" PopupPosition="Right" PopupButtonID="imgToDate">
                                    </cc1:CalendarExtender>
                                    <span class="wb-hint" id="hintMeetingCalendarDates">Pick the dates with the calendar buttons.</span>
                                </div>
                            </div>
                            <div class="wb-row">
                                <div class="wb-label" id="lblSortOptionGroup">
                                    Sort Option</div>
                                <div class="wb-field">
                                    <asp:RadioButtonList ID="rdoSortOption" runat="server" AutoPostBack="True"
                                        RepeatDirection="Horizontal" CssClass="wb-radio-list" role="radiogroup" aria-labelledby="lblSortOptionGroup">
                                        <asp:ListItem Text="Committee" Value="Committee" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Meeting Date" Value="MeetingDate"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                            <div class="wb-actions">
                                <asp:Button ID="btnSubmit" runat="server" CssClass="wb-btn" Text="Submit" OnClick="btnSubmit_Click" />
                            </div>
                        </div>
                    </div>
                    <%-- Step UI3d: the list is a second card inside .wb-page (the Masters' list card, as Followup in UI3a; was
                         the old frame outside .wb-page, UI2b R12). The card takes no room while the grid is hidden
                         or not yet bound (wb-card-list, bmms-workbench.css). Control IDs and events are unchanged. --%>
                    <div class="wb-card wb-card-list">
                        <div class="wb-card-header">
                            Meetings</div>
                        <div class="wb-table-scroll">
                        <asp:GridView ID="grvMeetingCalendar" runat="server" AutoGenerateColumns="false" CssClass="wb-table wb-table-wrap-head" AllowSorting="true" DataKeyNames="MeetingId" GridLines="None" OnSorting="grvRecord_Sorting">
                            <Columns>
                                <asp:TemplateField>
                                    <%-- Step SX4 (R9): the heading centred over its centred cells (wb-th-center) --%>
                                    <HeaderTemplate><span class="wb-th-center">S.No.</span></HeaderTemplate>
                                    <ItemTemplate>
                                        <%# Container.DataItemIndex+1 + "."%>
                                    </ItemTemplate>
                                    <ItemStyle CssClass="wb-col-action wb-col-center" />
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="CommitteeName">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Committee Name" CommandName="Sort"
                                            CommandArgument="CommitteeName"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCommitteeName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("CommitteeName")) %>'></asp:Label>
                                        (<asp:Label ID="lblCommitteeCode" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("CommitteeCode")) %>'></asp:Label>)
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="MeetingNo">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Meeting No" CommandName="Sort"
                                            CommandArgument="MeetingNo"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMeetingNoe" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingNo")) %>' runat="server" />
                                        <asp:HiddenField ID="hdnMeetingNo" runat="server" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="MeetingDate">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Meeting Date" CommandName="Sort"
                                            CommandArgument="MeetingDate"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMeetingDate" runat="server" SkinID="lblskingen" Text='<%#Eval("MeetingDate", "{0:dd-MMM-yyyy}")%>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="MeetingTime">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Meeting Time" CommandName="Sort"
                                            CommandArgument="MeetingTime"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMeetingTime" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingTime")) %>'></asp:Label> Hrs.
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Venue">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Venue" CommandName="Sort"
                                            CommandArgument="Venue"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblVenue" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("Venue")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                            <EmptyDataTemplate>
                                <div class="divNoRecord">
                                    <%#Session["NoRecord"].ToString()%>
                                </div>
                            </EmptyDataTemplate>
                        </asp:GridView>
                        </div>
                    </div>
                </div>
            </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>
</asp:Content>
