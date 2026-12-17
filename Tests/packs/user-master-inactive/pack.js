'use strict';
/*
  user-master-inactive - User Master with an inactive department or designation (step SX11, database step 74).

  The fixture (Tests\fixture) has the department QA Closed Dept (D005) and the designation QA Closed Designation
  (DESIGN013), both inactive, and four users who never sign in: qa_closed1 (active, home QA Closed Dept), qa_closed2
  (inactive, home QA Closed Dept), qa_closed3 (active, designation QA Closed Designation), qa_closed4 (inactive,
  designation QA Closed Designation). Data (this folder; the rules are in README.md): expected.json.

  What it checks, as qa_admin
    1. Edit of qa_closed1 opens (no error page): Department "QA Closed Dept (inactive)" chosen, the only "(inactive)"
       entry; Update refused in red with the department text; the form stays open; Cancel.
    2. Edit of qa_closed3: Designation "QA Closed Designation (inactive)" chosen; Update refused in red with the
       designation text; the form stays open; Cancel.
    3. Edit of qa_closed2 (inactive): Department "QA Closed Dept (inactive)" chosen; Update saved in green; the form
       closes and the list still shows QA Closed Dept for the user.
    4. Add: neither list offers QA Closed Dept, QA Closed Designation or any "(inactive)" entry; Cancel.
    5. Activate of qa_closed4: refused in red with the designation text; the user stays inactive.
    6. Activate of qa_closed2: refused in red with the department text; the user stays inactive.
    7. Department Master, Edit of Credit, Status InActive, Update: refused in red with the number of users, five names
       and "and N more"; the form stays open; Cancel; Credit still Active.
    8. Designation Master, Edit of Manager, Status InActive, Update: the same for the designation.

  Only one save is made (3, an inactive user whose values do not change); the refusals save nothing. No mail is sent.
  A department or designation that is not in a list cannot be posted from the browser (ASP.NET event validation refuses
  it first); the page's own server check of such a value, and the procedures' refusals (Reasons 48, 49, 50), are
  checked by Database\BMMS-Test-InactiveInUse-Step74.sql and read in the code.
*/
const fs = require('fs');
const path = require('path');

const DIR = __dirname;
const USERS = 'Master/User.aspx';
const DEPARTMENTS = 'Master/Department.aspx';
const DESIGNATIONS = 'Master/Designation.aspx';

function readExpected() {
  let text = fs.readFileSync(path.join(DIR, 'expected.json'), 'utf8');
  if (text.charCodeAt(0) === 0xFEFF) text = text.slice(1);
  return JSON.parse(text);
}

// The three pages post back in full (no UpdatePanel): wait for the POST answer and the new document
async function fullPost(page, pageRx, action) {
  await Promise.all([
    page.waitForResponse((r) => pageRx.test(r.url()) && r.request().method() === 'POST', { timeout: 60000 }),
    action(),
  ]);
  await page.waitForLoadState('domcontentloaded');
}

// The message line as shown: its text and its colour class (msg-error red, msg-success green, none yellow). A box the
// page has hidden (class divErrorHide, or not displayed) counts as no message: the pages hide an earlier message by its
// class only and leave its old text in the span. Any message that is shown is returned, so a check that expects none fails.
async function readMessage(page) {
  return page.evaluate(() => {
    const span = document.querySelector('[id$="spanErrLogin"]');
    const div = document.querySelector('[id$="divErrLogin"]');
    const cls = div ? div.className : '';
    const shown = !!div && !/divErrorHide/.test(cls) && div.offsetParent !== null;
    const text = shown && span ? span.textContent.replace(/\s+/g, ' ').trim() : '';
    const colour = text === '' ? 'none' : /msg-error/.test(cls) ? 'red' : /msg-success/.test(cls) ? 'green' : 'yellow';
    return { text, colour };
  });
}

async function readSelect(page, selector) {
  return page.evaluate((sel) => {
    const el = document.querySelector(sel);
    if (!el) return { found: false, options: [], selected: '' };
    const txt = (o) => o.textContent.replace(/\s+/g, ' ').trim();
    return { found: true, options: Array.from(el.options).map(txt), selected: el.selectedIndex >= 0 ? txt(el.options[el.selectedIndex]) : '' };
  }, selector);
}

async function formOpen(page) {
  return page.evaluate(() => { const b = document.querySelector('input[id$="btnSave"]'); return !!b && b.offsetParent !== null; });
}

const exact = (text) => new RegExp('^\\s*' + text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '\\s*$');

function userRow(page, login) {
  return page.locator('table[id$="grvUser"] tr').filter({ has: page.locator('[id*="lblLoginName"]', { hasText: exact(login) }) });
}

// The list row of a user: department, designation, status, the status button's text
async function readUserRow(page, login) {
  return page.evaluate((lg) => {
    const txt = (el) => (el ? el.textContent.replace(/\s+/g, ' ').trim() : '');
    const tr = Array.from(document.querySelectorAll('table[id$="grvUser"] tr')).find((r) => txt(r.querySelector('[id*="lblLoginName"]')) === lg);
    if (!tr) return { found: false };
    const b = tr.querySelector('input[id*="btnStatus"]');
    return { found: true, department: txt(tr.querySelector('[id*="lblDepartmentName"]')), designation: txt(tr.querySelector('[id*="lblDesignationName"]')),
      status: txt(tr.querySelector('[id*="lblStatus"]')), button: b ? b.value : '' };
  }, login);
}

function masterRow(page, gridSuffix, name) {
  return page.locator('table[id$="' + gridSuffix + '"] tr').filter({ has: page.locator('[id*="lblEmployeName"]', { hasText: exact(name) }) });
}

module.exports = {
  title: 'User Master with an inactive department or designation; a department or designation in use not made inactive',
  async run(t) {
    const data = readExpected();
    const rec = (role, address, title, expected, seen, extra) => {
      const e = typeof expected === 'string' ? expected : JSON.stringify(expected);
      const s = typeof seen === 'string' ? seen : JSON.stringify(seen);
      t.record(Object.assign({ title, role, address, expected: e, seen: s, pass: e === s }, extra || {}));
      return e === s;
    };
    const admin = data.admin;
    const USERS_RX = /\/master\/user\.aspx/i;
    const DEPT = 'select[id$="_ddlDepartment"]';
    const DESIG = 'select[id$="_ddlDesignation"]';
    const inactiveCount = (s) => s.options.filter((x) => /\(inactive\)$/.test(x)).length;

    const page = await t.session(admin);
    const v = await t.visit(page, USERS);
    if (v.kind !== 'opens') throw new Error('User Master did not open for the Admin (' + v.kind + ')');

    // Edit of a user; what the form shows. An error page (the old fault) shows no form.
    const openEdit = async (login) => {
      const row = userRow(page, login);
      if (!(await row.count())) return { found: false };
      await fullPost(page, USERS_RX, () => row.first().locator('input[id*="btnEdit"]').click());
      const d = await readSelect(page, DEPT);
      const g = await readSelect(page, DESIG);
      return { found: true, form: await formOpen(page), department: d.selected, designation: g.selected,
        inactiveEntries: inactiveCount(d) + inactiveCount(g), message: (await readMessage(page)).text };
    };
    const cancel = async () => { if (await formOpen(page)) await fullPost(page, USERS_RX, () => page.locator('input[id$="btnCancel"]').click()); };

    // 1. and 2. An active user with an inactive department / designation: Edit opens, Update refused in red
    for (const c of [data.activeDepartmentCase, data.activeDesignationCase]) {
      const opened = await openEdit(c.login);
      rec(admin, USERS, 'Edit of ' + c.login + ' (active user, ' + c.what + ' inactive): the form opens with "' + c.chosen + '" chosen, the one "(inactive)" entry, no message',
        { found: true, form: true, department: c.department, designation: c.designation, inactiveEntries: 1, message: '' }, opened,
        { screenshot: await t.shot(page, 'user-master-inactive-edit-' + c.login) });
      if (opened.form) {
        await fullPost(page, USERS_RX, () => page.locator('input[id$="btnSave"]').click());
        const m = await readMessage(page);
        rec(admin, USERS, 'Update of ' + c.login + ' with the inactive ' + c.what + ' still chosen: refused in red, nothing saved, the form stays open',
          { text: c.refusal, colour: 'red', form: true }, { text: m.text, colour: m.colour, form: await formOpen(page) },
          { screenshot: await t.shot(page, 'user-master-inactive-refused-' + c.login) });
        await cancel();
      }
    }

    // 3. An inactive user keeps the stored inactive department: Update saved
    const ic = data.inactiveUserCase;
    const opened3 = await openEdit(ic.login);
    rec(admin, USERS, 'Edit of ' + ic.login + ' (inactive user, department inactive): the form opens with "' + ic.chosen + '" chosen, no message',
      { found: true, form: true, department: ic.department, designation: ic.designation, inactiveEntries: 1, message: '' }, opened3,
      { screenshot: await t.shot(page, 'user-master-inactive-edit-' + ic.login) });
    if (opened3.form) {
      await fullPost(page, USERS_RX, () => page.locator('input[id$="btnSave"]').click());
      const m = await readMessage(page);
      const row = await readUserRow(page, ic.login);
      rec(admin, USERS, 'Update of ' + ic.login + ' (inactive user) keeping the inactive department: saved in green, the form closes, the list shows the department kept',
        { text: ic.saved, colour: 'green', form: false, department: ic.listDepartment },
        { text: m.text, colour: m.colour, form: await formOpen(page), department: row.department || '' },
        { screenshot: await t.shot(page, 'user-master-inactive-saved-inactive-user') });
      await cancel();
    }

    // 4. Add: no inactive entry offered
    await fullPost(page, USERS_RX, () => page.locator('input[id$="btnAdd"]').click());
    const ad = await readSelect(page, DEPT);
    const ag = await readSelect(page, DESIG);
    rec(admin, USERS, 'Add: the Department and Designation lists offer neither "' + data.closedDepartment + '" nor "' + data.closedDesignation + '" nor any "(inactive)" entry',
      { closedDepartment: false, closedDesignation: false, inactiveEntries: 0 },
      { closedDepartment: ad.options.some((x) => x.indexOf(data.closedDepartment) === 0), closedDesignation: ag.options.some((x) => x.indexOf(data.closedDesignation) === 0),
        inactiveEntries: inactiveCount(ad) + inactiveCount(ag) });
    await cancel();

    // 5. and 6. Activate refused while the designation / home department is inactive: red, the user stays inactive
    for (const c of data.activateCases) {
      const row = userRow(page, c.login);
      let seen = { found: false };
      if (await row.count()) {
        page.once('dialog', (d) => d.accept().catch(() => null));
        await fullPost(page, USERS_RX, () => row.first().locator('input[id*="btnStatus"]').click());
        const m = await readMessage(page);
        const r = await readUserRow(page, c.login);
        seen = { found: true, text: m.text, colour: m.colour, button: r.button || '' };
      }
      rec(admin, USERS, 'Activate of ' + c.login + ' (' + c.what + ' inactive): refused in red, the user stays inactive (the button still reads Activate)',
        { found: true, text: c.refusal, colour: 'red', button: 'Activate' }, seen,
        { screenshot: await t.shot(page, 'user-master-inactive-activate-' + c.login) });
    }

    // 7. and 8. A department / designation that users have is not made inactive
    for (const c of [data.departmentInUse, data.designationInUse]) {
      const address = c.page === 'department' ? DEPARTMENTS : DESIGNATIONS;
      const rx = c.page === 'department' ? /\/master\/department\.aspx/i : /\/master\/designation\.aspx/i;
      const grid = c.page === 'department' ? 'grvDepartment' : 'grvDesignation';
      const pv = await t.visit(page, address);
      let seen = { found: false };
      if (pv.kind === 'opens' && (await masterRow(page, grid, c.name).count())) {
        await fullPost(page, rx, () => masterRow(page, grid, c.name).first().locator('input[id*="btnEdit"]').click());
        await page.locator('select[id$="_ddlStatus"]').selectOption('0');
        await fullPost(page, rx, () => page.locator('input[id$="btnSave"]').click());
        const m = await readMessage(page);
        seen = { found: true, text: m.text, colour: m.colour, form: await formOpen(page) };
        if (seen.form) await fullPost(page, rx, () => page.locator('input[id$="btnCancel"]').click());
        const status = await page.evaluate((args) => {
          const txt = (el) => (el ? el.textContent.replace(/\s+/g, ' ').trim() : '');
          const tr = Array.from(document.querySelectorAll('table[id$="' + args.grid + '"] tr')).find((r) => txt(r.querySelector('[id*="lblEmployeName"]')) === args.name);
          if (!tr) return 'row missing';
          return txt(tr.querySelector('[id*="lblStatusName"]')) || 'no status';
        }, { grid, name: c.name });
        seen.statusAfter = status;
      }
      rec(admin, address, c.page + ' ' + c.name + ' made InActive while users have it: refused in red with the number and the first five names, the form stays open; still Active after Cancel',
        { found: true, text: c.refusal, colour: 'red', form: true, statusAfter: 'Active' }, seen,
        { screenshot: await t.shot(page, 'user-master-inactive-' + c.page + '-in-use') });
    }

    await t.visit(page, 'DashBoard/DashBoard.aspx');
  },
};
