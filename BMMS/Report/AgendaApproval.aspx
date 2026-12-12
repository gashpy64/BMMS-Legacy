<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="AgendaApproval.aspx.cs" Inherits="BMMS.Report.AgendaApproval" Title="Agenda Approval" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>
            <asp:Panel ID="pnlMeetingMaster" runat="server">
                <%-- Step UI2b: the Masters' form look (Committee Master): breadcrumb and title as in the menu, a Filter card and,
                     with Print, a Print details card with Create PDF as the primary button. Step UI3d: the list is a third card
                     inside .wb-page (was the old frame outside it, UI2b R12). Control IDs, panels, events and the handlers
                     are unchanged. --%>
                <div class="wb-page">
                    <div class="wb-breadcrumb">
                        Reports<span class="wb-breadcrumb-sep">/</span>Agenda Approval</div>
                    <h1 class="wb-h1">
                        Agenda Approval</h1>
                    <div class="wb-card">
                        <div class="wb-card-header">
                            Filter</div>
                        <div class="wb-card-body">
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlCommittee">
                                    Committee</label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlCommittee" runat="server" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlCommittee_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlMeeting">
                                    Meeting No</label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlMeeting" runat="server" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlMeeting_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <%-- Step UI3d: the radio list is named by its label (role and aria-labelledby; a plain HTML id) --%>
                            <div class="wb-row">
                                <div class="wb-label" id="lblViewFormatGroup">
                                    View Format</div>
                                <div class="wb-field">
                                    <asp:RadioButtonList ID="rdoViewFormat" runat="server" AutoPostBack="True" OnSelectedIndexChanged="rdoViewFormat_SelectedIndexChanged"
                                        RepeatDirection="Horizontal" CssClass="wb-radio-list" role="radiogroup" aria-labelledby="lblViewFormatGroup">
                                        <asp:ListItem Text="View" Value="View" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Print" Value="Print"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                        </div>
                    </div>
                    <asp:Panel ID="pnlPrintReport" runat="server" Visible="false">
                        <div class="wb-card">
                            <div class="wb-card-header">
                                Print details</div>
                            <div class="wb-card-body">
                                <%-- Step SX4 (R4, owner decision; reverses AP2's editable boxes): Meeting Venue, Date and Time
                                     are shown for information only, greyed and read-only, filled from Meeting Master; the PDF
                                     uses the meeting as saved, read again at Create PDF, never a posted box value. --%>
                                <div class="wb-row">
                                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtMeetingVenue">
                                        Meeting Venue</label>
                                    <div class="wb-field">
                                        <asp:TextBox ID="txtMeetingVenue" runat="server" TextMode="MultiLine" ReadOnly="true" CssClass="wb-locked"
                                            ToolTip="Change the date, time or venue in Meeting Master." aria-describedby="hintAgendaApprovalMeeting"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="wb-row">
                                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtMeetingDate">
                                        Meeting Date</label>
                                    <div class="wb-field">
                                        <asp:TextBox ID="txtMeetingDate" runat="server" ReadOnly="true"
                                            ToolTip="Change the date, time or venue in Meeting Master." aria-describedby="hintAgendaApprovalMeeting"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="wb-row">
                                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtMeetingTime">
                                        Meeting Time</label>
                                    <div class="wb-field">
                                        <asp:TextBox ID="txtMeetingTime" CssClass="txtTimeFormat" runat="server" ReadOnly="true"
                                            ToolTip="Change the date, time or venue in Meeting Master." aria-describedby="hintAgendaApprovalMeeting"></asp:TextBox>
                                        <span class="wb-unit">Hrs.</span>
                                        <span class="wb-hint" id="hintAgendaApprovalMeeting">As saved in Meeting Master. Change the date, time or venue in Meeting Master.</span>
                                    </div>
                                </div>
                                <div class="wb-actions">
                                    <asp:Button ID="btnCreatePDF" runat="server" Text="Create PDF" OnClick="btnCreatePDF_Click"
                                        CssClass="wb-btn" />
                                </div>
                                <%-- Step UI3d: the note in the shared hint style (wb-hint), under Create PDF --%>
                                <asp:Panel ID="pnlAgendaDetailsDownload" runat="server" Visible="false" CssClass="wb-hint">
                                    The agenda details opened in a new window; allow pop-ups if it did not.
                                </asp:Panel>
                            </div>
                        </div>
                    </asp:Panel>
                <asp:Panel ID="pnlViewReport" runat="server">
                    <%-- Step UI3d: the list card (wb-card-list takes no room while the grid is not rendered) --%>
                    <div class="wb-card wb-card-list">
                        <div class="wb-card-header">
                            Agenda items</div>
                        <div class="wb-table-scroll">
                            <asp:GridView ID="grvAgendaDetails" runat="server" AutoGenerateColumns="false" CssClass="wb-table wb-table-wrap-head" AllowSorting="true" DataKeyNames="MeetingId" GridLines="None" OnSorting="grvRecord_Sorting">
                                <Columns>
                                    <asp:TemplateField>
                                        <%-- Step SX4 (R9): the heading centred over its centred cells (wb-th-center) --%>
                                        <HeaderTemplate><span class="wb-th-center">S.No.</span></HeaderTemplate>
                                        <ItemTemplate>
                                            <%# Container.DataItemIndex+1 + "."%>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-action wb-col-center" />
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="MeetingNo">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" Text="Meeting No" CommandName="Sort" CommandArgument="MeetingNo"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMeetingNoe" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingNo")) %>' runat="server" />
                                            <asp:HiddenField ID="hdnMeetingNo" runat="server" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="MeetingDate">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" Text="Meeting Date / Time" CommandName="Sort" CommandArgument="MeetingDate"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMeetingDate" runat="server" SkinID="lblskingen" Text='<%#Eval("MeetingDate", "{0:dd-MMM-yyyy}")%>'></asp:Label>
                                            &nbsp; / &nbsp; 
                                            <asp:Label ID="lblMeetingTime" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingTime")) %>'></asp:Label> Hrs.
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="AgendaNo">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" Text="Agenda No" CommandName="Sort" CommandArgument="AgendaNo"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAgendaNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("AgendaNo")) %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="SubjectNo">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" Text="Subject No" CommandName="Sort"
                                                CommandArgument="SubjectNo"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <%-- Step SX4 (S0): an old 0 shows blank (AgendaMgr.SubjectNoText), encoded --%>
                                            <asp:Label ID="lblSubjectNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(BMMSBAL.AgendaMgr.SubjectNoText(Eval("SubjectNo"))) %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="DepartmentName">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandArgument="DepartmentName" CommandName="Sort" Text="Department"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDepartmentName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("DepartmentName")) %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="AgendaStatusName">
                                        <HeaderTemplate>
                                            <asp:LinkButton ID="lnkAgendaStatusName" runat="server" CommandArgument="AgendaStatusName"
                                                CommandName="Sort" Text="Agenda Status"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAgendaStatusName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("AgendaStatusName")) %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField SortExpression="ShortText">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandArgument="ShortText" CommandName="Sort" Text="Agenda Short Text"></asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblShortText" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("ShortText")) %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle CssClass="wb-col-text" />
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
                </asp:Panel>
                </div>
            </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>
</asp:Content>
