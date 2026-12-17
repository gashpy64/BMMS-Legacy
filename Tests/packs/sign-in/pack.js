'use strict';
/*
  sign-in - the sign-in rules of step SP1 (database step 63).

  The rules are in README.md (this folder). In short:
    0. Before any change: qa_lock signs in to the Dashboard and qa_mustchg lands on the change-password page, as
       the fixture has them. Otherwise one of them was left changed (by an earlier pack of this run: the runner
       restores BMMS_Quality before every run) and the pack stops with a failed check, changing nothing.
    1. A browser with a made-up session cookie signs in: the answer expires it and the session id after the
       sign-in is another; the cookies are HttpOnly (the one-time sign-in cookie also SameSite=Lax); on http (the
       site copy) no cookie is Secure.
    2. One text for every failed sign-in: a login that is no user, a wrong password, a wrong password for an
       inactive account. It never says which.
    2b. qa_lock on Change Password: 5 wrong old passwords, then the right one: the same text, nothing changed;
       the sign-in then meets the pause (done before 3: one reset, one mail).
    3. qa_lock: 5 wrong passwords in a row, then the right one: still the same text (sign-in paused).
    4. The Admin opens Reset Password for qa_lock: the user details say the sign-in is paused; the reset is done.
    5. qa_lock signs in with the default password: the change-password page, and no other page opens (the
       Dashboard and User Master both end on it). A wrong old password is refused by the server.
    6. qa_lock chooses its fixture password again: the sign-in page with "Your password was changed. Sign in
       with your new password."; signing in with it reaches the Dashboard.
    7. qa_mustchg (marked by the fixture) lands on the change-password page and cannot open the Dashboard.
    8. Finally (also after a failure): qa_lock is put back (Admin reset and a change to its fixture password, as
       in 4 to 6) when it does not reach the Dashboard; qa_mustchg is not changed by the pack. The two must read
       as at the start; one that does not is a failed check that names it.

  It writes: failed sign-in rows (Sign_In_Failure), one pause and one reset of qa_lock and its change back to
  the same password. Run it as the last pack of a run, or before session-check.
*/

const DASH = 'DashBoard/DashBoard.aspx';
const SIGNIN = 'Default.aspx';
const CHANGE_FIRST = 'ChangePasswordFirst.aspx';
const RESET = 'Master/ResetPassword.aspx';
const CHANGE_OWN = 'Master/ChangePassword.aspx';
const USERS = 'Master/User.aspx';
const SESSION_COOKIE = 'ASP.NET_SessionId';
const SIGNIN_COOKIE = 'BMMS_SignIn';
// The texts of the product (BMMS/Default.aspx.cs, ChangePasswordFirst.aspx.cs, Master/ResetPassword.aspx.cs)
const FAILED_TEXT = 'The user ID or password is not correct. '
  + 'After 5 failed tries in a row, sign-in is paused for 15 minutes.';
const CHANGED_TEXT = 'Your password was changed. Sign in with your new password.';
const OLD_WRONG_TEXT = 'Please enter the correct old password.';
const PAUSED_PREFIX = 'Paused after 5 failed tries, until ';
const RESET_PREFIX = 'The password was reset to the default password';
// The product's default password (BMMSBAL/Common.cs, DefaultPassword): what Reset Password gives an account. It
// is in the product code, not a secret of the tester; the pack types it only for qa_lock after its reset.
const DEFAULT_PASSWORD = 'gashpy@123';
const NO_USER = 'qa_nouser';

const pathOf = (page) => { try { return new URL(page.url()).pathname; } catch (e) { return ''; } };
const isPage = (page, address) => pathOf(page).toLowerCase().endsWith('/' + address.toLowerCase());
const statusOf = (page) => { try { return new URL(page.url()).searchParams.get('status') || ''; } catch (e) { return ''; } };

async function pageMessage(page) {
  return page.evaluate(() => {
    const span = document.querySelector('[id$="spanErrLogin"]');
    return span ? span.textContent.replace(/\s+/g, ' ').trim() : '';
  }).catch(() => '');
}

async function cookieOf(page, name) {
  const all = await page.context().cookies();
  return all.find((x) => x.name === name) || null;
}

// The Set-Cookie lines of one answer, for the cookies named
async function setCookies(response, name) {
  if (!response) return [];
  return (await response.headersArray()).filter((h) => h.name.toLowerCase() === 'set-cookie')
    .map((h) => h.value).filter((v) => v.indexOf(name + '=') === 0);
}

// Opens the sign-in page and signs in. Returns where the browser ended, the message and the answer to the POST.
async function tryLogin(t, page, login, password) {
  await t.visit(page, SIGNIN);
  await page.locator('[id$="txtLoginName"]').fill(login);
  await page.locator('[id$="txtPassword"]').fill(password);
  const [post] = await Promise.all([
    page.waitForResponse((r) => /\/default\.aspx/i.test(r.url()) && r.request().method() === 'POST', { timeout: 60000 }),
    page.locator('[id$="btnLogin"]').click(),
  ]);
  // The button is in an UpdatePanel: a correct sign-in answers the POST with 200 and a redirect the page script
  // follows (to Default.aspx with its one-time key, then on to its page); a refused one shows the message. Wait for
  // whichever comes first: the address leaving Default.aspx, or the message showing (30 s if neither happens). Any,
  // not race: a wait broken by the page moving on must not end the wait early.
  await Promise.any([
    page.waitForURL((u) => !/\/default\.aspx$/i.test(new URL(u).pathname), { timeout: 30000 }),
    page.waitForFunction(() => {
      const span = document.querySelector('[id$="spanErrLogin"]');
      return !!span && span.getClientRects().length > 0 && span.textContent.trim() !== '';
    }, null, { timeout: 30000 }),
  ]).catch(() => null);
  await page.waitForLoadState('domcontentloaded').catch(() => null);
  return { path: pathOf(page), message: await pageMessage(page), post };
}

async function fresh(t) {
  return t.anonymousPage();
}

async function signedInTo(t, login, password) {
  const s = await fresh(t);
  try {
    const r = await tryLogin(t, s.page, login, password);
    return { where: isPage(s.page, DASH) ? 'dashboard' : isPage(s.page, CHANGE_FIRST) ? 'change-first' : isPage(s.page, SIGNIN) ? 'signin' : r.path, message: r.message };
  } finally {
    await t.visit(s.page, 'Logout.aspx').catch(() => null);
    await s.context.close().catch(() => null);
  }
}

// The Admin resets qa_lock's password on Reset Password; returns the user details text and the message
async function adminReset(t, admin, login) {
  const v = await t.visit(admin, RESET);
  if (v.kind !== 'opens') throw new Error('Reset Password did not open for the Admin (' + v.kind + ')');
  const select = admin.locator('select[id$="ddlLoginUser"]');
  const value = await select.evaluate((el, l) => {
    const o = Array.from(el.options).find((x) => x.textContent.indexOf('(' + l + ')') >= 0);
    return o ? o.value : '';
  }, login);
  if (!value) throw new Error(login + ' is not in the Reset Password list');
  await Promise.all([
    admin.waitForResponse((r) => /resetpassword\.aspx/i.test(r.url()) && r.request().method() === 'POST', { timeout: 60000 }),
    select.selectOption(value),
  ]);
  await admin.locator('[id$="btnResetPassword"]').waitFor({ state: 'visible', timeout: 30000 });
  const details = (await admin.locator('select[id$="ddlLoginUser"] ~ .wb-field-full').first().innerText().catch(() => '')).replace(/\s+/g, ' ').trim();
  admin.once('dialog', (d) => d.accept().catch(() => null));
  await Promise.all([
    admin.waitForResponse((r) => /resetpassword\.aspx/i.test(r.url()) && r.request().method() === 'POST', { timeout: 90000 }),
    admin.locator('[id$="btnResetPassword"]').click(),
  ]);
  await admin.waitForFunction(() => {
    const s = document.querySelector('[id$="spanErrLogin"]');
    return s && s.textContent.trim() !== '';
  }, null, { timeout: 30000 }).catch(() => null);
  return { details, message: await pageMessage(admin) };
}

// On ChangePasswordFirst: old, new, confirmation; returns where the browser ended and the message
async function changeFirst(page, oldPassword, newPassword) {
  await page.locator('[id$="txtOldPassword"]').fill(oldPassword);
  await page.locator('[id$="txtNewPassword"]').fill(newPassword);
  await page.locator('[id$="txtConfirmPassword"]').fill(newPassword);
  await Promise.all([
    page.waitForResponse((r) => /changepasswordfirst\.aspx/i.test(r.url()) && r.request().method() === 'POST', { timeout: 60000 }),
    page.locator('[id$="btnChangePwd"]').click(),
  ]);
  await page.waitForLoadState('domcontentloaded');
  await page.waitForURL((u) => !/changepasswordfirst\.aspx$/i.test(new URL(u).pathname), { timeout: 5000 }).catch(() => null);
  return { path: pathOf(page), status: statusOf(page), message: await pageMessage(page) };
}

// On Change Password (signed in): old, new, confirmation; returns the message and where the browser is. The message
// box is emptied first, so the text read is the answer to this submit.
async function changeOwn(page, oldPassword, newPassword) {
  await page.locator('[id$="txtOldPassword"]').fill(oldPassword);
  await page.locator('[id$="txtNewPassword"]').fill(newPassword);
  await page.locator('[id$="txtConfirmPassword"]').fill(newPassword);
  await page.evaluate(() => { const s = document.querySelector('[id$="spanErrLogin"]'); if (s) s.textContent = ''; });
  await Promise.all([
    page.waitForResponse((r) => /changepassword\.aspx/i.test(r.url()) && r.request().method() === 'POST', { timeout: 60000 }),
    page.locator('[id$="btnChangePwd"]').click(),
  ]);
  await page.waitForLoadState('domcontentloaded').catch(() => null);
  await page.waitForFunction(() => {
    const s = document.querySelector('[id$="spanErrLogin"]');
    return !!s && s.textContent.trim() !== '';
  }, null, { timeout: 30000 }).catch(() => null);
  return { path: pathOf(page), message: await pageMessage(page) };
}

// A made-up session id in the form ASP.NET gives (24 characters of a-z and 0-5)
function madeUpSessionId() {
  const chars = 'abcdefghijklmnopqrstuvwxyz012345';
  let id = '';
  for (let i = 0; i < 24; i++) id += chars[Math.floor(Math.random() * chars.length)];
  return id;
}

// Puts qa_lock back to the fixture's state: the Admin resets it, it signs in with the default password and
// chooses its fixture password again (which signs it out)
async function restoreLock(t, admin, lock) {
  await adminReset(t, admin, lock.login);
  const s = await fresh(t);
  try {
    await tryLogin(t, s.page, lock.login, DEFAULT_PASSWORD);
    if (!isPage(s.page, CHANGE_FIRST)) throw new Error('after the reset, ' + lock.login + ' did not land on the change-password page');
    await changeFirst(s.page, DEFAULT_PASSWORD, lock.password);
  } finally {
    await s.context.close().catch(() => null);
  }
}

module.exports = {
  title: 'Sign-in: one failure text, pause after 5 failed tries, the forced password change, a new session id, cookie flags',
  async run(t) {
    const acc = t.creds.accounts;
    const lock = acc.lock; const must = acc.mustchange; const inactive = acc.inactive;
    const rec = (role, title, expected, seen, extra) => {
      const e = JSON.stringify(expected); const s = JSON.stringify(seen);
      return t.record(Object.assign({ title, role, address: SIGNIN, expected: e, seen: s, pass: e === s }, extra || {}));
    };

    // 0. As the fixture has them, or nothing is changed
    const startLock = await signedInTo(t, lock.login, lock.password);
    const startMust = await signedInTo(t, must.login, must.password);
    rec('lock', 'Before any change: qa_lock signs in to the Dashboard and qa_mustchg lands on the change-password page (an account left changed by an earlier pack of this run fails here)',
      { lock: 'dashboard', mustchange: 'change-first' }, { lock: startLock.where, mustchange: startMust.where },
      { detail: 'qa_lock: ' + startLock.message + ' | qa_mustchg: ' + startMust.message });
    if (startLock.where !== 'dashboard' || startMust.where !== 'change-first') return;

    const admin = await t.session('admin');
    let lockTouched = false;
    try {
      // 1. A new session id at sign-in; the cookie flags
      {
        // The fixation case (owner 2026-12-08): the browser comes with a made-up ASP.NET_SessionId
        const s = await fresh(t);
        const planted = madeUpSessionId();
        await t.visit(s.page, SIGNIN);
        await s.context.addCookies([{ name: SESSION_COOKIE, value: planted, url: new URL(s.page.url()).origin + '/', httpOnly: true, sameSite: 'Lax' }]);
        const before = await cookieOf(s.page, SESSION_COOKIE);
        const r = await tryLogin(t, s.page, lock.login, lock.password);
        const after = await cookieOf(s.page, SESSION_COOKIE);
        const keyLines = await setCookies(r.post, SIGNIN_COOKIE);
        const expiredLines = await setCookies(r.post, SESSION_COOKIE);
        rec('lock', 'qa_lock signs in from a browser with a made-up ASP.NET_SessionId: the Dashboard, with a session id other than the made-up one',
          { planted: true, dashboard: true, newCookie: true, differs: true },
          { planted: !!before && before.value === planted, dashboard: isPage(s.page, DASH), newCookie: !!after, differs: !!after && after.value !== planted },
          { detail: before ? (before.value === planted ? 'the sign-in page kept the made-up session cookie' : 'the sign-in page replaced the made-up session cookie') : 'the made-up session cookie was not sent' });
        rec('lock', 'The answer to a correct sign-in: the one-time sign-in cookie is HttpOnly and SameSite=Lax, and the made-up session cookie is expired',
          { signInCookie: 1, httpOnly: true, sameSiteLax: true, sessionCookieExpired: true },
          { signInCookie: keyLines.length, httpOnly: keyLines.length === 1 && /;\s*HttpOnly/i.test(keyLines[0]),
            sameSiteLax: keyLines.length === 1 && /;\s*SameSite=Lax/i.test(keyLines[0]),
            sessionCookieExpired: expiredLines.some((l) => /expires=[^;]*2000/i.test(l)) });
        const cookies = await s.page.context().cookies();
        rec('lock', 'After the sign-in every cookie of the site is HttpOnly; on http (the site copy) none is Secure',
          { allHttpOnly: true, noneSecure: true, signInCookieLeft: false },
          { allHttpOnly: cookies.length > 0 && cookies.every((c) => c.httpOnly), noneSecure: cookies.every((c) => !c.secure),
            signInCookieLeft: cookies.some((c) => c.name === SIGNIN_COOKIE) },
          { detail: cookies.map((c) => c.name + (c.httpOnly ? ' HttpOnly' : '') + (c.secure ? ' Secure' : '') + ' ' + c.sameSite).join('; ') });
        await t.visit(s.page, 'Logout.aspx').catch(() => null);
        await s.context.close().catch(() => null);
      }

      // 2. One text for every failure
      {
        const s = await fresh(t);
        const noUser = await tryLogin(t, s.page, NO_USER, lock.password);
        const wrongInactive = await tryLogin(t, s.page, inactive.login, lock.password + 'x');
        rec('anonymous', 'A login that is no user, and a wrong password for an inactive account: the same text, on the sign-in page',
          { noUser: FAILED_TEXT, inactiveWrong: FAILED_TEXT, onSignin: true },
          { noUser: noUser.message, inactiveWrong: wrongInactive.message, onSignin: isPage(s.page, SIGNIN) },
          { screenshot: await t.shot(s.page, 'one-failure-text') });
        await s.context.close().catch(() => null);
      }

      // 2b. (owner 2026-12-08) Change Password: 5 wrong old passwords pause sign-in; then the right old password gets
      // the same text and nothing is changed; the sign-in with the right password then meets the pause. Done before 3:
      // the one Admin reset of step 4 ends this pause (one reset, one mail in the run).
      {
        lockTouched = true;
        const s = await fresh(t);
        try {
          await tryLogin(t, s.page, lock.login, lock.password);
          const opened = await t.visit(s.page, CHANGE_OWN);
          const tryNew = lock.password + 'Z7';
          const texts = [];
          for (let i = 0; i < 5; i++) texts.push((await changeOwn(s.page, lock.password + 'x' + i, tryNew)).message);
          const right = await changeOwn(s.page, lock.password, tryNew);
          rec('lock', 'Change Password: 5 wrong old passwords each get "' + OLD_WRONG_TEXT + '"; then the right old password gets it too and nothing is changed (the page stays, no success text)',
            { opened: 'opens', wrong: [OLD_WRONG_TEXT, OLD_WRONG_TEXT, OLD_WRONG_TEXT, OLD_WRONG_TEXT, OLD_WRONG_TEXT], right: OLD_WRONG_TEXT, stays: true },
            { opened: opened.kind, wrong: texts, right: right.message, stays: isPage(s.page, CHANGE_OWN) },
            { address: CHANGE_OWN, screenshot: await t.shot(s.page, 'change-password-paused') });
        } finally {
          await t.visit(s.page, 'Logout.aspx').catch(() => null);
          await s.context.close().catch(() => null);
        }
        const paused = await signedInTo(t, lock.login, lock.password);
        rec('lock', 'After the 5 wrong old passwords the right password at the sign-in gets the failure text (the tries counted toward the pause)',
          { where: 'signin', message: FAILED_TEXT }, { where: paused.where, message: paused.message });
      }

      // 3. Five wrong passwords, then the right one: paused, the same text
      {
        lockTouched = true;
        const s = await fresh(t);
        const texts = [];
        for (let i = 0; i < 5; i++) texts.push((await tryLogin(t, s.page, lock.login, lock.password + 'x' + i)).message);
        const right = await tryLogin(t, s.page, lock.login, lock.password);
        rec('lock', 'qa_lock: 5 wrong passwords in a row each get the same text; then the right password gets it too (sign-in paused) and stays on the sign-in page',
          { wrong: [FAILED_TEXT, FAILED_TEXT, FAILED_TEXT, FAILED_TEXT, FAILED_TEXT], right: FAILED_TEXT, onSignin: true },
          { wrong: texts, right: right.message, onSignin: isPage(s.page, SIGNIN) },
          { screenshot: await t.shot(s.page, 'paused-same-text') });
        await s.context.close().catch(() => null);
      }

      // 4. The Admin sees the pause on Reset Password and resets
      {
        // The reset sends a mail; the site copy has no mail server: the one error-log entry this writes is declared
        const endExpected = t.expectMailRefusedEntry('sign-in step 4: Reset Password for ' + lock.login);
        let r;
        try { r = await adminReset(t, admin, lock.login); } finally { endExpected(); }
        rec('admin', 'Reset Password for qa_lock: the user details say the sign-in is paused; the reset is done (the mail line may say it was not sent: the site copy has no mail server)',
          { paused: true, reset: true },
          { paused: r.details.indexOf(PAUSED_PREFIX) >= 0, reset: r.message.indexOf(RESET_PREFIX) === 0 },
          { address: RESET, detail: r.details + ' | ' + r.message, screenshot: await t.shot(admin, 'reset-paused-user') });
      }

      // 5. The default password leads to the change-password page only
      const s = await fresh(t);
      try {
        await tryLogin(t, s.page, lock.login, DEFAULT_PASSWORD);
        const landed = isPage(s.page, CHANGE_FIRST);
        const dash = await t.visit(s.page, DASH);
        const dashOn = isPage(s.page, CHANGE_FIRST);
        const users = await t.visit(s.page, USERS);
        const usersOn = isPage(s.page, CHANGE_FIRST);
        rec('lock', 'qa_lock signs in with the default password after the reset: the change-password page; the Dashboard and User Master both end on it',
          { landed: true, dashboard: true, userMaster: true },
          { landed, dashboard: dashOn, userMaster: usersOn },
          { address: CHANGE_FIRST, detail: 'Dashboard: ' + dash.kind + ' ' + dash.path + '; User Master: ' + users.kind + ' ' + users.path,
            screenshot: await t.shot(s.page, 'change-first-only') });
        const wrongOld = await changeFirst(s.page, lock.password, lock.password);
        rec('lock', 'A wrong old password on the change-password page: refused by the server ("' + OLD_WRONG_TEXT + '"), the page stays',
          { message: OLD_WRONG_TEXT, stays: true }, { message: wrongOld.message, stays: isPage(s.page, CHANGE_FIRST) }, { address: CHANGE_FIRST });

        // 6. The fixture password again: signed out, then a sign-in with it reaches the Dashboard
        const done = await changeFirst(s.page, DEFAULT_PASSWORD, lock.password);
        rec('lock', 'qa_lock chooses its password: the sign-in page with "' + CHANGED_TEXT + '"',
          { signin: true, status: 'pwchanged', message: CHANGED_TEXT },
          { signin: isPage(s.page, SIGNIN), status: done.status, message: done.message },
          { address: CHANGE_FIRST, screenshot: await t.shot(s.page, 'password-changed') });
        const back = await t.visit(s.page, DASH);
        rec('lock', 'After the change the old session has ended: the Dashboard sends the browser to the sign-in page',
          'signin', back.kind, { address: DASH });
      } finally {
        await s.context.close().catch(() => null);
      }
      const again = await signedInTo(t, lock.login, lock.password);
      rec('lock', 'qa_lock signs in with the chosen password: the Dashboard', 'dashboard', again.where, { detail: again.message });

      // 7. qa_mustchg: the change-password page only
      {
        const m = await fresh(t);
        await tryLogin(t, m.page, must.login, must.password);
        const landed = isPage(m.page, CHANGE_FIRST);
        const intro = (await m.page.locator('.wb-help').first().innerText().catch(() => '')).replace(/\s+/g, ' ').trim();
        await t.visit(m.page, DASH);
        rec('mustchange', 'qa_mustchg (must change the password) signs in: the change-password page with its intro line; the Dashboard ends on it',
          { landed: true, intro: true, dashboard: true },
          { landed, intro: /^Choose a new password before you continue\./.test(intro), dashboard: isPage(m.page, CHANGE_FIRST) },
          { address: CHANGE_FIRST, detail: intro });
        await t.visit(m.page, 'Logout.aspx').catch(() => null);
        await m.context.close().catch(() => null);
      }
    } finally {
      // 8. Put qa_lock back when it does not reach the Dashboard; qa_mustchg is never changed by the pack
      const problems = [];
      let endLock = await signedInTo(t, lock.login, lock.password).catch(() => ({ where: 'error' }));
      if (lockTouched && endLock.where !== 'dashboard') {
        try { await restoreLock(t, admin, lock); } catch (e) { problems.push(lock.login + ': ' + String(e.message || e).split('\n')[0].slice(0, 160)); }
        endLock = await signedInTo(t, lock.login, lock.password).catch(() => ({ where: 'error' }));
      }
      const endMust = await signedInTo(t, must.login, must.password).catch(() => ({ where: 'error' }));
      rec('lock', 'Finally: qa_lock signs in to the Dashboard and qa_mustchg lands on the change-password page, as at the start (an account left changed is named here)',
        { lock: 'dashboard', mustchange: 'change-first', problems: [] }, { lock: endLock.where, mustchange: endMust.where, problems });
    }
  },
};
