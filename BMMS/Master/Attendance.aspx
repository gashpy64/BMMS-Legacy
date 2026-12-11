<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="Attendance.aspx.cs" Inherits="BMMS.Master.Attendance" Title="Untitled Page"
    ValidateRequest="false" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%-- Step UI3b: the Masters' look --%>
    <div class="wb-page">
        <div class="wb-breadcrumb">
            Master<span class="wb-breadcrumb-sep">/</span>Attendance</div>
        <h1 class="wb-h1">
            Attendance</h1>
        <div aria-live="polite">
            <div id="divErrLogin" runat="server" class="divErrorHide">
                <span id="spanErrLogin" runat="server" class="lblError"></span>
            </div>
        </div>
        <div class="wb-card">
            <div class="wb-card-header">
                Meeting</div>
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
                        <asp:DropDownList ID="ddlMeeting" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="ddlMeeting_SelectedIndexChanged">
                        </asp:DropDownList>
                    </div>
                </div>
                <%-- Step AT1: the date of the chosen meeting, shown only (set by the code, never read back).
                     .wb-field-check makes the field as high as an input, so the text lines up with its caption --%>
                <div class="wb-row">
                    <div class="wb-label">
                        Meeting Date</div>
                    <div class="wb-field wb-field-check">
                        <asp:Label ID="lblMeetingDate" runat="server"></asp:Label>
                    </div>
                </div>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlChairmanName">
                        Chairman Name <span class="wb-req">*</span></label>
                    <div class="wb-field">
                        <asp:DropDownList ID="ddlChairmanName" runat="server">
                        </asp:DropDownList>
                    </div>
                </div>
            </div>
        </div>
        <asp:Panel ID="pnlAttendance" runat="server">
            <div class="wb-card">
                <div class="wb-card-header">
                    Committee Members</div>
                <div class="wb-table-scroll">
                    <asp:GridView ID="grvCommitteeMember" runat="server" AutoGenerateColumns="False" CssClass="wb-table"
                        GridLines="None" OnRowDataBound="grvCommitteeMember_RowDataBound">
                        <Columns>
                            <%-- the check boxes stay as they are: the Select All script walks the cell's child nodes --%>
                            <asp:TemplateField HeaderText="Select">
                                <HeaderTemplate>
                                    <asp:CheckBox ID="cbSelectAll" runat="server" />
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbMember" runat="server" />
                                </ItemTemplate>
                                <ItemStyle CssClass="wb-col-action" />
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Member Name">
                                <ItemTemplate>
                                    <asp:Label ID="lblMemberName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("MemberName")) %>' Visible="true"></asp:Label>
                                    <asp:Label ID="lblMemberId" runat="server" Text='<% #Eval("MemberId") %>' Visible="false"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Designation Name">
                                <ItemTemplate>
                                    <asp:Label ID="lblDesignationName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("DesignationName")) %>'
                                        Visible="true"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Member Type Name">
                                <ItemTemplate>
                                    <asp:Label ID="lblMemberTypeName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("MemberTypeName")) %>'
                                        Visible="true"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="divNoRecord">
                                This committee has no members on the meeting date.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
            <div class="wb-card">
                <div class="wb-card-header">
                    Meeting Members</div>
                <div class="wb-table-scroll">
                    <asp:GridView ID="grvMeetingMember" runat="server" AutoGenerateColumns="False" CssClass="wb-table"
                        GridLines="None" OnRowDataBound="grvMeetingMember_RowDataBound">
                        <Columns>
                            <%-- the check boxes stay as they are: the Select All script walks the cell's child nodes --%>
                            <asp:TemplateField HeaderText="Select">
                                <HeaderTemplate>
                                    <asp:CheckBox ID="cbSelectAll" runat="server" />
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbMember" runat="server" />
                                </ItemTemplate>
                                <ItemStyle CssClass="wb-col-action" />
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Member Name">
                                <ItemTemplate>
                                    <asp:Label ID="lblMemberName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("MemberName")) %>' Visible="true"></asp:Label>
                                    <asp:Label ID="lblMemberId" runat="server" Text='<% #Eval("MemberId") %>' Visible="false"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Designation Name">
                                <ItemTemplate>
                                    <asp:Label ID="lblDesignationName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("DesignationName")) %>'
                                        Visible="true"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Member Type Name">
                                <ItemTemplate>
                                    <asp:Label ID="lblMemberTypeName" runat="server" Text='<%# HttpUtility.HtmlEncode(Eval("MemberTypeName")) %>'
                                        Visible="true"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="divNoRecord">
                                No members are tagged to this meeting.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
            <%-- Update saves both grids: its own bar below both cards, lined up with the cards' edge --%>
            <div class="wb-actions wb-actions-flush">
                <asp:Button ID="btnUpdate" runat="server" CssClass="wb-btn" Text="Update" OnClick="btnUpdate_Click"
                    OnClientClick="return confirm('Do you want to Update Attendance?');" />
                <asp:Button ID="btnCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel" OnClick="btnCancel_Click" />
            </div>
        </asp:Panel>
    </div>
    <script type="text/javascript">
                 function SelectAllCommitteeMember(id)
                    {
                        //get reference of GridView control
                        var grid = document.getElementById("<%= grvCommitteeMember.ClientID %>");
                        //variable to contain the cell of the grid
                        var cell;
                        
                        if (grid.rows.length > 0)
                        {
                            //loop starts from 1. rows[0] points to the header.
                            for (i=1; i<grid.rows.length; i++)
                            {
                                //get the reference of first column
                                cell = grid.rows[i].cells[0];
                                
                                //loop according to the number of childNodes in the cell
                                for (j=0; j<cell.childNodes.length; j++)
                                {           
                                    //if childNode type is CheckBox                 
                                    if (cell.childNodes[j].type =="checkbox")
                                    {
                                    //assign the status of the Select All checkbox to the cell checkbox within the grid
                                        cell.childNodes[j].checked = document.getElementById(id).checked;
                                    }
                                }
                            }
                        }
                    }
    </script>

    <script type="text/javascript">
                 function SelectAllMeetingMember(id)
                    {
                        //get reference of GridView control
                        var grid = document.getElementById("<%= grvMeetingMember.ClientID %>");
                        //variable to contain the cell of the grid
                        var cell;
                        
                        if (grid.rows.length > 0)
                        {
                            //loop starts from 1. rows[0] points to the header.
                            for (i=1; i<grid.rows.length; i++)
                            {
                                //get the reference of first column
                                cell = grid.rows[i].cells[0];
                                
                                //loop according to the number of childNodes in the cell
                                for (j=0; j<cell.childNodes.length; j++)
                                {           
                                    //if childNode type is CheckBox                 
                                    if (cell.childNodes[j].type =="checkbox")
                                    {
                                    //assign the status of the Select All checkbox to the cell checkbox within the grid
                                        cell.childNodes[j].checked = document.getElementById(id).checked;
                                    }
                                }
                            }
                        }
                    }
    </script>

</asp:Content>
