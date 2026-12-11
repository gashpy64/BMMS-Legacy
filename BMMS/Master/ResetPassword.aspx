<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="ResetPassword.aspx.cs" Inherits="BMMS.Master.ResetPassword" Title="ResetPassword"
    ValidateRequest="false" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>
            <div class="wb-page">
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
                <%-- Step UI3b: the Masters' look; the controls, the confirm and the reset code are unchanged --%>
                <div class="wb-breadcrumb">
                    Admin<span class="wb-breadcrumb-sep">/</span>Reset Password</div>
                <h1 class="wb-h1">
                    Reset Password</h1>
                <div aria-live="polite">
                    <div id="divErrLogin" runat="server" class="divErrorHide">
                        <span id="spanErrLogin" runat="server" class="lblError"></span>
                    </div>
                </div>
                <div class="wb-card">
                    <div class="wb-card-header">
                        Choose a user</div>
                    <div class="wb-card-body">
                        <div class="wb-row">
                            <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlLoginUser">
                                User</label>
                            <div class="wb-field">
                                <%-- "Name (login)", value UserId (step UN3) --%>
                                <asp:DropDownList ID="ddlLoginUser" runat="server" CssClass="wb-user-select" AutoPostBack="true"
                                    OnSelectedIndexChanged="ddlLoginUser_SelectedIndexChanged">
                                </asp:DropDownList>
                                <div class="wb-field-full">
                                    <asp:Literal ID="ltrlUserDetails" runat="server"></asp:Literal>
                                </div>
                            </div>
                        </div>
                        <asp:Panel ID="pnlResetPassword" runat="server" CssClass="wb-actions">
                            <asp:Button ID="btnResetPassword" runat="server" Text="Reset Password" CssClass="wb-btn"
                                OnClick="btnResetPassword_Click" OnClientClick="return confirm('Reset this user\'s password to the default password?');" />
                        </asp:Panel>
                    </div>
                </div>
            </div>
        </ContentTemplate>
    </asp:UpdatePanel>
</asp:Content>
