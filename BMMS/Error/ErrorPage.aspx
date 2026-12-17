<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="ErrorPage.aspx.cs" Inherits="BMMS.Error.ErrorPage" Title="Untitled Page" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%-- Step UI3b: the Masters' look. Fixed text only (step E2): no exception message, nothing taken from the address --%>
    <div class="wb-page">
        <asp:Panel ID="Panel1" runat="server" SkinID="pnlSkin">
            <h1 class="wb-h1">
                <asp:Label ID="lblHeading" runat="server" SkinID="lblHeaderText" Text="Error"></asp:Label></h1>
            <div class="wb-card">
                <div class="wb-card-body">
                    <p class="wb-dialog-text">
                        <asp:Label ID="Label1" runat="server" Text="This action could not be completed because of an error on the server. Use Exit to return to the page and check what was saved, then try again. If it happens again, tell your Admin."></asp:Label></p>
                    <div class="wb-actions wb-actions-flush">
                        <asp:Button ID="btnExit" runat="server" CssClass="wb-btn" Text="Exit" OnClick="btnExit_Click" />
                    </div>
                </div>
            </div>
        </asp:Panel>
    </div>
</asp:Content>
