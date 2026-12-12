<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="SMTPServerConfig.aspx.cs" Inherits="BMMS.Master.SMTPServerConfig"
    Title="SMTPServerConfig" ValidateRequest="false" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%-- Step UI3b: the Masters' look; the controls, the Edit / Update / Cancel modes and the save code are unchanged.
         The two password boxes (one shown at a time by the code) share one label through aria-labelledby. --%>
    <div class="wb-page">
        <div class="wb-breadcrumb">
            Admin<span class="wb-breadcrumb-sep">/</span>SMTP Configuration</div>
        <h1 class="wb-h1">
            SMTP Configuration</h1>
        <div aria-live="polite">
            <div id="divErrLogin" runat="server" class="divErrorHide">
                <span id="spanErrLogin" runat="server" class="lblError"></span>
            </div>
        </div>
        <div class="wb-card">
            <div class="wb-card-header">
                Mail server</div>
            <div class="wb-card-body">
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtSMTPServer">
                        SMTP Server <span class="wb-req">*</span></label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtSMTPServer" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtSMTPServerPort">
                        SMTP Server Port <span class="wb-req">*</span></label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtSMTPServerPort" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtUserName">
                        User Name</label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtUserName" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="wb-row">
                    <div class="wb-label" id="lblSmtpPassword">
                        Password</div>
                    <div class="wb-field">
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" aria-labelledby="lblSmtpPassword"></asp:TextBox>
                        <asp:TextBox ID="txtPasswordDisplay" runat="server" Text="****************" aria-labelledby="lblSmtpPassword"></asp:TextBox>
                        <cc1:FilteredTextBoxExtender ID="FilteredTextBoxExtender3" runat="server" TargetControlID="txtPassword"
                            InvalidChars=" .,;" FilterMode="InvalidChars" FilterType="Custom">
                        </cc1:FilteredTextBoxExtender>
                    </div>
                </div>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtFromMailId">
                        From Mail Id <span class="wb-req">*</span></label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtFromMailId" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtBcc">
                        Bcc</label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtBcc" runat="server"></asp:TextBox>
                    </div>
                </div>
                <%-- Step SP2 (D5): STARTTLS; off for an existing row (step 64 default) --%>
                <div class="wb-row">
                    <label class="wb-label" for="ctl00_ContentPlaceHolder1_chkEnableSsl">
                        Use secure connection (STARTTLS)</label>
                    <div class="wb-field wb-field-check">
                        <asp:CheckBox ID="chkEnableSsl" runat="server" Checked="false" />
                    </div>
                </div>
                <p class="wb-help">
                    User Name and Password: fill both for a mail server that needs a login, or leave both empty
                    for one without login.</p>
                <p class="wb-help">
                    Use secure connection (STARTTLS): tick it when the mail server asks for it, usually on port 587.
                    A server that only accepts SSL from the start (port 465) is not supported.</p>
                <p class="wb-help">
                    A new or reset database has a safe default that sends no real mail: server localhost, port 25,
                    no login, From noreply@example.invalid, no Bcc. Until real settings are entered here, every
                    mail fails. A new agenda item is still saved, and the screen says that the mail could not be
                    sent. For testing, run a local mail catcher on port 25.</p>
                <div class="wb-actions">
                    <asp:Button ID="btnEdit" runat="server" Text="Edit" CssClass="wb-btn" OnClick="btnEdit_Click" />
                    <asp:Button ID="btnUpdate" runat="server" Text="Update" CssClass="wb-btn" OnClick="btnUpdate_Click" />
                    <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="wb-btn wb-btn-secondary" OnClick="btnCancel_Click" />
                </div>
            </div>
        </div>
    </div>
</asp:Content>
