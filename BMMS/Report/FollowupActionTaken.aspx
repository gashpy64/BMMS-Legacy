<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="FollowupActionTaken.aspx.cs" Inherits="BMMS.Report.FollowupActionTaken" Title="Followup by Department" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>
            <asp:UpdateProgress ID="UpdateProgress1" runat="server">
                <ProgressTemplate>
                    <div class="divProgress">
                        <div class="divProgressBackground">
                        </div>
                        <div class="divProgressImg">
                            Loading ...</div>
                    </div>
                </ProgressTemplate>
            </asp:UpdateProgress>
            <asp:Panel ID="pnlMeetingMaster" runat="server">
                <%-- Step UI2b: the Masters' form look (Committee Master): breadcrumb and title as in the menu, one column
                     of label and field rows, Submit as the primary button of the filter card and Generate Report as
                     the primary button of the print card (one primary per card, C9). Step UI3d: the list is a card inside
                     .wb-page (was the old frame outside it, UI2b R12) and the radio lists are named by their labels (role
                     and aria-labelledby; plain HTML ids). Control IDs, events and the handlers are unchanged. --%>
                <div class="wb-page">
                    <div class="wb-breadcrumb">
                        Reports<span class="wb-breadcrumb-sep">/</span>Followup by Department</div>
                    <h1 class="wb-h1">
                        Followup by Department</h1>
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
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlCommittee">
                                    Committee <span class="wb-req">*</span></label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlCommittee" runat="server" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlCommittee_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlDeparment">
                                    Department</label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlDeparment" runat="server" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlDeparment_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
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
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlMeetingNoFrom">
                                    Meeting No <span class="wb-req">*</span></label>
                                <div class="wb-field">
                                    <asp:DropDownList ID="ddlMeetingNoFrom" runat="server" CssClass="wb-filter-select wb-filter-meetno" AutoPostBack="true"
                                        DataTextField="SubjectNo" DataValueField="SubjectNo" OnSelectedIndexChanged="ddlMeetingNoFrom_SelectedIndexChanged">
                                    </asp:DropDownList>
                                    <asp:Label ID="lblMeetingNo" runat="server" CssClass="wb-unit" Text=" to "></asp:Label>
                                    <asp:DropDownList ID="ddlMeetingNoTo" runat="server" CssClass="wb-filter-select wb-filter-meetno" AutoPostBack="true"
                                        DataTextField="SubjectNo" DataValueField="SubjectNo" OnSelectedIndexChanged="ddlMeetingNoTo_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <div class="wb-label" id="lblSubjectNoSearchGroup">
                                    Subject No. Search</div>
                                <div class="wb-field">
                                    <asp:RadioButtonList ID="rdoSubjectNoSearch" runat="server" RepeatDirection="Horizontal"
                                        CssClass="wb-radio-list" AutoPostBack="true" OnSelectedIndexChanged="rdoSubjectNoSearch_SelectedIndexChanged"
                                        role="radiogroup" aria-labelledby="lblSubjectNoSearchGroup">
                                        <asp:ListItem Text="All" Value="0" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Between" Value="1"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlSubjectNoFrom">
                                    Subject No.</label>
                                <div class="wb-field">
                                    <%-- Step SX4 (A21): no AutoPostBack on the two Subject No lists (no handler; Generate checks
                                         the range) --%>
                                    <asp:DropDownList ID="ddlSubjectNoFrom" runat="server" CssClass="wb-filter-select wb-filter-short"
                                        DataTextField="SubjectNo" DataValueField="SubjectNo">
                                    </asp:DropDownList>
                                    <span class="wb-unit">To</span>
                                    <asp:DropDownList ID="ddlSubjectNoTo" runat="server" CssClass="wb-filter-select wb-filter-short"
                                        DataTextField="SubjectNo" DataValueField="SubjectNo">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="wb-row">
                                <div class="wb-label" id="lblViewFormatGroup">
                                    View Format</div>
                                <div class="wb-field">
                                    <asp:RadioButtonList ID="rdoViewFormat" runat="server" AutoPostBack="True" RepeatDirection="Horizontal"
                                        CssClass="wb-radio-list" role="radiogroup" aria-labelledby="lblViewFormatGroup">
                                        <asp:ListItem Text="View" Value="View" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Print" Value="Print"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                            <div class="wb-actions">
                                <asp:Button ID="btnSubmit" runat="server" Text="Submit" OnClick="btnSubmit_Click"
                                    CssClass="wb-btn" />
                            </div>
                        </div>
                    </div>
                    <asp:Panel ID="pnlPrintReport" runat="server" Visible="false">
                        <div class="wb-card">
                            <div class="wb-card-header">
                                Print details</div>
                            <div class="wb-card-body">
                                <div class="wb-actions">
                                    <asp:Button ID="btnCreatePDF" runat="server" Text="Generate Report" OnClick="btnCreatePDF_Click"
                                        CssClass="wb-btn" />
                                </div>
                            </div>
                        </div>
                    </asp:Panel>
                <asp:Panel ID="pnlViewReport" runat="server">
                    <%-- Step UI3d: the list card inside .wb-page (wb-card-list takes no room while the grid is not
                         rendered); the panel still hides it before Submit --%>
                    <div class="wb-card wb-card-list">
                        <div class="wb-card-header">
                            Followups</div>
                        <div class="wb-table-scroll">
                                    <asp:GridView ID="grvFollowup" runat="server" AutoGenerateColumns="false" CssClass="wb-table wb-table-wrap-head" AllowSorting="true" DataKeyNames="MeetingId" GridLines="None" OnSorting="grvRecord_Sorting">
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
                                                    <asp:LinkButton ID="LinkButton1" runat="server" Text="Meeting No" CommandName="Sort" CommandArgument="MeetingNo"></asp:LinkButton>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblMeetingNoe" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingNo")) %>' runat="server" />
                                                    <asp:HiddenField ID="hdnMeetingNo" runat="server" />
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField SortExpression="MeetingDate">
                                                <HeaderTemplate>
                                                    <asp:LinkButton ID="LinkButton2" runat="server" Text="Meeting Date / Time" CommandName="Sort" CommandArgument="MeetingDate"></asp:LinkButton>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblMeetingDate" runat="server" SkinID="lblskingen" Text='<%#Eval("MeetingDate", "{0:dd-MMM-yyyy}")%>'></asp:Label>
                                                    &nbsp; / &nbsp;
                                                    <asp:Label ID="lblMeetingTime" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingTime")) %>'></asp:Label>
                                                    Hrs.
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField SortExpression="AgendaNo">
                                                <HeaderTemplate>
                                                    <asp:LinkButton ID="LinkButton3" runat="server" Text="Agenda No" CommandName="Sort" CommandArgument="AgendaNo"></asp:LinkButton>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAgendaNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("AgendaNo")) %>'></asp:Label>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField SortExpression="SubjectNo">
                                                <HeaderTemplate>
                                                    <asp:LinkButton ID="LinkButton4" runat="server" Text="Subject No" CommandName="Sort" CommandArgument="SubjectNo"></asp:LinkButton>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblSubjectNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(BMMSBAL.AgendaMgr.SubjectNoText(Eval("SubjectNo"))) %>'></asp:Label>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField SortExpression="DepartmentName">
                                                <HeaderTemplate>
                                                    <asp:LinkButton ID="LinkButton5" runat="server" CommandArgument="DepartmentName"
                                                        CommandName="Sort" Text="Department Name"></asp:LinkButton>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDepartmentName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("DepartmentName")) %>'></asp:Label>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField SortExpression="ShortText">
                                                <HeaderTemplate>
                                                    <asp:LinkButton ID="LinkButton6" runat="server" CommandArgument="ShortText" CommandName="Sort" Text="Agenda Short Text"></asp:LinkButton>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblShortText" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("ShortText")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <ItemStyle CssClass="wb-col-text" />
                                            </asp:TemplateField>
                                            <%-- Step FU2b: the Followup status of the item, as the Followup page shows it: the word and the
                                                 line of who confirmed or reopened it. Headed "Followup status", as on the Followup report. Built and encoded in
                                                 StatusCellHtml --%>
                                            <asp:TemplateField HeaderText="Followup status">
                                                <ItemTemplate>
                                                    <asp:Literal ID="litStatus" runat="server" Mode="PassThrough" Text='<%# StatusCellHtml(Container.DataItem) %>'></asp:Literal>
                                                </ItemTemplate>
                                                <ItemStyle CssClass="wb-col-status wb-followup-status-cell" />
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
