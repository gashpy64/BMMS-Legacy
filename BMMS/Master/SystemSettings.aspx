<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="SystemSettings.aspx.cs" Inherits="BMMS.Master.SystemSettings" Title="System Settings" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="wb-page">
        <div class="wb-breadcrumb">
            Admin<span class="wb-breadcrumb-sep">/</span>System Settings</div>
        <h1 class="wb-h1">
            System Settings</h1>
        <div aria-live="polite">
            <div id="divErrLogin" runat="server" class="divErrorHide">
                <span id="spanErrLogin" runat="server" class="lblError"></span>
            </div>
            <div id="divOrgNotSet" runat="server" class="divError" visible="false">
                <span class="lblError">Organisation details are not set. Notices, minutes, reports and certificates
                    print no organisation name or address until you fill them in below.</span>
            </div>
        </div>
        <div class="wb-card">
            <div class="wb-card-header">
                Agenda</div>
            <div class="wb-card-body">
                <div class="wb-row">
                    <div class="wb-field">
                        <asp:CheckBox ID="chkAgendaControllerBypass" runat="server"
                            Text="Controller can add, edit and delete agenda items after the agenda is finalized" />
                    </div>
                </div>
                <p class="wb-help">
                    Applies until the minutes are finalized. Default: on.
                    <asp:Literal ID="litLastChanged" runat="server"></asp:Literal></p>
                <%-- Step SX2 (LR1-2): the message of this card, next to its buttons --%>
                <div id="divMsgAgenda" runat="server" class="divErrorHide" role="status">
                    <span id="spanMsgAgenda" runat="server" class="lblError"></span>
                </div>
                <div class="wb-actions">
                    <asp:Button ID="btnSave" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnSave_Click" />
                    <asp:Button ID="btnCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel"
                        OnClick="btnCancel_Click" />
                </div>
            </div>
        </div>
        <%-- Step UD1a (BMMS-Fix-UserHistory-Step39.sql): rule 6, stored only; hidden until step 39 is installed --%>
        <asp:Panel ID="pnlDeptRule" runat="server" CssClass="wb-card" Visible="false">
            <div class="wb-card-header">
                Department without an active Manager</div>
            <div class="wb-card-body">
                <div class="wb-row">
                    <div class="wb-label" id="lblDeptNoManagerAction">
                        A new agenda item is</div>
                    <div class="wb-field">
                        <asp:RadioButtonList ID="rblDeptNoManagerAction" runat="server" CssClass="wb-radio-list"
                            RepeatDirection="Vertical" role="radiogroup" aria-labelledby="lblDeptNoManagerAction">
                            <asp:ListItem Text="Refused (default)" Value="refuse"></asp:ListItem>
                            <asp:ListItem Text="Sent to the Controller" Value="controller"></asp:ListItem>
                        </asp:RadioButtonList>
                    </div>
                </div>
                <p class="wb-help">
                    Used when a new agenda item's department has no active Manager. A change is
                    written to the audit trail.
                    <asp:Literal ID="litDeptRuleLastChanged" runat="server"></asp:Literal></p>
                <%-- Step SX2 (LR1-2): the message of this card, next to its buttons --%>
                <div id="divMsgDeptRule" runat="server" class="divErrorHide" role="status">
                    <span id="spanMsgDeptRule" runat="server" class="lblError"></span>
                </div>
                <div class="wb-actions">
                    <asp:Button ID="btnSaveDeptRule" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnSaveDeptRule_Click" />
                </div>
            </div>
        </asp:Panel>
        <%-- Step LR1 (BMMS-Fix-LogRetention-Step60.sql): hidden until step 60 has added the setting row --%>
        <asp:Panel ID="pnlLogRetention" runat="server" CssClass="wb-card" Visible="false" DefaultButton="btnSaveLogRetention">
            <div class="wb-card-header">
                Log files</div>
            <div class="wb-card-body">
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtLogRetentionDays" CssClass="wb-label">
                        Keep log files for</asp:Label>
                    <div class="wb-field wb-field-short">
                        <asp:TextBox ID="txtLogRetentionDays" runat="server" MaxLength="4"></asp:TextBox>
                        <span class="wb-unit">days</span>
                    </div>
                </div>
                <p class="wb-help">
                    The log files on the server (errors and page access). Each day BMMS deletes the files
                    older than this. 30 to 730 days; recommended: 90.
                    <asp:Literal ID="litLogRetentionLastChanged" runat="server"></asp:Literal></p>
                <%-- Step SX2 (LR1-2): the message of this card, next to its buttons --%>
                <div id="divMsgLogRetention" runat="server" class="divErrorHide" role="status">
                    <span id="spanMsgLogRetention" runat="server" class="lblError"></span>
                </div>
                <div class="wb-actions">
                    <asp:Button ID="btnSaveLogRetention" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnSaveLogRetention_Click" />
                </div>
            </div>
        </asp:Panel>
        <%-- Step SX8 (BMMS-Fix-MasterOrder-Step72.sql): hidden until step 72 has added the setting row. The folder is
             typed (no folder picker, no list of the server's folders); Check folder and Save run the same checks on the
             server, and only a folder that passes them is saved. --%>
        <asp:Panel ID="pnlBackupFolder" runat="server" CssClass="wb-card" Visible="false" DefaultButton="btnCheckBackupFolder">
            <div class="wb-card-header">
                Backup folder</div>
            <div class="wb-card-body">
                <div id="divBackupFolderWarn" runat="server" class="divError" visible="false" role="status">
                    <span class="lblError">The backup folder saved here cannot be used: it is inside the web site's folder
                        or is not a full folder path. Backup Database is turned off until you save another folder, or
                        save the box empty.</span>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtBackupFolder" CssClass="wb-label">
                        Backup folder</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtBackupFolder" runat="server" MaxLength="200"></asp:TextBox>
                        <span class="wb-help">A full folder path on a drive of the database server, e.g. D:\BMMS-Backups</span>
                        <span id="spanBackupFolderNetwork" runat="server" class="wb-help" visible="false">Set by the server
                            administrator (network folder). You can replace it with a drive folder or clear it.</span>
                    </div>
                </div>
                <p class="wb-help">
                    Where Backup Database writes its files, from the next backup on. The folder must be on a drive
                    of the database server, exist there and be outside the web site's folder; a network folder can
                    be set only by the server administrator. Type the path, press Check folder, then Save. Empty:
                    BMMS uses the folder set in the site's Web.config file, or else SQL Server's own default backup
                    folder. A change is written to the audit trail.
                    <asp:Literal ID="litBackupFolderLastChanged" runat="server"></asp:Literal></p>
                <div id="divMsgBackupFolder" runat="server" class="divErrorHide" role="status">
                    <span id="spanMsgBackupFolder" runat="server" class="lblError"></span>
                </div>
                <div class="wb-actions">
                    <asp:Button ID="btnCheckBackupFolder" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Check folder"
                        OnClick="btnCheckBackupFolder_Click" />
                    <asp:Button ID="btnSaveBackupFolder" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnSaveBackupFolder_Click" />
                </div>
            </div>
        </asp:Panel>
        <div class="wb-card">
            <div class="wb-card-header">
                Organisation details (printed on notices, minutes, reports and certificates)</div>
            <div class="wb-card-body">
                <p class="wb-help">
                    An empty field is left out of the printed output. Letters, digits and the usual punctuation
                    (Windows-1252 characters) only.</p>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtOrganisationName" CssClass="wb-label">
                        Organisation name</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtOrganisationName" runat="server" MaxLength="150"></asp:TextBox>
                        <span class="wb-help">Legal name, e.g. Example Company Limited</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtOrganisationShortName" CssClass="wb-label">
                        Short name</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtOrganisationShortName" runat="server" MaxLength="100"></asp:TextBox>
                        <span class="wb-help">Mail headers; empty: the organisation name</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtOrganisationTerm" CssClass="wb-label">
                        Organisation term</asp:Label>
                    <div class="wb-field wb-field-short">
                        <asp:TextBox ID="txtOrganisationTerm" runat="server" MaxLength="30"></asp:TextBox>
                        <span class="wb-help">As in "the Company's Board"; letters only; empty: Company</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtCertificateSignOff" CssClass="wb-label">
                        Certificate sign-off</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtCertificateSignOff" runat="server" MaxLength="150"></asp:TextBox>
                        <span class="wb-help">The text after "For", e.g. Example Company Ltd.,; empty: the organisation name</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtRegisteredOfficeLabel" CssClass="wb-label">
                        Office label</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtRegisteredOfficeLabel" runat="server" MaxLength="60"></asp:TextBox>
                        <span class="wb-help">e.g. Regd. &amp; Admin. Office</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtRegisteredOfficeLine1" CssClass="wb-label">
                        Office address line 1</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtRegisteredOfficeLine1" runat="server" MaxLength="100"></asp:TextBox>
                        <span class="wb-help">Street, e.g. 12 Sample Road</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtRegisteredOfficeLine2" CssClass="wb-label">
                        Office address line 2</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtRegisteredOfficeLine2" runat="server" MaxLength="100"></asp:TextBox>
                        <span class="wb-help">Locality</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtRegisteredOfficeCity" CssClass="wb-label">
                        City</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtRegisteredOfficeCity" runat="server" MaxLength="60"></asp:TextBox>
                        <span class="wb-help">Also the place line of the agenda summary</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtRegisteredOfficePinCode" CssClass="wb-label">
                        PIN code</asp:Label>
                    <div class="wb-field wb-field-short">
                        <asp:TextBox ID="txtRegisteredOfficePinCode" runat="server" MaxLength="12"></asp:TextBox>
                        <span class="wb-help">Digits, spaces and hyphens</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtOrganisationPhone" CssClass="wb-label">
                        Phone</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtOrganisationPhone" runat="server" MaxLength="60"></asp:TextBox>
                        <span class="wb-help">Certificate footer; digits, spaces and + - ( ) / ,</span>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtOrganisationFax" CssClass="wb-label">
                        Fax</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtOrganisationFax" runat="server" MaxLength="60"></asp:TextBox>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="txtOrganisationEmail" CssClass="wb-label">
                        E-mail</asp:Label>
                    <div class="wb-field">
                        <asp:TextBox ID="txtOrganisationEmail" runat="server" MaxLength="100"></asp:TextBox>
                        <span class="wb-help">Certificate footer; one address</span>
                    </div>
                </div>
                <p class="wb-help">
                    <asp:Literal ID="litOrgLastChanged" runat="server"></asp:Literal></p>
                <%-- Step SX2 (LR1-2): the message of this card, next to its buttons --%>
                <div id="divMsgOrganisation" runat="server" class="divErrorHide" role="status">
                    <span id="spanMsgOrganisation" runat="server" class="lblError"></span>
                </div>
                <div class="wb-actions">
                    <asp:Button ID="btnSaveOrganisation" runat="server" CssClass="wb-btn" Text="Save organisation details"
                        OnClick="btnSaveOrganisation_Click" />
                </div>
            </div>
        </div>
        <div class="wb-card">
            <div class="wb-card-header">
                Organisation logo (printed at the top of PDFs and reports)</div>
            <div class="wb-card-body">
                <div class="wb-row">
                    <div class="wb-label">
                        Current logo</div>
                    <div class="wb-field">
                        <asp:Image ID="imgLogo" runat="server" AlternateText="Organisation logo" Visible="false" />
                        <asp:Literal ID="litNoLogo" runat="server" Text="No logo is set: printed output shows the organisation name and address without a logo."></asp:Literal>
                    </div>
                </div>
                <div class="wb-row">
                    <asp:Label runat="server" AssociatedControlID="fuLogo" CssClass="wb-label">
                        New logo</asp:Label>
                    <div class="wb-field">
                        <asp:FileUpload ID="fuLogo" runat="server" accept=".png,.jpg,.jpeg,.gif" />
                    </div>
                </div>
                <p class="wb-help">
                    PNG, JPEG or GIF, at most 500 KB and 1000 x 300 pixels. It is stored as a PNG.</p>
                <%-- Step SX12: the logo box of the print header (ReportHeader) --%>
                <p class="wb-help">
                    The logo prints at the top left of every report, at most 18 mm high and 50 mm wide, next to the
                    organisation name and address. Best: a landscape logo about 3 times as wide as it is high, at least
                    600 x 180 pixels, PNG with a transparent background. A smaller logo is enlarged and looks blurred.</p>
                <%-- Step SX2 (LR1-2): the message of this card, next to its buttons --%>
                <div id="divMsgLogo" runat="server" class="divErrorHide" role="status">
                    <span id="spanMsgLogo" runat="server" class="lblError"></span>
                </div>
                <div class="wb-actions">
                    <asp:Button ID="btnUploadLogo" runat="server" CssClass="wb-btn" Text="Upload logo" OnClick="btnUploadLogo_Click" />
                    <asp:Button ID="btnRemoveLogo" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Remove logo"
                        OnClick="btnRemoveLogo_Click" OnClientClick="return confirm('Remove the organisation logo?');" />
                </div>
            </div>
        </div>
    </div>
</asp:Content>
