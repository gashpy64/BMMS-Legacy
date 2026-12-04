<%@ Page Language="C#" MasterPageFile="~/MasterPage/MainNoMenu.Master" AutoEventWireup="true"
    Codebehind="ChangePasswordFirst.aspx.cs" Inherits="BMMS.ChangePasswordFirst" Title="Change Password"
    ValidateRequest="false" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%-- Step UI3b: the Masters' look only; the controls, their ids and the save code are unchanged (the security pass
         works on btnChangePwd_Click and PageValidation; a line of its own can go into the wb-help area) --%>
    <div class="wb-page">
        <h1 class="wb-h1">
            Change Password</h1>
        <asp:Panel ID="pnlPwd" runat="server">
            <div aria-live="polite">
                <div id="divErrLogin" runat="server" class="divErrorHide">
                    <span id="spanErrLogin" runat="server" class="lblError"></span>
                </div>
            </div>
            <div class="wb-card">
                <div class="wb-card-header">
                    Change your password</div>
                <div class="wb-card-body">
                    <div class="wb-row">
                        <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtOldPassword">
                            Old Password <span class="wb-req">*</span></label>
                        <div class="wb-field">
                            <asp:TextBox ID="txtOldPassword" runat="server" TextMode="Password"
                                oncopy="return false" oncut="return false" onpaste="return false"></asp:TextBox>
                            <cc1:FilteredTextBoxExtender ID="FilteredTextBoxExtender3" runat="server" TargetControlID="txtOldPassword"
                                InvalidChars=" .,;" FilterMode="InvalidChars" FilterType="Custom">
                            </cc1:FilteredTextBoxExtender>
                        </div>
                    </div>
                    <div class="wb-row">
                        <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtNewPassword">
                            New Password <span class="wb-req">*</span></label>
                        <div class="wb-field">
                            <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password"
                                oncopy="return false" oncut="return false" onpaste="return false"></asp:TextBox>
                            <cc1:FilteredTextBoxExtender ID="FilteredTextBoxExtender1" runat="server" TargetControlID="txtNewPassword"
                                InvalidChars=" .,;" FilterMode="InvalidChars" FilterType="Custom">
                            </cc1:FilteredTextBoxExtender>
                            <cc1:PasswordStrength ID="PasswordStrength2" runat="server" TargetControlID="txtNewPassword"
                                DisplayPosition="BelowLeft" StrengthIndicatorType="Text" PreferredPasswordLength="6"
                                PrefixText="Strength:" TextCssClass="TextIndicator_TextBox1" MinimumNumericCharacters="1"
                                MinimumSymbolCharacters="1" RequiresUpperAndLowerCaseCharacters="true" TextStrengthDescriptions=" Poor; Weak; Good; Strong; Excellent"
                                TextStrengthDescriptionStyles="textIndicator_poor; textIndicator_weak; textIndicator_good; textIndicator_strong; textIndicator_excellent"
                                HelpHandlePosition="AboveLeft" CalculationWeightings="25;25;15;35">
                            </cc1:PasswordStrength>
                        </div>
                    </div>
                    <div class="wb-row">
                        <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtConfirmPassword">
                            Confirm Password <span class="wb-req">*</span></label>
                        <div class="wb-field">
                            <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password"
                                oncopy="return false" oncut="return false" onpaste="return false"></asp:TextBox>
                            <cc1:FilteredTextBoxExtender ID="FilteredTextBoxExtender4" runat="server" TargetControlID="txtConfirmPassword"
                                InvalidChars=" .,;" FilterMode="InvalidChars" FilterType="Custom">
                            </cc1:FilteredTextBoxExtender>
                        </div>
                    </div>
                    <ul class="wb-help wb-help-list">
                        <li>Password length minimum of 6 characters in length.</li>
                        <li>The password should contain combination of UpperCase, LowerCase, Number and Special
                            Character.</li>
                    </ul>
                    <div class="wb-actions">
                        <asp:Button ID="btnChangePwd" runat="server" Text="Submit" CssClass="wb-btn"
                            OnClick="btnChangePwd_Click" />
                    </div>
                </div>
            </div>
        </asp:Panel>
    </div>
</asp:Content>
