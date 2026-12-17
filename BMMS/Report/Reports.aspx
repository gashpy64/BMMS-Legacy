<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="Reports.aspx.cs" Inherits="BMMS.Report.Reports" Title="Reports" %>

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
                <%-- Step UI2b: the Masters' form look (Committee Master): breadcrumb and title as in the menu (the text of
                     lblPageHeader, set from the query string in Page_Load), a card with label and field rows, View as the
                     primary button and Generate as the secondary one, in today's order (D8). Step UI3d: the grid is a
                     card inside .wb-page (was the old frame outside it, UI2b R12); each radio list and the pickers under
                     it are named by the radio row's label (role and aria-labelledby; plain HTML ids). Control IDs,
                     events and the handlers are unchanged. --%>
                <div class="wb-page">
                    <div class="wb-breadcrumb">
                        Reports<span class="wb-breadcrumb-sep">/</span><%: lblPageHeader.Text %></div>
                    <h1 class="wb-h1">
                        <asp:Label ID="lblPageHeader" runat="server" Text=""></asp:Label></h1>
                    <div aria-live="polite">
                        <div id="divErrLogin" runat="server" class="divErrorHide">
                            <span id="spanErrLogin" runat="server" class="lblError"></span>
                        </div>
                    </div>
                    <asp:Panel ID="pnlReportFilter" runat="server">
                        <div class="wb-card">
                            <div class="wb-card-header">
                                Filter</div>
                            <div class="wb-card-body">
                                <div class="wb-row">
                                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlCommittee">
                                        Committee Name <span class="wb-req">*</span></label>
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
                                        <asp:DropDownList ID="ddlDepartment" runat="server" AutoPostBack="true"
                                            OnSelectedIndexChanged="ddlDepartment_SelectedIndexChanged">
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div class="wb-row">
                                    <div class="wb-label" id="lblMeetingNoGroup">
                                        Meeting No.</div>
                                    <div class="wb-field">
                                        <asp:RadioButtonList ID="rdoMeatingNoSearch" runat="server" RepeatDirection="Horizontal"
                                            CssClass="wb-radio-list" AutoPostBack="true" OnSelectedIndexChanged="rdoMeatingNoSearch_SelectedIndexChanged"
                                            role="radiogroup" aria-labelledby="lblMeetingNoGroup">
                                            <asp:ListItem Text="Particular" Value="0" Selected="True"></asp:ListItem>
                                            <asp:ListItem Text="Between" Value="1"></asp:ListItem>
                                        </asp:RadioButtonList>
                                    </div>
                                </div>
                                <div class="wb-row">
                                    <div class="wb-label">
                                    </div>
                                    <div class="wb-field" role="group" aria-labelledby="lblMeetingNoGroup">
                                        <asp:Panel ID="pnlMeetingNoParticular" runat="server">
                                            <asp:DropDownList ID="ddlMeetingNo" runat="server" CssClass="wb-filter-select wb-filter-meetno" AutoPostBack="true"
                                                OnSelectedIndexChanged="ddlMeetingNo_SelectedIndexChanged">
                                            </asp:DropDownList>
                                        </asp:Panel>
                                        <asp:Panel ID="pnlMeetingNoBetween" runat="server">
                                            <asp:DropDownList ID="ddlMeetingNoFrom" runat="server" CssClass="wb-filter-select wb-filter-meetno">
                                            </asp:DropDownList>
                                            <asp:Label ID="Label1" runat="server" CssClass="wb-unit" Text=" to "></asp:Label>
                                            <asp:DropDownList ID="ddlMeetingNoTo" runat="server" CssClass="wb-filter-select wb-filter-meetno">
                                            </asp:DropDownList>
                                        </asp:Panel>
                                    </div>
                                </div>
                                <div class="wb-row">
                                    <div class="wb-label" id="lblSubjectNoGroup">
                                        Subject No.</div>
                                    <div class="wb-field">
                                        <asp:RadioButtonList ID="rdoSubjectNoSearch" runat="server" RepeatDirection="Horizontal"
                                            CssClass="wb-radio-list" AutoPostBack="true" OnSelectedIndexChanged="rdoSubjectNoSearch_SelectedIndexChanged"
                                            role="radiogroup" aria-labelledby="lblSubjectNoGroup">
                                            <asp:ListItem Text="All" Value="0" Selected="True"></asp:ListItem>
                                            <asp:ListItem Text="Between" Value="1"></asp:ListItem>
                                        </asp:RadioButtonList>
                                    </div>
                                </div>
                                <div class="wb-row">
                                    <div class="wb-label">
                                    </div>
                                    <div class="wb-field" role="group" aria-labelledby="lblSubjectNoGroup">
                                        <asp:DropDownList ID="ddlSubjectNoFrom" runat="server" CssClass="wb-filter-select wb-filter-short">
                                        </asp:DropDownList>
                                        <span class="wb-unit">To</span>
                                        <asp:DropDownList ID="ddlSubjectNoTo" runat="server" CssClass="wb-filter-select wb-filter-short">
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <%-- Step SX9 (D2): the order of the items inside each meeting, for View and Generate alike;
                                     Agenda Summary and Agenda Details only (shown in Page_Load). Agenda No is selected every
                                     time the page opens; the values are checked on the server (ReportsMgr.TryGetReportSort). --%>
                                <asp:Panel ID="pnlSortBy" runat="server" CssClass="wb-row" Visible="false">
                                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlSortBy">
                                        Sort by</label>
                                    <div class="wb-field">
                                        <asp:DropDownList ID="ddlSortBy" runat="server" CssClass="wb-filter-select" AutoPostBack="true"
                                            OnSelectedIndexChanged="ddlSortBy_SelectedIndexChanged">
                                            <asp:ListItem Text="Agenda No" Value="AgendaNo" Selected="True"></asp:ListItem>
                                            <asp:ListItem Text="Subject No" Value="SubjectNo"></asp:ListItem>
                                            <asp:ListItem Text="Department" Value="Department"></asp:ListItem>
                                            <asp:ListItem Text="Subject Type" Value="SubjectType"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </asp:Panel>
                                <div class="wb-actions">
                                    <asp:Button ID="btnView" runat="server" Text="View" OnClick="btnView_Click" CssClass="wb-btn" />
                                    <asp:Button ID="btnGenerateReport" runat="server" Text="Generate" OnClick="btnGenerateReport_Click"
                                        CssClass="wb-btn wb-btn-secondary" />
                                </div>
                            </div>
                        </div>
                    </asp:Panel>
                <asp:Panel ID="pnlViewReport" runat="server">
                    <%-- Step UI3d: the list card inside .wb-page (wb-card-list takes no room while the grid is not
                         rendered); the panel still hides it before View. "Items": each of the four reports lists agenda
                         or minutes items (Agenda No, Sub.No., Agenda Short Text). Step SX9: no sort by the column
                         headings (step SF2 had one); the list is in the order the report prints (Sort by, or Subject No
                         for Minutes and Minutes Extract) --%>
                    <div class="wb-card wb-card-list">
                        <div class="wb-card-header">
                            Items</div>
                        <div class="wb-table-scroll">
                                <asp:GridView ID="grvMinutes" runat="server" AutoGenerateColumns="false" CssClass="wb-table wb-table-wrap-head" AllowSorting="false" DataKeyNames="MeetingId" GridLines="None">
                                    <Columns>
                                        <asp:TemplateField>
                                            <%-- Step SX4 (R9): the heading centred over its centred cells (wb-th-center) --%>
                                            <HeaderTemplate><span class="wb-th-center">S.No.</span></HeaderTemplate>
                                            <ItemTemplate>
                                                <%# Container.DataItemIndex+1 + "."%>
                                            </ItemTemplate>
                                            <ItemStyle CssClass="wb-col-action wb-col-center" />
                                        </asp:TemplateField>
                                        <asp:TemplateField>
                                            <HeaderTemplate>
                                                Meeting No
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblMeetingNoe" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingNo")) %>' runat="server" />
                                                <asp:HiddenField ID="hdnMeetingNo" runat="server" />
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:TemplateField>
                                            <HeaderTemplate>
                                                Meeting Date
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblMeetingDate" runat="server" SkinID="lblskingen" Text='<%#Eval("MeetingDate", "{0:dd-MMM-yyyy}")%>'></asp:Label>
                                                <%--&nbsp; / &nbsp;
                                                <asp:Label ID="lblMeetingTime" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingTime")) %>'></asp:Label>
                                                Hrs.--%>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:TemplateField>
                                            <HeaderTemplate>
                                                Agenda No
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblAgendaNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("AgendaNo")) %>'></asp:Label>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:TemplateField>
                                            <HeaderTemplate>
                                                Sub.No.
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblSubjectNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(BMMSBAL.AgendaMgr.SubjectNoText(Eval("SubjectNo"))) %>'></asp:Label>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:TemplateField>
                                            <HeaderTemplate>
                                                Department Name
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDepartmentName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("DepartmentName")) %>'></asp:Label>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:TemplateField>
                                            <HeaderTemplate>
                                                Agenda Short Text
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblShortText" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("ShortText")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle CssClass="wb-col-text" />
                                        </asp:TemplateField>
                                        <%-- Step RA1b: shown only in the every-status Minutes report (Controller, Management) --%>
                                        <asp:TemplateField HeaderText="Minutes status" Visible="false">
                                            <ItemTemplate>
                                                <asp:Label ID="lblMinutesStatus" runat="server" SkinID="lblskingen" Text='<%# StatusMarkText(Container.DataItem) %>'></asp:Label>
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
                </asp:Panel>
                </div>
            </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>
</asp:Content>
