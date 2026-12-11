<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="BackupDatabase.aspx.cs" Inherits="BMMS.Master.BackupDatabase" Title="BackupDatabase"
    ValidateRequest="false" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%-- Step UI3b: the Masters' look; the message box is new (the success and failure messages, D1) --%>
    <div class="wb-page">
        <div class="wb-breadcrumb">
            Admin<span class="wb-breadcrumb-sep">/</span>Backup Database</div>
        <h1 class="wb-h1">
            Backup Database</h1>
        <div aria-live="polite">
            <div id="divErrLogin" runat="server" class="divErrorHide">
                <span id="spanErrLogin" runat="server" class="lblError"></span>
            </div>
        </div>
        <div class="wb-card">
            <div class="wb-card-header">
                Backup</div>
            <%-- the note as the Masters' help line, in the card and outside the body: lined up with the button (both 16 px in) --%>
            <p class="wb-help">
                <asp:Literal ID="ltrlNote" runat="server"></asp:Literal></p>
            <div class="wb-card-body">
                <div class="wb-actions wb-actions-flush">
                    <%-- Step SX2 (U9): after the confirm the button greys and reads "Backing up..." until the page comes back
                         (the server renders it enabled again with its own text); UseSubmitBehavior="false" posts the click
                         through __doPostBack, so the disabled button still reaches the server. The confirm text is unchanged. --%>
                    <asp:Button ID="btnBackupDatabase" runat="server" Text="Backup Database" CssClass="wb-btn" UseSubmitBehavior="false"
                        OnClick="btnBackupDatabase_Click" OnClientClick="if (!confirm('Do you want to back up the database now? This can take a few minutes.')) return false; this.disabled = true; this.value = 'Backing up...';" />
                </div>
            </div>
        </div>
        <div class="wb-card">
            <div class="wb-card-header">
                Backups</div>
            <div class="wb-table-scroll">
                <asp:GridView ID="grvSqlBackup" runat="server" AutoGenerateColumns="false" CssClass="wb-table"
                    AllowSorting="true" DataKeyNames="Audit_Trail_SqlBackup_Id" GridLines="None"
                    OnSorting="grvRecord_Sorting">
                    <Columns>
                        <asp:TemplateField HeaderText="S.No.">
                            <ItemTemplate>
                                <%# Container.DataItemIndex+1 + "."%>
                            </ItemTemplate>
                            <ItemStyle CssClass="wb-col-action" />
                        </asp:TemplateField>
                        <asp:TemplateField SortExpression="Backup_File_Name">
                            <HeaderTemplate>
                                <asp:LinkButton ID="lnk1" runat="server" Text="Backup File Name" CommandName="Sort"
                                    CommandArgument="Backup_File_Name"></asp:LinkButton>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBackup_File_Name" Text='<%# HttpUtility.HtmlEncode(Eval("Backup_File_Name")) %>' runat="server" />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <%-- "Name (login)" by User_Id, " (inactive)" added (step UN3) --%>
                        <asp:TemplateField SortExpression="UserDisplayName">
                            <HeaderTemplate>
                                <asp:LinkButton ID="lnk2" runat="server" Text="Backup By" CommandName="Sort"
                                    CommandArgument="UserDisplayName"></asp:LinkButton>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblUserName" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("UserDisplayName")) %>' runat="server" />
                            </ItemTemplate>
                            <ItemStyle CssClass="wb-user-cell" />
                        </asp:TemplateField>
                        <asp:TemplateField SortExpression="Backup_Date_Time">
                            <HeaderTemplate>
                                <asp:LinkButton ID="lnk3" runat="server" Text="Backup Date Time" CommandName="Sort"
                                    CommandArgument="Backup_Date_Time"></asp:LinkButton>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBackup_Date_Time" runat="server" SkinID="lblskingen" Text='<%#Eval("Backup_Date_Time", "{0:dd-MMM-yyyy HH:mm:ss}")%>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField SortExpression="User_IP_Address">
                            <HeaderTemplate>
                                <asp:LinkButton ID="lnk4" runat="server" Text="User IP Address" CommandName="Sort"
                                    CommandArgument="User_IP_Address"></asp:LinkButton>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblUser_IP_Address" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("User_IP_Address")) %>'></asp:Label>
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
</asp:Content>
