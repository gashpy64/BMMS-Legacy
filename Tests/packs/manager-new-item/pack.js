'use strict';
/*
  manager-new-item - a Manager's new item alerts the other Managers of its department (step SX5, item T8; database
  step 59, rules R1 and R2).

  Since step 59 a Manager's new item (saved at AMA, waiting for the Controller) gives every OTHER active, non-system
  Manager of the item's department one unread row marked 'AMN' on its alert: the Dashboard lists it as "New item by
  another Manager" and the Agenda Alert panel opens the item read-only, without Approve or Reject. The creator gets
  no row. The fixture (Tests\fixture) has qa_manager2 (HRD home, Secretarial) and qa_manager4 (Credit home, HRD), so
  for an HRD item of qa_manager2 the other Manager is qa_manager4. Data (this folder; the rules are in README.md):
  expected.json.

  What it checks
    0. Before any change: qa_ctrl's Agenda Entry of QA1 00001 has no item with the pack's subject. Otherwise the
       pack stops with a failed check, changing nothing.
    1. qa_manager2, Agenda Entry, QA1 00001, Add: the Department drop-down offers "HRD (home)" and "Secretarial",
       "HRD (home)" chosen.
    2. Save (HRD, Information, the subject): the message says the item was saved and the mail not sent (the site
       copy has no mail server; the one error-log entry is declared, as the sign-in pack declares its own).
    3. The list shows the new item: Agenda No | Department | Entered by | Short Text | Agenda Status.
    4. qa_manager4: the header counts one unread alert more than before the Save.
    5. qa_manager4, Unread: the row "Agenda (<item>)", bold, with "New item by another Manager | QA Test Committee |
       HRD | by QA Manager Two", no handled line.
    6. qa_manager4 opens it: the Agenda Alert panel shows the item, Short Text read-only, no Approve, no Reject,
       "Remove from my list", no message.
    7. qa_manager2 (the creator): no row of the item under All; the header as before the Save.
    Finally (also after a failure, when the Save was pressed):
    8. Clean-up: qa_ctrl deletes the item in Agenda Entry (the product's own Delete, Controller only):
       "Agenda item QA1-00001-007 was deleted." (step SX10). spr_DeleteAgendaByAgendaId deletes the item's Alert_Master row, and
       FK_Alert_User_Map_Alert_Master (ON DELETE CASCADE) deletes its Alert_User_Map rows, the AMN row included.
    9. No item with the subject is left in QA1 00001.
   10. No row of the item's alert is left under All for qa_manager4, qa_manager2 and qa_ctrl; qa_manager4's header as
       before the Save.

  It does not press Approve or Reject (they send mail). It writes: one agenda item of qa_manager2 with its alert, its
  alert rows and its Audit_Trail_Master rows; qa_manager4's row read; then the item, its alert and its alert rows
  deleted by qa_ctrl. The Audit_Trail_Master rows of the Save stay (an audit record; no page shows them). The data is
  the fixture, restored before every run.
*/
const fs = require('fs');
const path = require('path');

const DIR = __dirname;
const AGENDA = 'Master/Agenda.aspx';
const DASHBOARD = 'DashBoard/DashBoard.aspx';
const AGENDA_RX = /\/master\/agenda\.aspx/i;
const DASH_RX = /\/dashboard\/dashboard\.aspx/i;

function readExpected() {
  let text = fs.readFileSync(path.join(DIR, 'expected.json'), 'utf8');
  if (text.charCodeAt(0) === 0xFEFF) text = text.slice(1);
  return JSON.parse(text);
}

async function settle(page) {
  await page.waitForLoadState('domcontentloaded');
  await page.waitForFunction(() => !(window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager
    && Sys.WebForms.PageRequestManager.getInstance().get_isInAsyncPostBack()), null, { timeout: 30000 });
}

// Agenda Entry posts back in full: waits for the POST answer and for the new document to load
async function agendaPost(page, action) {
  await Promise.all([
    page.waitForResponse((r) => AGENDA_RX.test(r.url()) && r.request().method() === 'POST', { timeout: 60000 }),
    page.waitForNavigation({ waitUntil: 'load', timeout: 60000 }),
    action(),
  ]);
  await settle(page);
}

// The Dashboard posts back in part (UpdatePanel): no new document
async function dashPost(page, action) {
  await Promise.all([
    page.waitForResponse((r) => DASH_RX.test(r.url()) && r.request().method() === 'POST', { timeout: 30000 }),
    action(),
  ]);
  await settle(page);
}

// The texts of a drop-down, the chosen one, whether it is shown
async function readSelect(page, selector) {
  return page.evaluate((sel) => {
    const el = document.querySelector(sel);
    if (!el) return { shown: false, options: [], selected: '' };
    const txt = (o) => o.textContent.replace(/\s+/g, ' ').trim();
    return { shown: el.getClientRects().length > 0, options: Array.from(el.options).map(txt),
      selected: el.selectedIndex >= 0 ? txt(el.options[el.selectedIndex]) : '' };
  }, selector);
}

// A drop-down of Agenda Entry that posts back (committee, meeting)
async function chooseOption(page, selector, label) {
  const now = await readSelect(page, selector);
  if (now.selected === label) return;
  await agendaPost(page, () => page.locator(selector).selectOption({ label }));
}

async function openMeeting(t, page, data) {
  await t.visit(page, AGENDA);
  await chooseOption(page, 'select[id$="_ddlCommittee"]', data.committee);
  await chooseOption(page, 'select[id$="_ddlMeeting"]', data.meeting);
}

// The Agenda Entry list: the item number, its short text and the line "Agenda No | Department | Entered by | Short
// Text | Agenda Status"
async function readAgendaList(page) {
  return page.evaluate(() => {
    const txt = (el) => (el ? el.textContent.replace(/\s+/g, ' ').trim() : '');
    const table = document.querySelector('table[id$="_grvAgenda"]');
    if (!table) return [];
    return Array.from(table.querySelectorAll('tr')).filter((tr) => tr.querySelector('[id*="lblAgendaNo"]')).map((tr) => {
      const no = txt(tr.querySelector('[id*="lblAgendaNo"]'));
      const shortText = txt(tr.querySelector('[id*="lblShortText"]'));
      return { no, shortText, line: [no, txt(tr.querySelector('[id*="lblDepartmentName"]')), txt(tr.querySelector('[id*="lblEnteredBy"]')),
        shortText, txt(tr.querySelector('[id*="lblAgendaStatusName"]'))].join(' | ') };
    });
  });
}

// The message line of Agenda Entry
async function pageMessage(page) {
  return page.evaluate(() => {
    const span = document.querySelector('[id$="_spanErrLogin"]');
    return span ? span.textContent.replace(/\s+/g, ' ').trim() : '';
  }).catch(() => '');
}

// "Alerts (n)" as the header shows it
async function headerText(page) {
  return page.evaluate(() => {
    const a = Array.from(document.querySelectorAll('.wb-user a')).find((x) => /^Alerts/.test(x.textContent.replace(/\s+/g, ' ').trim()));
    return a ? a.textContent.replace(/\s+/g, ' ').trim() : null;
  });
}

// "Alerts (n)" -> "Alerts (n + 1)"; anything else stays as it is (the check then fails and shows it)
function plusOne(header) {
  const m = /^Alerts \((\d+)\)$/.exec(String(header));
  return m ? 'Alerts (' + (Number(m[1]) + 1) + ')' : String(header);
}

// The rows of the Alerts card on the page shown: the link text, the muted line, the handled line, bold; the pager
async function readAlertsPage(page) {
  return page.evaluate(() => {
    const txt = (el) => (el ? el.textContent.replace(/\s+/g, ' ').trim() : '');
    const table = document.querySelector('table[id$="_grvAlert"]');
    const trs = table ? Array.from(table.querySelectorAll(':scope > tbody > tr')) : [];
    const rows = trs.filter((tr) => tr.querySelector(':scope > td .wb-dash-alert')).map((tr) => ({
      text: txt(tr.querySelector('a[id*="lnkSource"]')),
      meta: txt(tr.querySelector('.wb-dash-alert-meta')),
      handled: txt(tr.querySelector('.wb-dash-alert-handled')),
      bold: tr.classList.contains('bmms-row-unread'),
    }));
    const pagerRow = trs.find((tr) => tr.querySelector('table'));
    const pages = pagerRow ? Array.from(pagerRow.querySelectorAll(':scope table td')).map(txt).filter((x) => /^\d+$/.test(x)) : [];
    return { rows, pages };
  });
}

// Every row of the chosen list, page by page
async function readAllAlerts(page) {
  const first = await readAlertsPage(page);
  const rows = first.rows.slice();
  for (const p of first.pages.filter((x) => x !== '1')) {
    await dashPost(page, () => page.locator('table[id$="_grvAlert"] a', { hasText: new RegExp('^\\s*' + p + '\\s*$') }).first().click());
    rows.push(...(await readAlertsPage(page)).rows);
  }
  return rows;
}

async function chooseAlertMode(page, label) {
  await dashPost(page, () => page.locator('.wb-dash-alerts .wb-dash-links a', { hasText: new RegExp('^\\s*' + label + '\\s*$') }).click());
}

// Opens the alert row with this text in the list chosen, looking page by page; true when it was found
async function openAlert(page, text) {
  for (let guard = 0; guard < 5; guard += 1) {
    const link = page.locator('table[id$="_grvAlert"] a[id*="lnkSource"]', { hasText: text });
    if (await link.count()) {
      await dashPost(page, () => link.first().click());
      return true;
    }
    const p = await readAlertsPage(page);
    const next = p.pages.find((x) => Number(x) > guard + 1);
    if (!next) return false;
    await dashPost(page, () => page.locator('table[id$="_grvAlert"] a', { hasText: new RegExp('^\\s*' + next + '\\s*$') }).first().click());
  }
  return false;
}

// The Agenda Alert panel: the item, the Short Text and whether it can be changed, the buttons, the panel's message
async function readPanel(page) {
  return page.evaluate(() => {
    const txt = (el) => (el ? el.textContent.replace(/\s+/g, ' ').trim() : '');
    const shown = (el) => !!el && el.getClientRects().length > 0;
    const box = document.querySelector('textarea[id$="_txtShortText"]');
    const remove = document.querySelector('input[id$="_btnDeleteAgendaAlert"]');
    return {
      item: ((document.querySelector('input[id$="_txtAgendaNo"]') || {}).value || '').trim(),
      shortText: box ? box.value.trim() : '',
      shortTextReadOnly: !!box && box.readOnly,
      approve: shown(document.querySelector('input[id$="_btnApprove"]')),
      reject: shown(document.querySelector('input[id$="_btnReject"]')),
      remove: shown(remove) ? remove.value : '',
      message: txt(document.querySelector('[id$="_pAgendaPanelMessage"]')),
    };
  });
}

module.exports = {
  title: 'Manager new item: the other Manager of the department gets an unread "New item by another Manager" alert, the creator none',
  async run(t) {
    const data = readExpected();
    const rec = (role, address, title, expected, seen, extra) => {
      const e = typeof expected === 'string' ? expected : JSON.stringify(expected);
      const s = typeof seen === 'string' ? seen : JSON.stringify(seen);
      t.record(Object.assign({ title, role, address, expected: e, seen: s, pass: e === s }, extra || {}));
      return e === s;
    };
    const ctl = data.controller;
    const creator = data.creator;
    const other = data.otherManager;
    const mine = (list) => list.filter((r) => r.shortText === data.subject);

    // 0. Before any change: no item with the pack's subject (the runner restores BMMS_Quality before every run)
    let page = await t.session(ctl);
    await openMeeting(t, page, data);
    if (!rec(ctl, AGENDA, 'Before any change: no item "' + data.subject + '" in QA1 ' + data.meeting + ' (otherwise the pack changes nothing)',
      [], mine(await readAgendaList(page)).map((r) => r.line))) return;

    let saveTried = false;
    let itemNo = '';
    const headers = {};
    try {
      for (const account of [other, creator]) {
        const p = await t.session(account);
        await t.visit(p, DASHBOARD);
        headers[account] = await headerText(p);
      }

      // 1. The creator opens the form of a new item on QA1 00001
      page = await t.session(creator);
      await openMeeting(t, page, data);
      await agendaPost(page, () => page.locator('input[id$="_btnAdd"]').click());
      const dept = await readSelect(page, 'select[id$="_ddlDepartment"]');
      rec(creator, AGENDA, 'Add of ' + creator + ' on QA1 ' + data.meeting + ': the Department drop-down offers his two departments, "' + data.department + '" chosen',
        { shown: true, options: data.departmentOptions, selected: data.department },
        { shown: dept.shown, options: dept.options, selected: dept.selected },
        { screenshot: await t.shot(page, 'manager-new-item-form') });
      if (!dept.shown) throw new Error('the form of a new item did not open for ' + creator);

      // 2. Save; the site copy has no mail server: the one error-log entry of the "has been Created" mail is declared
      await page.locator('select[id$="_ddlDepartment"]').selectOption({ label: data.department });
      await page.locator('select[id$="_ddlSubjectType"]').selectOption({ label: data.subjectType });
      await page.locator('textarea[id$="_txtShortText"]').fill(data.subject);
      const endExpected = t.expectMailRefusedEntry('manager-new-item: Save of a new HRD item by qa_manager2');
      saveTried = true;
      try { await agendaPost(page, () => page.locator('input[id$="_btnSave"]').click()); } finally { endExpected(); }
      rec(creator, AGENDA, 'Save of the new item by ' + creator + ': the message (saved; the mail not sent, the site copy has no mail server)',
        data.savedMessage, await pageMessage(page), { screenshot: await t.shot(page, 'manager-new-item-saved') });

      // 3. The list shows it
      const saved = mine(await readAgendaList(page));
      if (saved.length) itemNo = saved[0].no;
      rec(creator, AGENDA, 'Agenda Entry of ' + creator + ' after the Save: one row of the new item (Agenda No | Department | Entered by | Short Text | Agenda Status)',
        [data.listRow], saved.map((r) => r.line));
      const alert = 'Agenda (' + (itemNo || data.item) + ')';

      // 4. to 6. The other Manager of HRD: the header, the Unread row, the panel
      page = await t.session(other);
      await t.visit(page, DASHBOARD);
      rec(other, DASHBOARD, 'The header of ' + other + ': one unread alert more than before the Save (' + headers[other] + ')',
        plusOne(headers[other]), String(await headerText(page)));
      await chooseAlertMode(page, 'Unread');
      const row = (await readAllAlerts(page)).find((r) => r.text === alert);
      rec(other, DASHBOARD, 'Unread alerts of ' + other + ': the row "' + alert + '", bold, "' + data.alertMeta + '", no handled line',
        { found: true, bold: true, meta: data.alertMeta, handled: '' },
        row ? { found: true, bold: row.bold, meta: row.meta, handled: row.handled } : { found: false, bold: false, meta: '', handled: '' },
        { screenshot: await t.shot(page, 'manager-new-item-unread') });
      const opened = await openAlert(page, alert);
      const panel = opened ? await readPanel(page) : {};
      rec(other, DASHBOARD, other + ' opens "' + alert + '": the Agenda Alert panel shows the item read-only, no Approve, no Reject, "' + data.removeButton + '", no message',
        { opened: true, item: itemNo || data.item, shortText: data.subject, shortTextReadOnly: true, approve: false, reject: false, remove: data.removeButton, message: '' },
        Object.assign({ opened }, panel), { screenshot: await t.shot(page, 'manager-new-item-panel') });
      await t.visit(page, DASHBOARD);

      // 7. The creator: no row, the header unchanged
      page = await t.session(creator);
      await t.visit(page, DASHBOARD);
      const creatorHeader = String(await headerText(page));
      await chooseAlertMode(page, 'All');
      const creatorRows = (await readAllAlerts(page)).filter((r) => r.text === alert).length;
      rec(creator, DASHBOARD, 'The creator ' + creator + ': no row "' + alert + '" under All; the header as before the Save',
        { rows: 0, header: String(headers[creator]) }, { rows: creatorRows, header: creatorHeader });
      await t.visit(page, DASHBOARD);
    } finally {
      if (saveTried) {
        // 8. Clean-up, also after a failure: the Controller deletes every item with the pack's subject
        const problems = [];
        try {
          page = await t.session(ctl);
          await openMeeting(t, page, data);
          let left = mine(await readAgendaList(page));
          if (!itemNo && left.length) itemNo = left[0].no;
          for (let guard = 0; left.length && guard < 3; guard += 1) {
            const target = left[0].no;
            const tr = page.locator('table[id$="_grvAgenda"] tr', { has: page.locator('[id*="lblShortText"]', { hasText: data.subject }) });
            page.once('dialog', (d) => d.accept().catch(() => null));
            await agendaPost(page, () => tr.first().locator('input[id*="btnDelete"]').click());
            rec(ctl, AGENDA, 'Clean-up: ' + ctl + ' deletes ' + target + ' in Agenda Entry (the product\'s Delete; also after a failure)',
              data.deletedMessage, await pageMessage(page));
            left = mine(await readAgendaList(page));
          }
        } catch (e) { problems.push('delete: ' + String(e.message || e).split('\n')[0].slice(0, 160)); }

        // 9. The item is gone
        let items = ['not read'];
        try {
          page = await t.session(ctl);
          await openMeeting(t, page, data);
          items = mine(await readAgendaList(page)).map((r) => r.line);
        } catch (e) { problems.push('list: ' + String(e.message || e).split('\n')[0].slice(0, 160)); }
        rec(ctl, AGENDA, 'Finally: no item "' + data.subject + '" is left in QA1 ' + data.meeting + ' (a problem of the clean-up is named here)',
          { items: [], problems: [] }, { items, problems: problems.slice() });

        // 10. Its alert rows are gone
        const alert = 'Agenda (' + (itemNo || data.item) + ')';
        const rows = {};
        let otherHeader = 'not read';
        const readProblems = [];
        for (const account of [other, creator, ctl]) {
          try {
            const p = await t.session(account);
            await t.visit(p, DASHBOARD);
            if (account === other) otherHeader = String(await headerText(p));
            await chooseAlertMode(p, 'All');
            rows[account] = (await readAllAlerts(p)).filter((r) => r.text === alert).length;
            await t.visit(p, DASHBOARD);
          } catch (e) { rows[account] = 'not read'; readProblems.push(account + ': ' + String(e.message || e).split('\n')[0].slice(0, 160)); }
        }
        const none = {};
        none[other] = 0; none[creator] = 0; none[ctl] = 0;
        rec(other, DASHBOARD, 'Finally: no row "' + alert + '" is left under All for ' + other + ', ' + creator + ' and ' + ctl + '; the header of ' + other + ' as before the Save',
          { rows: none, header: String(headers[other]), problems: [] }, { rows, header: otherHeader, problems: readProblems });
      }
    }
  },
};
