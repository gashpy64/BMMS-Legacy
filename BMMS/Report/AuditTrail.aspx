<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="AuditTrail.aspx.cs" Inherits="BMMS.Report.AuditTrail" Title="Audit Trail" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>
            <asp:Panel ID="pnlCommitteeMaster" runat="server">
                <%-- Step UI3b: the Masters' look and a breadcrumb. Step UI3d (UI3b D4): the date boxes take the focus and
                     stay closed to typing (the HTML attribute readonly, set in Page_Load; wb-date-picker) with the hint
                     under them, as Minutes > Followup (UI3a) --%>
                <div class="wb-page">
                    <div class="wb-breadcrumb">
                        Admin<span class="wb-breadcrumb-sep">/</span>Audit Trail</div>
                    <h1 class="wb-h1">
                        Audit Trail</h1>
                    <%-- Step SX4 (R17): the standard message block, for a date box that holds no valid date --%>
                    <div aria-live="polite">
                        <div id="divErrLogin" runat="server" class="divErrorHide">
                            <span id="spanErrLogin" runat="server" class="lblError"></span>
                        </div>
                    </div>
                    <div class="wb-card">
                        <div class="wb-card-header">
                            Find changes</div>
                        <div class="wb-card-body">
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtFromDate">
                                    From Date <span class="wb-req">*</span></label>
                                <div class="wb-field">
                                    <asp:TextBox ID="txtFromDate" runat="server" CssClass="wb-date-picker" aria-describedby="hintAuditTrailDates"></asp:TextBox>
                                    <asp:ImageButton runat="Server" ID="imgFromDate" Width="18px" ImageUrl="~/Images/Common/calendar.png" AlternateText="Open the calendar for From Date" ToolTip="Open the calendar" />
                                    <cc1:CalendarExtender CssClass="cal_Theme1" ID="CalendarExtender2" runat="server"
                                        TargetControlID="txtFromDate" Animated="true" Format="dd-MMM-yyyy" PopupPosition="Right"
                                        PopupButtonID="imgFromDate">
                                    </cc1:CalendarExtender>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtToDate">
                                    To Date</label>
                                <div class="wb-field">
                                    <asp:TextBox ID="txtToDate" runat="server" CssClass="wb-date-picker" aria-describedby="hintAuditTrailDates"></asp:TextBox>
                                    <asp:ImageButton runat="Server" ID="imgToDate" Width="18px" ImageUrl="~/Images/Common/calendar.png" AlternateText="Open the calendar for To Date" ToolTip="Open the calendar" />
                                    <cc1:CalendarExtender CssClass="cal_Theme1" ID="CalendarExtender1" runat="server"
                                        TargetControlID="txtToDate" Animated="true" Format="dd-MMM-yyyy" PopupPosition="Right"
                                        PopupButtonID="imgToDate">
                                    </cc1:CalendarExtender>
                                    <span class="wb-hint" id="hintAuditTrailDates">Pick the dates with the calendar buttons.</span>
                                </div>
                            </div>
                            <div class="wb-row">
                                <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlUsers">
                                    User</label>
                                <div class="wb-field">
                                    <%-- "Name (login)", value UserId (step UN3) --%>
                                    <asp:DropDownList ID="ddlUsers" runat="server" CssClass="wb-user-select" DataTextField="UserDisplayName"
                                        DataValueField="UserId">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="wb-actions">
                                <asp:Button ID="btnSubmit" runat="server" CssClass="wb-btn" Text="Submit" OnClick="btnSubmit_Click" />
                            </div>
                        </div>
                    </div>
                    <div class="wb-card">
                        <div class="wb-card-header">
                            Changes</div>
                        <div class="wb-table-scroll">
                        <asp:GridView ID="grvAuditTrail" runat="server" AutoGenerateColumns="false" CssClass="wb-table"
                            AllowSorting="true" DataKeyNames="Audit_Trail_Maser_Id" GridLines="None"
                            OnSorting="grvRecord_Sorting">
                            <Columns>
                                <asp:TemplateField HeaderText="S.No.">
                                    <ItemTemplate>
                                        <%# Container.DataItemIndex+1 + "."%>
                                    </ItemTemplate>
                                    <ItemStyle CssClass="wb-col-action" />
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Audit_Table">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Audit Table" CommandName="Sort"
                                            CommandArgument="Audit_Table"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAudit_Table" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("Audit_Table")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Key_Field">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Key Field" CommandName="Sort"
                                            CommandArgument="Key_Field"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblKey_Field" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("Key_Field")) %>' runat="server" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Key_Value">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Key Value" CommandName="Sort"
                                            CommandArgument="Key_Value"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblKey_Value" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("Key_Value")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Field_Name">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Field Name" CommandName="Sort"
                                            CommandArgument="Field_Name"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblField_Name" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("Field_Name")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <%-- Step SX2 (R12): the change type as a word, and the old and new values in full, wrapped and
                                     HTML-encoded (AuditTypeText, AuditValueText in the code; a secret-looking field shows "(hidden)").
                                     The value divs are written on one line: they keep line breaks (pre-wrap). --%>
                                <asp:TemplateField SortExpression="Audit_Type">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Change Type" CommandName="Sort"
                                            CommandArgument="Audit_Type"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate><%# AuditTypeText(Eval("Audit_Type")) %></ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="Old Value">
                                    <ItemTemplate><div class="wb-cell-text"><%# AuditValueText(Eval("Field_Name"), Eval("Old_Value")) %></div></ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="New Value">
                                    <ItemTemplate><div class="wb-cell-text"><%# AuditValueText(Eval("Field_Name"), Eval("New_Value")) %></div></ItemTemplate>
                                </asp:TemplateField>
                                <%-- "Name (login)" by Update_By, "(unknown user)" for a user that no longer exists (step UN3) --%>
                                <asp:TemplateField SortExpression="UserDisplayName">
                                    <HeaderTemplate>
                                        <asp:LinkButton runat="server" Text="Update By" CommandName="Sort"
                                            CommandArgument="UserDisplayName"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUpdate_By_Name" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("UserDisplayName")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle CssClass="wb-user-cell" />
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Update_On">
                                    <HeaderTemplate>
                                        <asp:LinkButton ID="LinkButton1" runat="server" Text="Update On" CommandName="Sort"
                                            CommandArgument="Update_On"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUpdate_On" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("Update_On")) %>'></asp:Label>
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
