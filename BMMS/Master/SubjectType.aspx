<%@ Page Language="C#" MasterPageFile="~/MasterPage/Main.Master" AutoEventWireup="true"
    Codebehind="SubjectType.aspx.cs" Inherits="BMMS.Master.SubjectType" Title="Untitled Page" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="cc1" %>
<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="wb-page">
        <div class="wb-breadcrumb">
            Master<span class="wb-breadcrumb-sep">/</span>Subject Type Master</div>
        <h1 class="wb-h1">
            Subject Type Master</h1>
        <div aria-live="polite">
            <div id="divErrLogin" runat="server" class="divErrorHide">
                <span id="spanErrLogin" runat="server" class="lblError"></span>
            </div>
        </div>
        <asp:Panel ID="pnlViewSubjectType" runat="server">
            <div class="wb-card">
                <div class="wb-card-header">
                    Subject types</div>
                <div class="wb-toolbar">
                    <asp:Button ID="btnAdd" runat="server" CssClass="wb-btn" Text="Add" OnClick="btnAdd_Click" />
                </div>
                <div class="wb-table-scroll">
                    <asp:GridView ID="grvSubjectType" runat="server" SkinID="grvSkinNoPaging" AutoGenerateColumns="false"
                        CssClass="wb-table" AllowSorting="true" DataKeyNames="SubjectTypeId" GridLines="None"
                        OnRowDataBound="grvSubjectType_RowDataBound" OnSorting="grvRecord_Sorting" OnRowCommand="grvSubjectType_RowCommand">
                        <Columns>
                            <asp:TemplateField HeaderText="S.No.">
                                <ItemTemplate>
                                    <%# Container.DataItemIndex+1 + "."%>
                                </ItemTemplate>
                                <ItemStyle CssClass="wb-col-action" />
                            </asp:TemplateField>
                            <asp:TemplateField SortExpression="SubjectTypeCode">
                                <HeaderTemplate>
                                    <asp:LinkButton ID="lnk1" runat="server" Text="Subject Type Code" CommandName="Sort"
                                        CommandArgument="SubjectTypeCode"></asp:LinkButton>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblSubjectTypeCode" SkinID="lblSkinGen" Text='<%# HttpUtility.HtmlEncode(Eval("SubjectTypeCode")) %>'
                                        runat="server" />
                                    <asp:HiddenField ID="hdnSubjectTypeCode" runat="server" />
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField SortExpression="SubjectTypeName">
                                <HeaderTemplate>
                                    <asp:LinkButton ID="lnk2" runat="server" Text="Subject Type Name" CommandName="Sort"
                                        CommandArgument="SubjectTypeName"></asp:LinkButton>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblEmployeName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("SubjectTypeName")) %>'></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField SortExpression="OrderNo">
                                <HeaderTemplate>
                                    <asp:LinkButton ID="lnk3" runat="server" Text="Display Order" CommandName="Sort"
                                        CommandArgument="OrderNo"></asp:LinkButton>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblOrderNo" runat="server" SkinID="lblskingen" Text='<%#Eval("OrderNo")%>'></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField SortExpression="StatusName">
                                <HeaderTemplate>
                                    <asp:LinkButton ID="lnk4" runat="server" Text="Status" CommandName="Sort" CommandArgument="StatusName"></asp:LinkButton>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblStatusName" runat="server" SkinID="lblskingen" Text='<%# HttpUtility.HtmlEncode(Eval("StatusName")) %>'></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Move">
                                <ItemTemplate>
                                    <asp:Button ID="btnUp" CssClass="wb-link-btn wb-link-edit" Text="Up" ToolTip="Move up one place"
                                        CommandArgument='<%#Eval("SubjectTypeId")%>' runat="server" CommandName="MoveUp" />
                                    <asp:Button ID="btnDown" CssClass="wb-link-btn wb-link-edit" Text="Down" ToolTip="Move down one place"
                                        CommandArgument='<%#Eval("SubjectTypeId")%>' runat="server" CommandName="MoveDown" />
                                </ItemTemplate>
                                <ItemStyle CssClass="wb-col-action" />
                            </asp:TemplateField>
                            <asp:TemplateField>
                                <ItemTemplate>
                                    <asp:Button ID="btnEdit" CssClass="wb-link-btn wb-link-edit" Text="Edit" ToolTip="Edit"
                                        CommandArgument='<%#Eval("SubjectTypeId")%>' runat="server" CommandName="EditRec" />
                                </ItemTemplate>
                                <ItemStyle CssClass="wb-col-action" />
                            </asp:TemplateField>
                            <asp:TemplateField>
                                <ItemTemplate>
                                    <asp:Button ID="btnDelete" CssClass="wb-link-btn wb-link-delete" Text="Delete" ToolTip="Delete"
                                        CommandArgument='<%#Eval("SubjectTypeId")%>' runat="server" CommandName="DeleteRec" />
                                </ItemTemplate>
                                <ItemStyle CssClass="wb-col-action" />
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="divNoRecord">
                                <%#Session["NoRecord"].ToString()%>
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
                <p class="wb-help">
                    Up and Down move a subject type one place in the Display Order, which is also the order
                    of the Subject Type drop-down lists. A new subject type goes to the end of the list.
                    Click a column heading to sort; Up and Down are greyed out while the list is sorted
                    by another heading: click the Display Order heading to use them again.
                    Delete asks for confirmation; a subject type that is in use cannot be deleted.
                    Its Delete is greyed out; hold the pointer on it to see why.</p>
            </div>
        </asp:Panel>
        <asp:Panel ID="pnlEditSubjectType" runat="server">
            <div class="wb-card">
                <div class="wb-card-header">
                    Subject type details</div>
                <div class="wb-card-body">
                    <div class="wb-row">
                        <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtSubjectTypeCode">
                            Subject Type Code</label>
                        <div class="wb-field">
                            <asp:TextBox ID="txtSubjectTypeCode" runat="server" MaxLength="6" ReadOnly="true"></asp:TextBox>
                            <asp:HiddenField ID="hdnSubjectTypeId" runat="server" />
                        </div>
                    </div>
                    <div class="wb-row">
                        <label class="wb-label" for="ctl00_ContentPlaceHolder1_txtSubjectTypeName">
                            Subject Type Name <span class="wb-req">*</span></label>
                        <div class="wb-field">
                            <asp:TextBox ID="txtSubjectTypeName" runat="server"></asp:TextBox>
                        </div>
                    </div>
                    <div class="wb-row">
                        <label class="wb-label" for="ctl00_ContentPlaceHolder1_ddlStatus">
                            Status</label>
                        <div class="wb-field">
                            <asp:DropDownList ID="ddlStatus" runat="server">
                            </asp:DropDownList>
                        </div>
                    </div>
                    <p class="wb-help">
                        The Display Order is not typed here. A new subject type goes to the end of the list;
                        use Up and Down in the list to move it.</p>
                    <div class="wb-actions">
                        <asp:Button ID="btnSave" runat="server" CssClass="wb-btn" Text="Save" OnClick="btnSave_Click" />
                        <asp:Button ID="btnCancel" runat="server" CssClass="wb-btn wb-btn-secondary" Text="Cancel"
                            OnClick="btnCancel_Click" />
                    </div>
                </div>
            </div>
        </asp:Panel>
    </div>
</asp:Content>
