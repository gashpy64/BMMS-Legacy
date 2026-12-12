<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="AttendanceDetails.aspx.cs" Inherits="BMMS.Report.AttendanceDetails"
    Title="Attendance Details" ValidateRequest="false" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%-- Step UI2b: the Masters' form look (Committee Master): breadcrumb and title as in the menu, a card with label
         and field rows. Step UI3d: the attendance list is a second card inside .wb-page (was the old frame outside
         it, UI2b R12). Control IDs, events and the handlers are unchanged. --%>
    <div class="wb-page">
        <div class="wb-breadcrumb">
            Reports<span class="wb-breadcrumb-sep">/</span>Attendance Details</div>
        <h1 class="wb-h1">
            Attendance Details</h1>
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
                        Committee Name <span class="wb-req">*</span></label>
                    <div class="wb-field">
                        <asp:DropDownList ID="ddlCommittee" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="ddlCommittee_SelectedIndexChanged">
                        </asp:DropDownList>
                    </div>
                </div>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlMeeting">
                        Meeting No <span class="wb-req">*</span></label>
                    <div class="wb-field">
                        <%-- Step AD1: the postback stays, so a change hides a list already shown (D1) --%>
                        <asp:DropDownList ID="ddlMeeting" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="ddlMeeting_SelectedIndexChanged">
                        </asp:DropDownList>
                    </div>
                </div>
                <%-- Step AD1: the list shows only on View (D1, D2) --%>
                <div class="wb-actions">
                    <asp:Button ID="btnView" runat="server" Text="View" OnClick="btnView_Click" CssClass="wb-btn" />
                </div>
            </div>
        </div>
    <asp:Panel ID="pnlAttendance" runat="server">
        <%-- Step UI3d: the list card (wb-card-list takes no room while the grid is not rendered) --%>
        <div class="wb-card wb-card-list">
            <div class="wb-card-header">
                Attendance</div>
            <div class="wb-table-scroll">
                        <asp:GridView ID="grvAttendanceMember" runat="server" SkinID="grvSkinNoPaging" AutoGenerateColumns="false" CssClass="wb-table wb-table-wrap-head" AllowSorting="true" GridLines="None" OnSorting="grvRecord_Sorting">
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
                                        <asp:LinkButton ID="LinkButton1" runat="server" Text="Committee Name" CommandName="Sort" CommandArgument="CommitteeName"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCommitteeName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("CommitteeName")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="MeetingNo">
                                    <HeaderTemplate>
                                        <asp:LinkButton ID="LinkButton2" runat="server" Text="Meeting No" CommandName="Sort" CommandArgument="MeetingNo"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMeetingNo" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("MeetingNo")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="MeetingDate">
                                    <HeaderTemplate>
                                        <asp:LinkButton ID="LinkButton5" runat="server" Text="Meeting Date" CommandName="Sort" CommandArgument="MeetingDate"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMeetingDate" runat="server" SkinID="lblskingen" Text='<%#Eval("MeetingDate", "{0:dd-MMM-yyyy}")%>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="MemberName">
                                    <HeaderTemplate>
                                        <asp:LinkButton ID="LinkButton3" runat="server" Text="Member Name" CommandName="Sort" CommandArgument="MemberName"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemberName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("MemberName")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="DesignationName">
                                    <HeaderTemplate>
                                        <asp:LinkButton ID="LinkButton4" runat="server" Text="Designation" CommandName="Sort" CommandArgument="DesignationName"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesignationName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("DesignationName")) %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField SortExpression="Attendance">
                                    <HeaderTemplate>
                                        <asp:LinkButton ID="LinkButton6" runat="server" Text="Attendance" CommandName="Sort" CommandArgument="Attendance"></asp:LinkButton>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAttendance" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("Attendance")) %>'></asp:Label>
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
</asp:Content>
