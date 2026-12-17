using System;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;
using System.Web.UI.HtmlControls;
using BMMS.Controls;
using BMMSBAL;

namespace BMMS.DashBoard
{
    public partial class DashBoard : System.Web.UI.Page
    {
        private string className = "DashBoard";

        // The approval or rejection is saved before the mail goes out (step M3); the mail error itself is in the error log.
        // Step SX10 (W2, owner D1): no word of the error log; a saved change whose mail failed ends "tell your Admin"
        // without "Try again" (a new try would not send the mail again)
        private const string ApprovedMailNotSentMessage = "The item was approved, but the mail could not be sent.";   // the note, then ErrorEnding.TellAdmin, follow
        private const string RejectedMailNotSentMessage = "The item was rejected, but the mail could not be sent. If it happens again, tell your Admin.";

        // Step SX3 (A24): a Manager's approval saved and mailed, but no Controller has a valid address (the note follows)
        private const string ApprovedNoControllerMailMessage = "The item was approved.";

        // After the meeting date an agenda item can no longer be approved or rejected, for every role (step M6a)
        private const string MeetingDatePassedMessage = "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized.";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.InitSetup(className);

            // Step UN6c2a: the blocks that follow the Committee and Department filters are loaded again when one changes
            MeetingSummary1.FiltersChanged += MeetingSummary1_FiltersChanged;

            if (!IsPostBack)
            {
                LoadApprovals();
                LoadAlertGRV();
                LoadActionItemGRV();
                pnlAgenda.Visible = false;
                pnlActionItemDetails.Visible = false;
            }
        }
        #endregion

        #region LoadAlertGRV
        // Step UN6c1: the Alerts card from spr_GetDashboardAlerts (step 43). The procedure reads the role from the
        // acting user id and lists by its one rule (an Admin gets no functional alerts); the page sends the acting
        // user id, the mode chosen with the three links and the page number, and the procedure checks both. Only
        // the page shown is read; nothing is kept in ViewState but the mode and the page number.
        private const string AlertsFailedMessage = "The alerts could not be loaded. Reload the page to try again.";
        private const string AlertsBusyMessage = "The server is busy and the alerts could not be loaded. Wait a moment, then reload the page.";
        private const string AlertsInactiveMessage = "The alerts are not available: your account is not active. Sign in again.";
        private const string AlertNotInListMessage = "This item no longer exists.";   // step PS1 (was "This alert is not in your list.")
        private const string AlertNotRemovedMessage = "The alert could not be removed from your list. Try again.";
        private const string AlertRemovedMessage = "Removed from your list.";   // step SX2 (D1)

        // R recent (the default), U unread, A all
        private string AlertMode
        {
            get
            {
                string mode = Convert.ToString(ViewState["AlertMode"]);
                return mode == "U" || mode == "A" ? mode : "R";
            }
            set { ViewState["AlertMode"] = value; }
        }

        private int AlertPage
        {
            get
            {
                object page = ViewState["AlertPage"];
                return page is int && (int)page > 0 ? (int)page : 1;
            }
            set { ViewState["AlertPage"] = value; }
        }

        private void LoadAlertGRV()
        {
            int UserId;
            string RoleName;
            if (!HasSessionUser(out UserId, out RoleName))
                return;

            MarkCurrent(lnkRecent, AlertMode == "R");
            MarkCurrent(lnkUnread, AlertMode == "U");
            MarkCurrent(lnkAll, AlertMode == "A");

            try
            {
                int reason, totalRows, unreadCount, pageShown;
                DataTable dtAlert = AlertMgr.GetDashboardAlerts(UserId, AlertMode, AlertPage, out reason, out totalRows, out unreadCount, out pageShown);

                if (reason != 0)
                {
                    ShowAlertsMessage(reason == 8 ? AlertsInactiveMessage : AlertsFailedMessage);
                    MeetingSummary1.SetUnreadAlerts(null);
                }
                else
                {
                    // Step UN6c2b: the Unread alerts card shows the unread count of this list's rule (not filtered)
                    MeetingSummary1.SetUnreadAlerts(unreadCount);
                    AlertPage = pageShown;
                    pAlertsMessage.Visible = false;
                    grvAlert.Visible = true;
                    grvAlert.VirtualItemCount = totalRows;
                    grvAlert.PageIndex = pageShown - 1;
                    grvAlert.DataSource = dtAlert;
                    grvAlert.DataBind();
                }
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "LoadAlertGRV", ex.ToString());
                ShowAlertsMessage(Common.IsServerBusy(ex) ? AlertsBusyMessage : AlertsFailedMessage);
                MeetingSummary1.SetUnreadAlerts(null);
            }

            // Every action of the page that can change the count reloads this list (Approve, Reject, Remove from my
            // list, the three links): the header count follows, without a page reload
            if (IsPostBack)
                RefreshHeaderCount();
        }

        // The link of the list that is shown: the class (bold in the card, bmms-workbench.css) and aria-current
        private static void MarkCurrent(LinkButton link, bool current)
        {
            link.CssClass = current ? "bmms-filter-current" : "";
            if (current)
                link.Attributes["aria-current"] = "true";
            else
                link.Attributes.Remove("aria-current");
        }

        // A failed load: the message instead of the list and its pager
        private void ShowAlertsMessage(string message)
        {
            pAlertsMessage.InnerText = message;
            pAlertsMessage.Visible = true;
            grvAlert.Visible = false;
        }

        // "Alerts (n)" in the header (Main.Master), which UpdatePanel1 does not redraw
        private void RefreshHeaderCount()
        {
            BMMS.MasterPage.Main master = Master as BMMS.MasterPage.Main;
            if (master != null)
                master.RefreshAlertCount();
        }
        #endregion

        #region My approvals (step UN6c2a)
        // The panel from spr_GetDashboardApprovals (step 44). The procedure decides from the acting user id (the role
        // is read from the database): a Controller gets the items at AMA, a Manager the items routed to him at AC,
        // of meetings whose agenda is open and whose date has not passed by the database server's date; every other
        // role and the system account are refused and the panel is hidden from that answer. The page sends the
        // filters chosen at the top and the page number; the procedure checks them.
        private const string ApprovalsFailedMessage = "The approvals could not be loaded. Reload the page to try again.";
        private const string ApprovalsBusyMessage = "The server is busy and the approvals could not be loaded. Wait a moment, then reload the page.";
        private const string ApprovalsInactiveMessage = "The approvals are not available: your account is not active. Sign in again.";
        // Step UN6c2b: followed by MeetingSummary1.ChoiceHint ("or All my departments" only where that drop-down is shown)
        private const string ApprovalsFilterMessage = "The approvals cannot be shown for this choice.";
        private const string ApprovalCheckFailedMessage = "The item could not be checked, so nothing was changed. Try again.";
        private const string ApprovalStateUnknownMessage = "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again.";

        private int ApprovalPage
        {
            get
            {
                object page = ViewState["ApprovalPage"];
                return page is int && (int)page > 0 ? (int)page : 1;
            }
            set { ViewState["ApprovalPage"] = value; }
        }

        // True once the server has answered that this person has the panel (kept so that a refused filter shows a
        // message in the panel instead of hiding it)
        private bool HasApprovalsPanel
        {
            get { return ViewState["HasApprovalsPanel"] is bool && (bool)ViewState["HasApprovalsPanel"]; }
            set { ViewState["HasApprovalsPanel"] = value; }
        }

        private void LoadApprovals()
        {
            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            try
            {
                int reason, totalRows, pageShown;
                DataTable dtApprovals = AgendaMgr.GetDashboardApprovals(UserId, MeetingSummary1.CommitteeId, MeetingSummary1.DepartmentId,
                    ApprovalPage, out reason, out totalRows, out pageShown);

                if (reason == 0)
                {
                    HasApprovalsPanel = true;
                    ApprovalPage = pageShown;
                    cardApprovals.Visible = true;
                    pApprovalsMessage.Visible = false;
                    // Step UN6c2b: the literal keeps its text in ViewState, so the heading keeps its count through
                    // the postbacks that do not reload this panel (the Alerts and Action Items links, opening and
                    // closing an alert or an item); before, it lost the count there
                    litApprovalCount.Text = " (" + totalRows + ")";
                    spanApprovalCountUnknown.Visible = false;
                    grvApprovals.Visible = true;
                    grvApprovals.VirtualItemCount = totalRows;
                    grvApprovals.PageIndex = pageShown - 1;
                    grvApprovals.DataSource = dtApprovals;
                    grvApprovals.DataBind();
                }
                else if (reason == 8)
                    ShowApprovalsMessage(ApprovalsInactiveMessage);
                else if (reason == 4 && HasApprovalsPanel)
                    ShowApprovalsMessage(ApprovalsFilterMessage + MeetingSummary1.ChoiceHint);   // the role has the panel: the choice was refused
                else
                    cardApprovals.Visible = false;   // no panel for this role (Reason 4) or the system account (12)
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "LoadApprovals", ex.ToString());
                ShowApprovalsMessage(Common.IsServerBusy(ex) ? ApprovalsBusyMessage : ApprovalsFailedMessage);
            }
        }

        // A failed load: the message instead of the list; a dash instead of the count (never a misleading number)
        private void ShowApprovalsMessage(string message)
        {
            cardApprovals.Visible = true;
            // Owner, 2026-11-14: never an empty heading; the dash of the summary cards, with "count not available"
            // for a screen reader (never a number that might mislead)
            litApprovalCount.Text = " (\u2013)";
            spanApprovalCountUnknown.Visible = true;
            pApprovalsMessage.InnerText = message;
            pApprovalsMessage.Visible = true;
            grvApprovals.Visible = false;
        }

        protected void OnPagingApprovals(object sender, GridViewPageEventArgs e)
        {
            ApprovalPage = e.NewPageIndex + 1;
            LoadApprovals();
        }

        // A filter at the top changed: the panel from its first page; step UN6c2b: the Action Items card follows both
        // filters too, from its first page
        private void MeetingSummary1_FiltersChanged(object sender, EventArgs e)
        {
            ApprovalPage = 1;
            LoadApprovals();
            grvActionItem.PageIndex = 0;
            LoadActionItemGRV();
        }

        // A row of the panel: the Agenda Alert panel of the item, as an alert of the item opens it. The person's own
        // alert of the item, when he has one, is marked read (spr_UpdateAlertByUserId marks the acting user's row
        // only), and the Alerts card and the header count follow.
        protected void lnkApproval_Click(object sender, EventArgs e)
        {
            MsgHide();

            pnlAgenda.Visible = false;
            pnlMeeting.Visible = false;
            pnlCommittee.Visible = false;

            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            hdnAlertUserId.Value = "0";   // opened from the panel, not from an alert row: nothing to remove from a list

            GridViewRow row = (GridViewRow)((LinkButton)sender).NamingContainer;
            Label lblAgendaId = (Label)row.FindControl("lblApprovalAgendaId");
            Label lblAlertId = (Label)row.FindControl("lblApprovalAlertId");

            // Step SX2 (D3): one message, written once at the end (the refusal of the alert read before the
            // not-found text), instead of the not-found text overwritten by the refusal in the same box
            bool found = false;
            int AgendaId;
            if (int.TryParse(lblAgendaId.Text.Trim(), out AgendaId) && BindAgendaDetails(AgendaId))
            {
                pnlAgenda.Visible = true;
                found = true;
            }
            else
                ShowItemGone(false);

            string refusal = null;
            int AlertId;
            if (int.TryParse(lblAlertId.Text.Trim(), out AlertId) && AlertId > 0)
            {
                try
                {
                    // Step PS1: Reason 4 (no row of this alert for the session user) is normal here, as the item can
                    // wait for him without an alert row of his own: nothing is shown. Reason 8 or 38: the refusal text.
                    MeetingChangeResult readResult = AlertMgr.UpdateAlertByUserId(Common.SessionUserId(), AlertId);
                    if (readResult.Result != 1 && readResult.Reason != MeetingChangeReason.NotFound)
                        refusal = readResult.RefusalMessage();
                }
                finally
                {
                    LoadAlertGRV();
                }
            }

            if (refusal != null)
                MsgDisplay(refusal, MessageKind.Warning);
            else if (!found)
                MsgDisplay(ItemGoneMessage, MessageKind.Warning);

            LoadApprovals();
        }

        // What the acting user may do with the item, from the server (spr_GetAgendaApprovalState, step 44): the buttons
        // of the Agenda Alert panel and the check before Approve and Reject use this answer, never a rule of the page.
        // DateOpen is the database server's view of the meeting date (step M6a; before step UN6c2a the page compared
        // the date with the web server's date). False when the answer could not be read: then nothing may be decided.
        private bool TryGetApprovalState(int UserId, int AgendaId, out bool canApprove, out bool canReject, out bool agendaOpen, out bool dateOpen)
        {
            canApprove = false;
            canReject = false;
            agendaOpen = false;
            dateOpen = false;
            try
            {
                return AgendaMgr.GetAgendaApprovalState(UserId, AgendaId, out canApprove, out canReject, out agendaOpen, out dateOpen) == 0;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "TryGetApprovalState", ex.ToString());
                canApprove = false;
                canReject = false;
                return false;
            }
        }
        #endregion

        #region LoadActionItemGRV
        // Step UN6c1: the card from spr_GetDashboardActionItems (step 43). The procedure decides the rows from the
        // acting user id and the role it reads from the database: a Controller and Management get every item that is
        // not confirmed, a Manager and a User those of their departments with finalised or confirmed minutes, each
        // with the person's own read state and IsOverdue. For a role without the card (Executive, Admin) it
        // answers Reason 4 and the card is hidden. A failed load shows a message instead of the list.
        private const string ActionItemNotSavedMessage = "You cannot change this action item: your role can only read it, or it is not an item of your department. Nothing was saved.";
        // Step SX7 (R4, database step 71): one text per refusal of spr_OpenDashboardActionItem and spr_SaveDashboardActionText
        private const string ActionItemOutOfScopeOpenMessage = "This action item is not in your list: it is not an item of your departments, or its minutes are not finalized. Nothing was changed.";   // open, Reason 42
        private const string ActionItemNoRoleOpenMessage = "Your role has no action items.";   // open, Reason 38
        private const string ActionItemGoneSaveMessage = "This action item no longer exists. Nothing was saved.";   // save, Reason 4
        private const string ActionItemOutOfScopeSaveMessage = "You cannot change this action item: it is not an item of your departments, or its minutes are not finalized. Nothing was saved.";   // save, Reason 42
        private const string ActionItemReadOnlySaveMessage = "You can read this action item. Your role cannot change it. Nothing was saved.";   // save, Reason 38
        private const string ActionItemInactiveMessage = "Your account is not active. Nothing was saved. Sign in again.";
        private const string ActionItemSaveFailedMessage = "The action text could not be saved. Nothing was saved. Try again.";
        private const string ActionItemSaveBusyMessage = "The server is busy and the action text could not be saved. Nothing was saved. Wait a moment, then try again.";
        private const string ActionItemSavedMessage = "The action text was saved.";   // step UN6d
        private const string ActionItemReadOnlyMessage = "You can read this action item. Your role cannot change it.";   // step UN6d
        // Step FU2a (step 48): a confirmed followup is final for every role. The line of a confirmed item opened from
        // the card (a stale row, or a panel opened before the confirm), and the message of a Submit refused for it
        // (spr_SaveDashboardActionText, Reason 26)
        private const string ActionItemConfirmedLine = "This followup is confirmed and can no longer be changed.";
        private const string ActionItemConfirmedNotSavedMessage = "This followup is confirmed and can no longer be changed. Nothing was saved.";
        private const string ActionItemsFailedMessage = "The action items could not be loaded. Reload the page to try again.";
        private const string ActionItemsBusyMessage = "The server is busy and the action items could not be loaded. Wait a moment, then reload the page.";
        private const string ActionItemsInactiveMessage = "The action items are not available: your account is not active. Sign in again.";
        // Step UN6c2b: followed by MeetingSummary1.ChoiceHint ("or All my departments" only where that drop-down is shown)
        private const string ActionItemsFilterMessage = "The action items cannot be shown for this choice.";

        // Step UN6c2b: true once the server has answered that this person has the card (kept so that a refused filter
        // shows a message in the card instead of hiding it), as HasApprovalsPanel
        private bool HasActionItemsCard
        {
            get { return ViewState["HasActionItemsCard"] is bool && (bool)ViewState["HasActionItemsCard"]; }
            set { ViewState["HasActionItemsCard"] = value; }
        }

        // A all (Show All, the default), R read, U unread. The link chosen stays chosen until another is clicked:
        // every load and every page of the list uses this mode, and the mark on the links is set from it in
        // LoadActionItemGRV only (owner's test of UN6c1: after opening an item the mark said Unread and the list
        // showed everything).
        private string ActionMode
        {
            get
            {
                string mode = Convert.ToString(ViewState["ActionMode"]);
                return mode == "R" || mode == "U" ? mode : "A";
            }
            set { ViewState["ActionMode"] = value; }
        }

        private void LoadActionItemGRV()
        {
            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            MarkCurrent(lnkActShowall, ActionMode == "A");
            MarkCurrent(lnkActRead, ActionMode == "R");
            MarkCurrent(lnkActUnRead, ActionMode == "U");

            try
            {
                // Step UN6c2b: the Committee and Department filters at the top; the procedure checks them again
                int reason;
                DataTable dtActionItem = ActionItemMgr.GetDashboardActionItems(UserId, MeetingSummary1.CommitteeId, MeetingSummary1.DepartmentId, out reason);

                if (reason == 4 && HasActionItemsCard)
                {
                    // The role has the card: the choice of the filters was refused
                    cardActionItems.Visible = true;
                    ShowActionItemsMessage(ActionItemsFilterMessage + MeetingSummary1.ChoiceHint);
                    return;
                }

                if (reason == 4)
                {
                    // The server's answer, not the role in the session: this role has no Action Items card
                    cardActionItems.Visible = false;
                    return;
                }

                cardActionItems.Visible = true;
                if (reason == 0)
                    HasActionItemsCard = true;

                if (reason != 0)
                {
                    ShowActionItemsMessage(reason == 8 ? ActionItemsInactiveMessage : ActionItemsFailedMessage);
                    return;
                }

                pActionItemsMessage.Visible = false;
                grvActionItem.Visible = true;
                // Step UN6e: the list is not kept in ViewState; paging and the three links read it again (OnPagingAction)
                BindActionItemGRV(dtActionItem);
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "LoadActionItemGRV", ex.ToString());
                cardActionItems.Visible = true;
                ShowActionItemsMessage(Common.IsServerBusy(ex) ? ActionItemsBusyMessage : ActionItemsFailedMessage);
            }
        }

        private void ShowActionItemsMessage(string message)
        {
            pActionItemsMessage.InnerText = message;
            pActionItemsMessage.Visible = true;
            grvActionItem.Visible = false;
        }
        #endregion

        #region BindActionItemGRV
        // Binds the rows of the mode chosen (ActionMode) from the whole list
        private void BindActionItemGRV(DataTable dtActionItem)
        {
            if (dtActionItem != null && ActionMode != "A")
            {
                DataView dv = new DataView(dtActionItem);
                dv.RowFilter = ActionMode == "R" ? "ReadStatus = 1" : "ReadStatus = 0";
                dtActionItem = dv.ToTable("dtActionItem");
            }

            // A page that no longer exists (the last row of the last page left the list): the last page there is
            int rows = dtActionItem == null ? 0 : dtActionItem.Rows.Count;
            int lastPage = rows == 0 ? 0 : (rows - 1) / grvActionItem.PageSize;
            if (grvActionItem.PageIndex > lastPage)
                grvActionItem.PageIndex = lastPage;

            grvActionItem.DataSource = dtActionItem;
            grvActionItem.DataBind();
        }
        #endregion

        #region AlertMode_Click
        // Step UN6c1: Recent, Unread, All (the CommandArgument R, U, A); the list starts at its first page again
        protected void AlertMode_Click(object sender, EventArgs e)
        {
            AlertMode = ((LinkButton)sender).CommandArgument;
            AlertPage = 1;
            LoadAlertGRV();
        }
        #endregion

        #region Action Items: Show All, Read, Unread
        protected void lnkActShowall_Click(object sender, EventArgs e)
        {
            ChooseActionMode("A");
        }

        protected void lnkActRead_Click(object sender, EventArgs e)
        {
            ChooseActionMode("R");
        }

        protected void lnkActUnRead_Click(object sender, EventArgs e)
        {
            ChooseActionMode("U");
        }

        // The list of the link clicked, from its first page
        private void ChooseActionMode(string mode)
        {
            ActionMode = mode;
            grvActionItem.PageIndex = 0;
            LoadActionItemGRV();
        }
        #endregion

        #region lnkSource_Click
        // Step F1: an alert whose item is gone or whose id is unusable (SourceTypeId NULL) shows a short warning
        // instead of an error page; the alert is still marked as read when its own id is valid. A session
        // without a usable user id is treated as expired, as Common.InitSetup does.
        protected void lnkSource_Click(object sender, EventArgs e)
        {
            MsgHide();

            pnlAgenda.Visible = false;
            pnlMeeting.Visible = false;
            pnlCommittee.Visible = false;

            int UserId;
            if (Session["UserId"] == null || !int.TryParse(Session["UserId"].ToString(), out UserId))
            {
                Response.Redirect("~/", true);
                return;
            }

            hdnAlertUserId.Value = "0";

            LinkButton link = (LinkButton)sender;
            GridViewRow gv = (GridViewRow)(link.Parent.Parent);
            LinkButton lnkSource = (LinkButton)gv.FindControl("lnkSource");
            Label lblSourceType = (Label)gv.FindControl("lblSourceType");
            Label lblSourceTypeId = (Label)gv.FindControl("lblSourceTypeId");
            Label lblAlertUserId = (Label)gv.FindControl("lblAlertUserId");
            Label lblAlert = (Label)gv.FindControl("lblAlert");
            Label lblHandled = (Label)gv.FindControl("lblHandled");
            gv.CssClass = lblHandled != null && lblHandled.Visible ? "contentTabletd bmms-row-read bmms-row-handled" : "contentTabletd bmms-row-read";

            hdnAlertUserId.Value = lblAlertUserId.Text.Trim();

            int SourceTypeId;
            bool hasSourceId = int.TryParse(lblSourceTypeId.Text.Trim(), out SourceTypeId);
            bool found = true;

            if (lblSourceType.Text.Equals("Meeting"))
            {
                found = hasSourceId && BindMeetingDetails(SourceTypeId);
                if (found)
                {
                    pnlMeeting.Visible = true;
                    MpCommittee.Show();
                }
            }
            if (lblSourceType.Text.Equals("Committee"))
            {
                found = hasSourceId && BindCommitteeDetails(SourceTypeId);
                if (found)
                {
                    pnlCommittee.Visible = true;
                    MpCommittee.Show();
                }
            }

            if (lblSourceType.Text.Equals("Agenda"))
            {
                found = hasSourceId && BindAgendaDetails(SourceTypeId);
                if (found)
                {
                    pnlAgenda.Visible = true;

                    // Step UD1b: opened from a row marked as handled: the same line in the panel (the panel is read-only,
                    // as for anyone who may not decide the item). The label holds encoded text; the message is set as text.
                    if (lblHandled != null && lblHandled.Visible)
                    {
                        string handled = HttpUtility.HtmlDecode(lblHandled.Text);
                        ShowAgendaPanelMessage(pAgendaPanelMessage.Visible && pAgendaPanelMessage.InnerText.Length > 0
                            ? pAgendaPanelMessage.InnerText + " " + handled : handled);
                    }
                }
            }

            // The procedure marks the row of this alert that belongs to the session's user id, no other. Step PS1:
            // no row of the session user (Reason 4) shows nothing, as from the approvals panel; Reason 8 or 38: the
            // refusal text. Step SX2 (D3): one message, written once below: the refusal first, else "This item no
            // longer exists." when the item is not found (before, the not-found text was overwritten in the same box)
            string refusal = null;
            int AlertId;
            if (int.TryParse(lblAlert.Text.Trim(), out AlertId))
            {
                try
                {
                    MeetingChangeResult readResult = AlertMgr.UpdateAlertByUserId(Common.SessionUserId(), AlertId);
                    if (readResult.Result != 1 && readResult.Reason != MeetingChangeReason.NotFound)
                        refusal = readResult.RefusalMessage();
                }
                finally
                {
                    // Step UN6c1: the alert is read now. The list is read again in the mode chosen (under Unread
                    // the alert leaves the list; its panel stays open), and with it the header count
                    // (LoadAlertGRV), also when the mark could not be written.
                    LoadAlertGRV();
                }
            }

            if (refusal != null)
                MsgDisplay(refusal, MessageKind.Warning);
            else if (!found)
                MsgDisplay(ItemGoneMessage, MessageKind.Warning);
        }

        #endregion

        #region lnkActionItem_Click
        // Step F2: an action item whose id is unusable or that no longer exists shows a short warning instead of
        // an error page.
        // Step UN6c1: the item is opened through spr_OpenDashboardActionItem (step 43), which allows only an item
        // the acting user sees in the card, marks the person's own read row (creating it when the person has
        // none) and returns the item; an item outside the person's scope gets the same warning and nothing is
        // written.
        protected void lnkActionItem_Click(object sender, EventArgs e)
        {
            MsgHide();

            pnlActionItemDetails.Visible = false;

            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            // Step UN6d: Submit and Cancel only for the roles that may save the action text (Controller, Manager, User);
            // every other role (in practice Management: Executive and Admin have no card) sees Close only and the
            // line that it can only read. The buttons follow the session role; the server decides every save
            // (spr_SaveDashboardActionText, step 43).
            // Step FU2a: and the item. A confirmed item (step 48 returns it when it is in the person's scope) opens
            // read-only for every role (SetActionItemPanelMode, after the item is read).
            bool canSave = CanSaveActionText(RoleCode);

            LinkButton link = (LinkButton)sender;
            GridViewRow gv = (GridViewRow)(link.Parent.Parent);
            Label lblActionItemId = (Label)gv.FindControl("lblActionItemId");
            gv.CssClass = "contentTabletd bmms-row-read";

            int ActionItemId;
            if (int.TryParse(lblActionItemId.Text.Trim(), out ActionItemId))
            {
                try
                {
                    int reason;
                    DataTable dtOpened = ActionItemMgr.OpenDashboardActionItem(UserId, ActionItemId, out reason);
                    if (reason == 8)
                    {
                        pnlActionItemDetails.Visible = false;
                        MsgDisplay(ActionItemsInactiveMessage);
                    }
                    else if (reason == 0 && BindActionItemDetails(dtOpened))
                    {
                        // Step FU2a (R18): a confirmed item is read-only for every role, with its line
                        SetActionItemPanelMode(canSave, FollowupStatusText.IsSet(dtOpened.Rows[0]["IsConfirmed"]), null);
                        pnlActionItemDetails.Visible = true;
                    }
                    // Step SX7 (R4, database step 71): one text per refusal. 42 = the item exists but is outside the
                    // person's scope; 38 = a role without the card; 4 (and anything else) = the item no longer exists
                    else if (reason == 42)
                    {
                        ShowItemGone(false);   // the panels closed, as for an item that is gone; the message is this one
                        MsgDisplay(ActionItemOutOfScopeOpenMessage);
                    }
                    else if (reason == 38)
                    {
                        ShowItemGone(false);
                        MsgDisplay(ActionItemNoRoleOpenMessage);
                    }
                    else
                        ShowItemGone();
                }
                finally
                {
                    // The list again in the mode chosen, also when the item could not be opened
                    LoadActionItemGRV();
                }
            }
            else
            {
                ShowItemGone();
                LoadActionItemGRV();
            }
        }
        #endregion

        #region BindActionItemDetails
        // The row that spr_OpenDashboardActionItem returned (step UN6c1)
        private bool BindActionItemDetails(DataTable dtActionItem)
        {
            if (dtActionItem == null || dtActionItem.Rows.Count == 0)
                return false;

            txtAgendaNumber.Text = dtActionItem.Rows[0]["AgendaNo"].ToString();
            hdnActionItemId.Value = dtActionItem.Rows[0]["ActionItemId"].ToString();
            txtSubjectNumber.Text = AgendaMgr.SubjectNoText(dtActionItem.Rows[0]["SubjectNo"]);   // step SX3 (A1): an old 0 shows blank
            txtActionDepartment.Text = dtActionItem.Rows[0]["DepartmentName"].ToString();
            txtDecisionType.Text = dtActionItem.Rows[0]["DecisionTypeName"].ToString();
            //txtDueDate.Text = Convert.ToDateTime(dtActionItem.Rows[0]["DueDate"].ToString()).ToString("dd-MMM-yyyy"); ;
            ftxtActualResolution.Text = HtmlCleaner.Clean(dtActionItem.Rows[0]["ActualResolution"].ToString());
            ftxtActionText.Text = HtmlCleaner.Clean(dtActionItem.Rows[0]["ActionText"].ToString());
            ShowActionItemStatus(ActionItemStatusCaption(dtActionItem.Rows[0]));   // step FU2a (R17)

            return true;
        }
        #endregion

        #region Action item status (step FU2a)
        // The roles whose panel has an editable action text (step UN6d); the server decides every save
        private static bool CanSaveActionText(string RoleCode)
        {
            return RoleCode == "controller" || RoleCode == "manager" || RoleCode == "user";
        }

        // R18: the panel's editor and buttons. Editable only for a role that may save AND an item that is not
        // confirmed: then Submit and Cancel. Otherwise the editor is read-only and only Close is shown, with one line:
        // the message given (the Reason 26 refusal), else for a confirmed item that it is final (for every role, in
        // place of the line of a role that only reads), else for a role that only reads that it can only read.
        private void SetActionItemPanelMode(bool canSave, bool confirmed, string message)
        {
            bool editable = canSave && !confirmed;
            ftxtActualResolution.ReadOnly = true;
            ftxtActionText.ReadOnly = !editable;
            btnActionItemApprove.Visible = editable;
            btnActionItemCancel.Visible = editable;
            btnActionItemClose.Visible = !editable;

            if (!string.IsNullOrEmpty(message))
                ShowActionItemPanelMessage(message);
            else if (confirmed)
                ShowActionItemPanelMessage(ActionItemConfirmedLine);
            else if (!canSave)
                ShowActionItemPanelMessage(ActionItemReadOnlyMessage);
            else
                HideActionItemPanelMessage();
        }

        // R17: the status line under the action text, the texts of the Followup page (FollowupStatusText): who
        // confirmed or reopened the item, when, and the reason. Read only when the seven status columns of step 48
        // are there (a database where step 43 or 45 was re-run has none: no line, and no error).
        private static readonly string[] StatusColumns = { "StatusAction", "StatusReason", "StatusOn", "StatusByName", "StatusByLogin", "StatusByActive" };

        private static string ActionItemStatusCaption(DataRow Item)
        {
            foreach (string column in StatusColumns)
            {
                if (!Item.Table.Columns.Contains(column))
                    return string.Empty;
            }

            return FollowupStatusText.Caption(FollowupStatusText.IsSet(Item["IsConfirmed"]), Item["StatusAction"], Item["StatusReason"],
                Item["StatusOn"], Item["StatusByName"], Item["StatusByLogin"], Item["StatusByActive"]);
        }

        // Plain text (InnerText encodes it); a 500-character reason wraps (wb-dash-status-line)
        private void ShowActionItemStatus(string caption)
        {
            pActionItemStatus.InnerText = caption ?? string.Empty;
            pActionItemStatus.Visible = !string.IsNullOrEmpty(caption);
        }

        // R19: the word "Reopened" in the Due date column, when the row has IsReopened 1 (step 48; none without it)
        protected static bool IsReopened(object dataItem)
        {
            DataRowView row = dataItem as DataRowView;
            if (row == null || !row.Row.Table.Columns.Contains("IsReopened"))
                return false;
            return FollowupStatusText.IsSet(row["IsReopened"]);
        }

        // R16: a Submit refused with Reason 26 (the item was confirmed meanwhile). The panel stays open, read-only, with
        // the message; the item is read again (spr_OpenDashboardActionItem, which returns a confirmed item of the
        // person's scope) so the editor shows the saved text and the status line who confirmed it. When that read
        // fails the panel stays open read-only with the message and no status line (the text typed stays in view).
        private void ShowConfirmedAfterSave(int UserId, string RoleCode, int ActionItemId)
        {
            bool bound = false;
            try
            {
                int reason;
                DataTable dtOpened = ActionItemMgr.OpenDashboardActionItem(UserId, ActionItemId, out reason);
                bound = reason == 0 && BindActionItemDetails(dtOpened);
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "ShowConfirmedAfterSave", ex.ToString());
            }

            if (!bound)
                ShowActionItemStatus(null);

            SetActionItemPanelMode(CanSaveActionText(RoleCode), true, ActionItemConfirmedNotSavedMessage);
            pnlActionItemDetails.Visible = true;
        }
        #endregion

        #region grvAlert_RowDataBound
        protected void grvAlert_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                string read = Convert.ToString(DataBinder.Eval(e.Row.DataItem, "ReadStatus"));
                if (HandledCaption(e.Row.DataItem).Length > 0)
                {
                    // Step UD1b: a row marked as handled is greyed; its line says why (not by colour alone)
                    e.Row.CssClass = "contentTabletd bmms-row-read bmms-row-handled";
                }
                else if (read.Equals("1"))
                {
                    e.Row.CssClass = "contentTabletd bmms-row-read";
                }
                else
                {
                    e.Row.Font.Bold = true;
                    e.Row.CssClass = "contentTabletd bmms-row-unread";
                }
            }
        }
        #endregion

        #region grvActionItem_RowDataBound
        protected void grvActionItem_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                string read = Convert.ToString(DataBinder.Eval(e.Row.DataItem, "ReadStatus"));
                if (read.Equals("1"))
                {
                    e.Row.CssClass = "contentTabletd bmms-row-read";
                }
                else
                {
                    e.Row.Font.Bold = true;
                    e.Row.CssClass = "contentTabletd bmms-row-unread";
                }
            }
        }
        #endregion

        #region BindCommitteeDetails
        private bool BindCommitteeDetails(int CommitteeId)
        {
            CommitteeBAL myCommittee = new CommitteeBAL();
            try
            {
                myCommittee = CommitteeMgr.GetCommitteeByCommitteeId(CommitteeId);
            }
            catch (IndexOutOfRangeException)
            {
                // CommitteeDB reads Rows[0] without a check: no row means the committee no longer exists (step F1)
                return false;
            }

            hdnCommitteeId.Value = myCommittee.CommitteeId.ToString();
            txtCommitteeCode.Text = myCommittee.CommitteeCode;
            txtCommitteeName.Text = myCommittee.CommitteeName;
            txtIncorporationDate.Text = myCommittee.IncorporationDate == DateTime.MinValue ? string.Empty : myCommittee.IncorporationDate.ToString("dd-MMM-yyyy");

            return true;
        }
        #endregion

        #region BindMeetingDetails
        private bool BindMeetingDetails(int MeetingId)
        {
            DataTable dtMeeting = new DataTable();
            dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);
            if (dtMeeting == null || dtMeeting.Rows.Count == 0)
                return false;

            hdnMeetingId.Value = dtMeeting.Rows[0]["MeetingId"].ToString();

            txtMeetingNo.Text = dtMeeting.Rows[0]["MeetingNo"].ToString();
            txtCommittee.Text = dtMeeting.Rows[0]["CommitteeName"].ToString();
            txtVenue.Text = dtMeeting.Rows[0]["Venue"].ToString();
            txtMeetingDate.Text = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);
            txtMeetingTime.Text = dtMeeting.Rows[0]["MeetingTime"].ToString();
            txtAgendaSubmissionDate.Text = FormatDate(dtMeeting.Rows[0]["AgendaSubmissionDate"]);

            return true;
        }
        #endregion

        #region BindAgendaDetails
        private bool BindAgendaDetails(int AgendaId)
        {
            pAgendaPanelMessage.Visible = false;   // step UN6c2a: set again below for this item

            DataTable dtAgendaEdit = new DataTable();
            dtAgendaEdit = AgendaMgr.GetAgendaByAgendaId(AgendaId);
            if (dtAgendaEdit == null || dtAgendaEdit.Rows.Count == 0)
                return false;

            // Step F2: int, not Int16 (MeetingId can pass 32767); an agenda item without a usable meeting is treated as gone
            int MeetingId;
            if (!int.TryParse(dtAgendaEdit.Rows[0]["MeetingId"].ToString(), out MeetingId))
                return false;

            txtAgendaNo.Text = dtAgendaEdit.Rows[0]["AgendaNo"].ToString();
            txtSubjectNo.Text = AgendaMgr.SubjectNoText(dtAgendaEdit.Rows[0]["SubjectNo"]);   // step SX3 (A1): an old 0 shows blank
            hdnAgendaId.Value = dtAgendaEdit.Rows[0]["AgendaId"].ToString();
            txtAgendaCommittee.Text = dtAgendaEdit.Rows[0]["CommitteeName"].ToString();
            hdnAgendaCommittee.Value = dtAgendaEdit.Rows[0]["CommitteeId"].ToString();
            txtAgendaMeeting.Text = dtAgendaEdit.Rows[0]["MeetingNo"].ToString();
            hdnAgendaMeeting.Value = dtAgendaEdit.Rows[0]["MeetingId"].ToString();
            txtDateOfMeeting.Text = FormatDate(dtAgendaEdit.Rows[0]["MeetingDate"]);
            txtAgendaDepartment.Text = dtAgendaEdit.Rows[0]["DepartmentName"].ToString();
            txtSubjectType.Text = dtAgendaEdit.Rows[0]["SubjectTypeName"].ToString();
            txtShortText.Text = dtAgendaEdit.Rows[0]["ShortText"].ToString();

            if (dtAgendaEdit.Rows[0]["AgendaType"].ToString() == "Entry")
            {
                ftxtAgendaText.Visible = true;
                aAgendaText.Visible = false;
                ftxtAgendaText.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["AgendaText"].ToString());
            }
            else
            {
                ftxtAgendaText.Visible = false;
                ftxtAgendaText.Text = string.Empty;   // step A3: no text of an earlier item stays in the hidden editor
                aAgendaText.Visible = true;
                aAgendaText.Attributes.Add("href", "../Files/AgendaText/" + Uri.EscapeDataString(dtAgendaEdit.Rows[0]["AgendaTextPath"].ToString()));
            }

            ftxtProposedResolution.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["ProposedResolution"].ToString());

            string[] attFiles = dtAgendaEdit.Rows[0]["FilePath"].ToString().Split(',');
            DataTable dtAttFiles = new DataTable();
            dtAttFiles.Columns.Add("FilePathOrg");
            dtAttFiles.Columns.Add("FilePath");
            dtAttFiles.Columns.Add("DisplayName");

            for (int i = 0; i < attFiles.Length; i++)
            {
                DataRow dr = dtAttFiles.NewRow();
                dr["FilePathOrg"] = attFiles[i].ToString();
                dr["FilePath"] = "../Files/AgendaAttach/" + Uri.EscapeDataString(attFiles[i].ToString());
                dr["DisplayName"] = attFiles[i].ToString();
                dtAttFiles.Rows.Add(dr);
            }

            grvAttachedFiles.DataSource = dtAttFiles;
            grvAttachedFiles.DataBind();

            ftxtManagerComments.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["MgrComments"].ToString());
            ftxtControllerComments.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["ControllerComments"].ToString());
            ShowCommentCaptions(dtAgendaEdit.Rows[0]);   // step UN4

            DataTable dtAgenda = new DataTable();
            dtAgenda = AgendaMgr.CheckAgendaFinalizeByMeetingId(MeetingId);

            // Step C1: whether Approve / Reject are shown, kept here because btnApprove.Visible reads false while
            // pnlAgenda is still hidden (lnkSource_Click shows it only after this method returns)
            bool canDecide = false;

            // Step UN6c2a: may this person approve the item, and is the meeting date still open: asked of the server
            // (the rule of the approval itself), not decided here from the role and the status. Before, every Manager
            // saw Approve on every item at AC and the server refused the ones not routed to him.
            bool mayApprove = false, mayReject = false, stateAgendaOpen = false, stateDateOpen = false;
            bool stateRead = false;
            int stateUserId;
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out stateUserId))
                stateRead = TryGetApprovalState(stateUserId, AgendaId, out mayApprove, out mayReject, out stateAgendaOpen, out stateDateOpen);
            // As My approvals and Waiting for me: only while the agenda is open (a finalised agenda is read-only below too)
            mayApprove = mayApprove && stateAgendaOpen;

            // Step SX2 (D2): the panel is reused from item to item (ToolTip and CssClass are kept in ViewState):
            // no lock marks until the end of this method decides
            SetControllerLock(null);

            if (dtAgenda.Rows.Count <= 0)
            {
                txtShortText.ReadOnly = true;
                ftxtAgendaText.ReadOnly = true;
                ftxtProposedResolution.ReadOnly = true;
                ftxtManagerComments.ReadOnly = true;
                ftxtControllerComments.ReadOnly = true;
                btnApprove.Visible = false;
                btnReject.Visible = false;
                canDecide = false;
                btnDeleteAgendaAlert.Visible = true;
            }
            else
            {

                txtShortText.ReadOnly = true;
                ftxtAgendaText.ReadOnly = true;
                ftxtProposedResolution.ReadOnly = true;
                btnApprove.Visible = false;
                btnReject.Visible = false;
                canDecide = false;
                btnDeleteAgendaAlert.Visible = true;

                switch (Convert.ToString(Session["RoleCode"]))
                {
                    case "controller":
                        txtShortText.ReadOnly = false;
                        ftxtProposedResolution.ReadOnly = false;
                        ftxtManagerComments.ReadOnly = true;
                        ftxtControllerComments.ReadOnly = false;

                        if (mayApprove)   // step UN6c2a: was "the item is at AMA"
                        {
                            btnApprove.Visible = true;
                            btnReject.Visible = true;
                            canDecide = true;
                            btnDeleteAgendaAlert.Visible = false;
                        }

                        break;
                    case "manager":
                        ftxtManagerComments.ReadOnly = true;
                        ftxtControllerComments.ReadOnly = true;
                        if (mayApprove)   // step UN6c2a: was "the item is at AC" (for every Manager)
                        {
                            ftxtManagerComments.ReadOnly = false;
                            btnApprove.Visible = true;
                            btnReject.Visible = true;
                            canDecide = true;
                            btnDeleteAgendaAlert.Visible = false;
                        }

                        break;
                    case "user":
                        ftxtManagerComments.ReadOnly = true;
                        ftxtControllerComments.ReadOnly = true;
                        btnApprove.Visible = false;
                        btnReject.Visible = false;
                        canDecide = false;
                        btnDeleteAgendaAlert.Visible = true;
                        break;
                    default:
                        // Admin, mgmt and executive do not sign off agenda items: view only
                        // (BMMS-Fix-AgendaRouting-Step20.sql refuses them too, Reason 14)
                        ftxtManagerComments.ReadOnly = true;
                        ftxtControllerComments.ReadOnly = true;
                        btnApprove.Visible = false;
                        btnReject.Visible = false;
                        canDecide = false;
                        btnDeleteAgendaAlert.Visible = true;
                        break;

                }

                // The protected system account takes no part in the workflow (BMMS-Fix-SystemAccount-Stage3.sql)
                if (Common.IsSystemAccountSession())
                {
                    btnApprove.Visible = false;
                    btnReject.Visible = false;
                    canDecide = false;
                    btnDeleteAgendaAlert.Visible = true;
                }

                // An item the user could decide, of a meeting whose date has passed: shown read-only with the
                // message (step M6a); Approve and Reject check again
                // Step UN6c2a: the answer could not be read (logged): the item is shown read-only, and the person who
                // could have decided it is told why there are no buttons
                string stateRole = Convert.ToString(Session["RoleCode"]);
                if (!stateRead && (stateRole == "controller" || stateRole == "manager") && !Common.IsSystemAccountSession())
                    ShowAgendaPanelMessage(ApprovalStateUnknownMessage);

                // Step UN6c2a: the date is judged by the server (the database server's date), as the My approvals
                // panel and the Waiting for me column judge it
                if (canDecide && !stateDateOpen)
                {
                    txtShortText.ReadOnly = true;
                    ftxtProposedResolution.ReadOnly = true;
                    ftxtManagerComments.ReadOnly = true;
                    ftxtControllerComments.ReadOnly = true;
                    btnApprove.Visible = false;
                    btnReject.Visible = false;
                    canDecide = false;
                    btnDeleteAgendaAlert.Visible = true;
                    ShowAgendaPanelMessage(MeetingDatePassedMessage);
                }

                // Step C1: a comment is editable only for the role that writes it, and only while Approve / Reject
                // can save it (before, the Controller's comment was editable on every item, with nothing to save it)
                string commentRole = Convert.ToString(Session["RoleCode"]);
                ftxtManagerComments.ReadOnly = !(canDecide && commentRole == "manager");
                ftxtControllerComments.ReadOnly = !(canDecide && commentRole == "controller");
            }

            // Step SX2 (D2): the Controller's boxes (Short Text, Proposed Resolution, Controller's comment) are
            // editable only while Approve / Reject can save them (canDecide: spr_GetAgendaApprovalState CanApprove
            // and AgendaOpen, the meeting date open, not the system account). Otherwise read-only, greyed, with
            // the reason as tooltip. The server rule is unchanged: Approve and Reject check again.
            if (Convert.ToString(Session["RoleCode"]) == "controller" && !canDecide && !Common.IsSystemAccountSession())
            {
                txtShortText.ReadOnly = true;
                ftxtProposedResolution.ReadOnly = true;
                SetControllerLock(!stateRead ? ControllerLockUnknownReason
                                : !stateAgendaOpen ? ControllerLockFinalizedReason
                                : !stateDateOpen ? ControllerLockDatePassedReason
                                : ControllerLockNotWaitingReason);
            }

            return true;
        }
        #endregion

        #region OnPaging
        // Step UN6c1: the page asked is read from the server
        protected void OnPaging(object sender, GridViewPageEventArgs e)
        {
            AlertPage = e.NewPageIndex + 1;
            LoadAlertGRV();
        }
        #endregion

        #region OnPagingAction
        protected void OnPagingAction(object sender, GridViewPageEventArgs e)
        {
            // The page asked for, of the list in the mode chosen (not of the whole list). Step UN6e: the list is read
            // again through spr_GetDashboardActionItems with the acting user and the filters (it is not kept in
            // ViewState); a page that no longer exists shows the last page there is (BindActionItemGRV)
            grvActionItem.PageIndex = e.NewPageIndex;
            LoadActionItemGRV();
        }
        #endregion

        #region btnApprove_Click
        protected void btnApprove_Click(object sender, EventArgs e)
        {
            MsgHide();

            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            // Step A3: rich text over the limit (Web.config): nothing is saved, no mail, the panel stays open
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            int AgendaId;
            int MeetingId;
            object MeetingDate;
            DataRow itemBefore;   // step ML2b: the item before the save, for the comment row of the mail
            if (!TryGetAgenda(out AgendaId, out MeetingId, out MeetingDate, out itemBefore))
            {
                ShowItemGone();
                LoadAlertGRV();
                LoadApprovals();
                return;
            }

            AgendaBAL agendaBal = new AgendaBAL();

            agendaBal.AgendaId = AgendaId;
            agendaBal.ShortText = txtShortText.Text.Trim();
            agendaBal.ProposedResolution = ftxtProposedResolution.Text.Trim();
            agendaBal.MgrComments = ftxtManagerComments.Text.Trim();
            agendaBal.ControllerComments = ftxtControllerComments.Text.Trim();
            agendaBal.MgrApprovedStatus = "";
            agendaBal.ControllerApprovedStatus = "";

            // Finalized since the alert was opened: refuse before any mail (BMMS-Fix-MeetingLocks-Step16.sql)
            if (!MeetingMgr.IsAgendaOpen(MeetingId))
            {
                ShowAlert(MeetingChangeReason.AgendaFinalizedMessage);
                pnlAgenda.Visible = false;
                LoadAlertGRV();
                LoadApprovals();
                return;
            }

            // The meeting date (step M6a): nothing changes, no subject number, no mail. Step UN6c2a: judged by the server
            // (spr_GetAgendaApprovalState, the database server's date), as the panel and the buttons are; who may decide
            // is checked by the procedure that saves, below.
            bool stateApprove, stateReject, stateAgendaOpen, stateDateOpen;
            if (!TryGetApprovalState(UserId, AgendaId, out stateApprove, out stateReject, out stateAgendaOpen, out stateDateOpen))
            {
                MsgDisplay(ApprovalCheckFailedMessage, MessageKind.Warning);
                pnlAgenda.Visible = false;
                LoadAlertGRV();
                LoadApprovals();
                return;
            }
            if (!stateDateOpen)
            {
                MsgDisplay(MeetingDatePassedMessage, MessageKind.Warning);
                pnlAgenda.Visible = false;
                LoadAlertGRV();
                LoadApprovals();
                return;
            }

            if (RoleCode == "manager")
                agendaBal.MgrApprovedStatus = "Approved";

            if (RoleCode == "controller")
                agendaBal.ControllerApprovedStatus = "Approved";

            agendaBal.UpdatedBy = UserId;

            // Who may approve at which stage is checked by the procedure (BMMS-Fix-AgendaRouting-Step20.sql);
            // the mail goes out only once it is done
            MeetingChangeResult approveResult = AgendaMgr.UpdateAgendaByAgendaId(agendaBal);

            if (approveResult.Result == 1)
            {
                // The subject number before the mail, so a mail problem cannot leave it out (step M3)
                AgendaMgr.GenerateSubjectNoByMeetingId(MeetingId, AgendaId);

                string mailResult = "Success";
                if (agendaBal.MgrApprovedStatus == "Approved")
                    mailResult = GenerateMail("approved by Manager", "AMA", RoleCode, itemBefore);
                if (agendaBal.ControllerApprovedStatus == "Approved")
                    mailResult = GenerateMail("approved by Controller", "ACA", RoleCode, itemBefore);

                // Step SX3 (A24): a Manager's approval sends the item to the Controllers (AMA): when none of the active
                // Controllers has a valid e-mail address the page says so; the approval is saved either way
                string controllerNote = agendaBal.MgrApprovedStatus == "Approved" && !AgendaMail.AnyControllerHasValidMail()
                    ? AgendaMail.NoControllerMailNote : string.Empty;

                // Nothing is shown on success, as before; the mail error itself is in the error log
                if (mailResult != "Success")
                    MsgDisplay(ApprovedMailNotSentMessage + (controllerNote == string.Empty ? "" : " " + controllerNote) + " " + ErrorEnding.TellAdmin, MessageKind.Warning);   // step SX10 (D1)
                else if (controllerNote != string.Empty)
                    MsgDisplay(ApprovedNoControllerMailMessage + " " + controllerNote, MessageKind.Warning);

                ClearAgendaEditors();   // step A3: saved, the panel closes
                MeetingSummary1.Reload();   // step UN6b: the meeting counts follow the approval
            }
            else if (approveResult.Reason == MeetingChangeReason.NotFound)
                ShowItemGone();
            else
                ShowAlert(approveResult.RefusalMessage());

            pnlAgenda.Visible = false;

            LoadAlertGRV();
            LoadApprovals();   // step UN6c2a
        }
        #endregion

        #region btnReject_Click
        protected void btnReject_Click(object sender, EventArgs e)
        {
            MsgHide();

            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            // Step A3: rich text over the limit (Web.config): nothing is saved, no mail, the panel stays open
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            int AgendaId;
            int MeetingId;
            object MeetingDate;
            DataRow itemBefore;   // step ML2b: the item before the save, for the comment row of the mail
            if (!TryGetAgenda(out AgendaId, out MeetingId, out MeetingDate, out itemBefore))
            {
                ShowItemGone();
                LoadAlertGRV();
                LoadApprovals();
                return;
            }

            AgendaBAL agendaBal = new AgendaBAL();

            agendaBal.AgendaId = AgendaId;
            agendaBal.ShortText = txtShortText.Text.Trim();
            agendaBal.ProposedResolution = ftxtProposedResolution.Text.Trim();
            agendaBal.MgrComments = ftxtManagerComments.Text.Trim();
            agendaBal.ControllerComments = ftxtControllerComments.Text.Trim();
            agendaBal.MgrApprovedStatus = "";
            agendaBal.ControllerApprovedStatus = "";

            // Finalized since the alert was opened: refuse before any mail (BMMS-Fix-MeetingLocks-Step16.sql)
            if (!MeetingMgr.IsAgendaOpen(MeetingId))
            {
                ShowAlert(MeetingChangeReason.AgendaFinalizedMessage);
                pnlAgenda.Visible = false;
                LoadAlertGRV();
                LoadApprovals();
                return;
            }

            // The meeting date (step M6a): nothing changes, no subject number, no mail. Step UN6c2a: judged by the server
            // (spr_GetAgendaApprovalState, the database server's date), as the panel and the buttons are; who may decide
            // is checked by the procedure that saves, below.
            bool stateApprove, stateReject, stateAgendaOpen, stateDateOpen;
            if (!TryGetApprovalState(UserId, AgendaId, out stateApprove, out stateReject, out stateAgendaOpen, out stateDateOpen))
            {
                MsgDisplay(ApprovalCheckFailedMessage, MessageKind.Warning);
                pnlAgenda.Visible = false;
                LoadAlertGRV();
                LoadApprovals();
                return;
            }
            if (!stateDateOpen)
            {
                MsgDisplay(MeetingDatePassedMessage, MessageKind.Warning);
                pnlAgenda.Visible = false;
                LoadAlertGRV();
                LoadApprovals();
                return;
            }

            if (RoleCode == "manager")
                agendaBal.MgrApprovedStatus = "Rejected";

            if (RoleCode == "controller")
                agendaBal.ControllerApprovedStatus = "Rejected";

            agendaBal.UpdatedBy = UserId;

            // Who may reject at which stage is checked by the procedure (BMMS-Fix-AgendaRouting-Step20.sql);
            // the mail goes out only once it is done
            MeetingChangeResult rejectResult = AgendaMgr.UpdateAgendaByAgendaId(agendaBal);

            if (rejectResult.Result == 1)
            {
                string mailResult = "Success";
                if (agendaBal.MgrApprovedStatus == "Rejected")
                    mailResult = GenerateMail("rejected by Manager", "AMR", RoleCode, itemBefore);
                if (agendaBal.ControllerApprovedStatus == "Rejected")
                    mailResult = GenerateMail("rejected by Controller", "ACR", RoleCode, itemBefore);

                // Nothing is shown on success, as before; the mail error itself is in the error log (step M3)
                if (mailResult != "Success")
                    MsgDisplay(RejectedMailNotSentMessage, MessageKind.Warning);

                ClearAgendaEditors();   // step A3: saved, the panel closes
                MeetingSummary1.Reload();   // step UN6b: the meeting counts follow the rejection
            }
            else if (rejectResult.Reason == MeetingChangeReason.NotFound)
                ShowItemGone();
            else
                ShowAlert(rejectResult.RefusalMessage());

            pnlAgenda.Visible = false;
            LoadAlertGRV();
            LoadApprovals();   // step UN6c2a
        }
        #endregion

        #region TryGetAgenda
        // Step F2: the agenda item behind Approve / Reject must still exist; its MeetingId is read from the item
        // itself, not from the hidden field. False sends no mail and changes nothing. MeetingDate is the item's
        // own saved meeting date (step M6a). Before is the item as read here, before the save (step ML2b).
        private bool TryGetAgenda(out int AgendaId, out int MeetingId, out object MeetingDate, out DataRow Before)
        {
            MeetingId = 0;
            MeetingDate = null;
            Before = null;

            if (!int.TryParse(hdnAgendaId.Value.Trim(), out AgendaId))
                return false;

            DataTable dtAgenda = AgendaMgr.GetAgendaByAgendaId(AgendaId);
            if (dtAgenda == null || dtAgenda.Rows.Count == 0)
                return false;

            MeetingDate = dtAgenda.Rows[0]["MeetingDate"];
            Before = dtAgenda.Rows[0];
            return int.TryParse(dtAgenda.Rows[0]["MeetingId"].ToString(), out MeetingId);
        }
        #endregion

        #region ShowAlert
        private void ShowAlert(string message)
        {
            ScriptManager.RegisterStartupScript(this, this.GetType(), "refusal",
                "alert('" + HttpUtility.JavaScriptStringEncode(HttpUtility.HtmlDecode(message)) + "');", true);
        }
        #endregion

        #region GenerateMail
        // Step ML2b: after the saved decision. The item is read again for the Subject No (given on approval) and the
        // comment row of the acting role (AgendaMail.DecisionCommentRow, with Before, the item read before the save).
        // If that read fails, the mail still goes out without the comment row (the Subject No as shown on the page)
        // and the error is logged; the decision is saved either way.
        private string GenerateMail(string AgendaStatus, string MailCode, string RoleCode, DataRow Before)
        {
            try
            {
                string ToMailId = string.Empty;
                string Bcc = string.Empty;
                int AgendaId = int.Parse(hdnAgendaId.Value);
                int UserId = int.Parse(Session["UserId"].ToString());

                UserBAL userBal = UserMgr.GetUserByUserId(UserId);
                ToMailId = userBal.EmailId.ToString();

                Bcc = AlertMgr.GetAlertMailId(MailCode, UserId, AgendaId);

                // Step ML2c: the item as saved now, or null (logged as before; the mail then goes without the comment row)
                DataRow itemAfter = AgendaMail.ReadItemAfterSave(AgendaId, className, "the decision");

                string subjectNo = itemAfter != null ? itemAfter["SubjectNo"].ToString() : txtSubjectNo.Text;

                string Subject = "Agenda (" + txtAgendaNo.Text.Trim() + ") has been " + AgendaStatus.ToString();
                string BodyText = string.Empty;
                BodyText += "<table>";
                BodyText += AgendaMail.DetailRows(txtAgendaNo.Text, subjectNo, txtAgendaCommittee.Text, txtAgendaMeeting.Text,
                    txtDateOfMeeting.Text, txtAgendaDepartment.Text, txtSubjectType.Text, txtShortText.Text);
                if (itemAfter != null)
                    BodyText += AgendaMail.DecisionCommentRow(RoleCode, Before, itemAfter);
                BodyText += "</table>";

                return Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, Bcc);
            }
            catch (Exception ex)
            {
                // The approval or rejection is already saved: log, and let the page say the mail was not sent
                Utilities.WriteErrorLog(className, "GenerateMail", ex.ToString());
                return "Error";
            }
        }
        #endregion

        #region btnActionItemApprove_Click
        protected void btnActionItemApprove_Click(object sender, EventArgs e)
        {
            MsgHide();

            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            // Step A3: rich text over the limit (Web.config): nothing is saved, the panel stays open.
            // Step UN6d: the message on the line inside the open panel (the page's message box lies under it)
            if (RichTextEditor.IsTooLong(this)) { ShowActionItemPanelMessage(RichTextLimits.TooLongMessage); return; }

            // Step F2: an unusable id shows the warning.
            // Step UN6c1: the save goes through spr_SaveDashboardActionText (step 43), which decides on the server,
            // from the acting user id and the role it reads from the database, whatever the page sent: only a
            // Controller, a Manager or a User, and only an item in that person's scope. Management (which sees every
            // item, read-only), Executive, Admin and an item of another department are refused; nothing is
            // saved then. It writes the action text only, as before.
            int ActionItemId;
            if (!int.TryParse(hdnActionItemId.Value.Trim(), out ActionItemId))
            {
                ShowItemGone();
                return;
            }

            string ActionText = ftxtActionText.Text.Trim();

            int reason;
            try
            {
                reason = ActionItemMgr.SaveDashboardActionText(UserId, ActionItemId, ActionText);
            }
            catch (Exception ex)
            {
                // A failed save: the panel stays open with the text typed, so the person can try again; the message on
                // the line inside the panel (step UN6d)
                Utilities.WriteErrorLog(className, "btnActionItemApprove_Click", ex.ToString());
                ShowActionItemPanelMessage(Common.IsServerBusy(ex) ? ActionItemSaveBusyMessage : ActionItemSaveFailedMessage);
                return;
            }

            // Step FU2a (R16): the item was confirmed meanwhile (Reason 26, nothing saved): the panel stays open,
            // read-only, with the saved text, who confirmed it and the message; the list is read again (the item leaves it)
            if (reason == 26)
            {
                ShowConfirmedAfterSave(UserId, RoleCode, ActionItemId);
                LoadActionItemGRV();
                return;
            }

            pnlActionItemDetails.Visible = false;
            ClearActionItemEditors();   // step A3: saved or refused, the panel closes
            HideActionItemPanelMessage();   // step UN6d

            // Step UN6d: saved or refused, the list is read again with the link, the page and the filters chosen
            // (LoadActionItemGRV keeps ActionMode, the page index and the Committee and Department filters)
            LoadActionItemGRV();

            if (reason == 0)
                MsgDisplay(ActionItemSavedMessage, MessageKind.Success);
            else if (reason == 8)
                MsgDisplay(ActionItemInactiveMessage);
            // Step SX7 (R4, database step 71): one text per refusal
            else if (reason == 4)
                MsgDisplay(ActionItemGoneSaveMessage);
            else if (reason == 42)
                MsgDisplay(ActionItemOutOfScopeSaveMessage);
            else if (reason == 38)
                MsgDisplay(ActionItemReadOnlySaveMessage);
            else
                MsgDisplay(ActionItemNotSavedMessage);
        }
        #endregion

        #region btnActionItemClose_Click
        // Close and the X button of the panel
        protected void btnActionItemClose_Click(object sender, EventArgs e)
        {
            pnlActionItemDetails.Visible = false;
            ClearActionItemEditors();   // step A3
            HideActionItemPanelMessage();   // step UN6d
        }
        #endregion

        #region btnActionItemCancel_Click
        protected void btnActionItemCancel_Click(object sender, EventArgs e)
        {
            pnlActionItemDetails.Visible = false;
            ClearActionItemEditors();   // step A3
            HideActionItemPanelMessage();   // step UN6d
        }
        #endregion

        #region ShowActionItemPanelMessage
        // Step UN6d: the line inside the Action Item Details panel, above its buttons: the read-only line for a role
        // that cannot change the item, or (for the roles that may save) a failed save, a busy server or a text that is
        // too long. Plain text (InnerText). Cleared when the panel opens and when it closes.
        private void ShowActionItemPanelMessage(string message)
        {
            pActionItemPanelMessage.InnerText = message;
            pActionItemPanelMessage.Visible = true;
        }

        private void HideActionItemPanelMessage()
        {
            pActionItemPanelMessage.InnerText = string.Empty;
            pActionItemPanelMessage.Visible = false;
        }
        #endregion

        #region ClearAgendaEditors
        // Step A3: a closed agenda panel keeps no text in its editors (else the texts of the item travel in view
        // state with every later postback of the Dashboard). Called only after a done action or Close, never on an
        // error or too-long path, where the panel and the typed text stay.
        private void ClearAgendaEditors()
        {
            ftxtAgendaText.Text = string.Empty;
            ftxtProposedResolution.Text = string.Empty;
            ftxtManagerComments.Text = string.Empty;
            ftxtControllerComments.Text = string.Empty;
            ShowCommentCaptions(null);   // step UN4
        }
        #endregion

        #region ShowCommentCaptions
        // Step UN4: who wrote each comment and when, on its own line under the label ("MohanKumar, 11-Oct-2026 16:49";
        // nothing for a comment saved before step 35). The name is HTML-encoded here. The editor's accessible name is
        // the whole caption. Item = the saved row, or null when the panel is cleared.
        private void ShowCommentCaptions(DataRow Item)
        {
            string mgrBy = Item == null ? string.Empty : AgendaMgr.CommentAuthor(Item["MgrApprovedBy"], Item["MgrApprovedDate"]);
            string ctlBy = Item == null ? string.Empty : AgendaMgr.CommentAuthor(Item["ControllerApprovedBy"], Item["ControllerApprovedDate"]);

            lblManagerCommentBy.Text = HttpUtility.HtmlEncode(mgrBy);
            lblManagerCommentBy.Visible = mgrBy.Length > 0;
            ftxtManagerComments.Label = AgendaMgr.CommentCaption(AgendaMgr.ManagerCommentLabel, mgrBy);

            lblControllerCommentBy.Text = HttpUtility.HtmlEncode(ctlBy);
            lblControllerCommentBy.Visible = ctlBy.Length > 0;
            ftxtControllerComments.Label = AgendaMgr.CommentCaption(AgendaMgr.ControllerCommentLabel, ctlBy);
        }
        #endregion

        #region ClearActionItemEditors
        // Step A3: the same for the action item panel
        private void ClearActionItemEditors()
        {
            ftxtActualResolution.Text = string.Empty;
            ftxtActionText.Text = string.Empty;
            ShowActionItemStatus(null);   // step FU2a
        }
        #endregion

        #region btnClose_Click
        protected void btnClose_Click(object sender, EventArgs e)
        {
            LoadAlertGRV();
        }
        #endregion

        #region btnAgendaClose_Click
        protected void btnAgendaClose_Click(object sender, EventArgs e)
        {
            pnlAgenda.Visible = false;
            ClearAgendaEditors();   // step A3
            LoadAlertGRV();
        }
        #endregion

        #region btnDeleteAlert_Click
        // "Remove from my list" (step UN6c1; the button was "Delete"). The id of the row comes back from the page in a
        // hidden field, so the procedure (spr_RemoveAlertForUser, step 43) removes it only when it is the acting
        // user's own row; another user's row or an unknown id changes nothing. Nothing is deleted: the alert leaves
        // this person's list, and an edit of the item shows it again, unread (step 36).
        protected void btnDeleteAlert_Click(object sender, EventArgs e)
        {
            MsgHide();

            int UserId;
            string RoleCode;
            if (!HasSessionUser(out UserId, out RoleCode))
                return;

            // Step F2: int, not Int16 (AlertUserId passes 32767 in normal use); an unusable id removes nothing
            int AlertUserId;
            if (!int.TryParse(hdnAlertUserId.Value.Trim(), out AlertUserId) || AlertUserId <= 0)
            {
                ShowItemGone();
                LoadAlertGRV();
                return;
            }

            try
            {
                // Step PS1 (step 69): another user's row or an unknown id is "not found" (Reason 4): the F1 text; Reason 8
                // or 38: the refusal text. Nothing was changed on a refusal.
                MeetingChangeResult removeResult = AlertMgr.RemoveAlertForUser(Common.SessionUserId(), AlertUserId);
                if (removeResult.Result != 1)
                {
                    if (removeResult.Reason == MeetingChangeReason.NotFound)
                        MsgDisplay(AlertNotInListMessage, MessageKind.Warning);
                    else
                        MsgDisplay(removeResult.RefusalMessage(), MessageKind.Warning);
                }
                else
                    MsgDisplay(AlertRemovedMessage, MessageKind.Success);   // step SX2 (D1): no confirm, a short message
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "btnDeleteAlert_Click", ex.ToString());
                MsgDisplay(AlertNotRemovedMessage, MessageKind.Error);
            }

            hdnAlertUserId.Value = "0";
            pnlAgenda.Visible = false;
            ClearAgendaEditors();   // step A3: alert removed, the panel closes
            LoadAlertGRV();
        }
        #endregion

        #region MsgDisplay
        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(kind));
            spanErrLogin.InnerHtml = errMsg;
        }
        #endregion

        #region ShowAgendaPanelMessage
        // Step UN6c2a: a message about the open item, inside the Agenda Alert panel above its buttons (divErrLogin lies
        // under the panel and cannot be seen while it is open)
        private void ShowAgendaPanelMessage(string message)
        {
            pAgendaPanelMessage.InnerText = message;
            pAgendaPanelMessage.Visible = true;
        }
        #endregion

        #region MsgHide
        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
        }
        #endregion

        #region HasSessionUser
        // Step F2: a session without a usable user id or role is treated as expired, as Common.InitSetup and
        // lnkSource_Click (step F1) do
        private bool HasSessionUser(out int UserId, out string RoleCode)
        {
            UserId = 0;
            RoleCode = Convert.ToString(Session["RoleCode"]);

            if (Session["UserId"] == null || !int.TryParse(Session["UserId"].ToString(), out UserId) || RoleCode == string.Empty)
            {
                Response.Redirect("~/", true);
                return false;
            }

            return true;
        }
        #endregion

        #region SetControllerLock
        // Step SX2 (D2): the reasons shown as tooltip on the Controller's read-only boxes of the Agenda Alert panel
        private const string ControllerLockNotWaitingReason = "This item is not waiting for your approval, so it cannot be changed here.";
        private const string ControllerLockFinalizedReason = "The agenda is finalized: this item can no longer be changed here.";
        private const string ControllerLockDatePassedReason = "The meeting date has passed: this item can no longer be changed here.";
        private const string ControllerLockUnknownReason = "Whether you can approve this item could not be read, so it cannot be changed here. Reload the page.";

        // reason null: no tooltip and no lock class (the look of every other read-only box, as before)
        private void SetControllerLock(string reason)
        {
            string tip = reason ?? string.Empty;
            string css = reason == null ? string.Empty : "wb-locked";

            txtShortText.ToolTip = tip;
            txtShortText.CssClass = css;
            ftxtProposedResolution.ToolTip = tip;
            ftxtProposedResolution.CssClass = css;
            ftxtControllerComments.ToolTip = tip;
            ftxtControllerComments.CssClass = css;
        }
        #endregion

        #region ShowItemGone
        // Step F2: the item behind a link or button is gone or its id is unusable: close the panels, show the F1 warning
        private const string ItemGoneMessage = "This item no longer exists.";

        private void ShowItemGone()
        {
            ShowItemGone(true);
        }

        // Step SX2 (D3): withMessage false closes the panels only; the caller writes the one message itself
        private void ShowItemGone(bool withMessage)
        {
            pnlAgenda.Visible = false;
            pnlActionItemDetails.Visible = false;
            HideActionItemPanelMessage();   // step UN6d: the closed panel keeps no line
            ShowActionItemStatus(null);   // step FU2a: nor a status line
            pnlMeeting.Visible = false;
            pnlCommittee.Visible = false;

            if (withMessage)
                MsgDisplay(ItemGoneMessage, MessageKind.Warning);
        }
        #endregion

        #region FormatDate
        // Step F2: the same text as Convert.ToDateTime(value.ToString()).ToString("dd-MMM-yyyy") (current culture,
        // both ways); a NULL, empty or unreadable date gives an empty string instead of an error. Protected since
        // step UN6b: the Alerts card binds its date with it.
        protected static string FormatDate(object value)
        {
            DateTime date;
            if (value == null || value == DBNull.Value || !DateTime.TryParse(value.ToString(), out date))
                return string.Empty;

            return date.ToString("dd-MMM-yyyy");
        }
        #endregion

        #region Alerts card (step UN6b)
        // The time of the alert's CreatedOn as HH:mm (shown under the date, as in the Meetings card); empty when
        // the value is missing or unreadable
        protected static string FormatTimeOfDay(object value)
        {
            DateTime date;
            if (value is DateTime)
                date = (DateTime)value;
            else if (value == null || value == DBNull.Value || !DateTime.TryParse(value.ToString(), out date))
                return string.Empty;

            return date.ToString("HH:mm");
        }

        // The person who caused the alert (step UN6c1): the name, or a dash when nobody is recorded (a decision made
        // before the approver was stored); the login ID is the tooltip, empty with the dash
        protected static string ActorName(object value)
        {
            string name = value == null || value == DBNull.Value ? string.Empty : value.ToString().Trim();
            return name.Length == 0 ? "-" : name;
        }

        protected static string ActorLogin(object value)
        {
            return value == null || value == DBNull.Value ? string.Empty : value.ToString().Trim();
        }

        // Step UD1b (BMMS-Fix-DepartmentApprovers-Step53.sql): the line of an alert row marked as handled, plain text
        // (the markup encodes it); "" for an ordinary row, or when the list has no handled columns
        protected static string HandledCaption(object dataItem)
        {
            System.Data.DataRowView row = dataItem as System.Data.DataRowView;
            if (row == null || !row.Row.Table.Columns.Contains("HandledReason"))
                return string.Empty;

            string reason = Convert.ToString(row["HandledReason"]).Trim();
            if (reason.Length == 0)
                return string.Empty;

            string on = FormatDate(row["HandledOn"]);
            if (reason == "N")
                return "No longer Manager of the department" + (on.Length > 0 ? " (" + on + ")" : "");
            if (reason == "M")
                return "Item moved to another department" + (on.Length > 0 ? " (" + on + ")" : "");

            string name = Convert.ToString(row["HandledByName"]).Trim();
            string login = Convert.ToString(row["HandledByLogin"]).Trim();
            string who = name.Length == 0 ? "another Manager" : name + (login.Length > 0 ? " (" + login + ")" : "");
            return "Handled by " + who + (on.Length > 0 ? " on " + on : "");
        }

        // The Action Items card (step UN6c1): IsOverdue of spr_GetDashboardActionItems
        protected static bool IsOverdue(object value)
        {
            return value != null && value != DBNull.Value && Convert.ToInt32(value) == 1;
        }

        // The muted line under the Source link: alert type, committee and department, the empty ones left out.
        // Plain text; the markup encodes it.
        protected static string AlertDetails(object alertType, object committee, object department)
        {
            System.Collections.Generic.List<string> parts = new System.Collections.Generic.List<string>();
            foreach (object value in new object[] { alertType, committee, department })
            {
                string text = value == null || value == DBNull.Value ? string.Empty : value.ToString().Trim();
                if (text.Length > 0)
                    parts.Add(text);
            }
            return string.Join(" | ", parts.ToArray());
        }
        #endregion

    }
}
