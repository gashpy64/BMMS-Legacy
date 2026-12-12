// Step TM1: the top menu (MenuUserControl.ascx, ddlevelsmenu.js) opens by tap on phones and tablets and by keyboard.
// ddlevelsmenu.js opens a drop-down only on mouseover. On a phone one tap sends pointer events, then emulated
// mouseover ... click: the mouseover opened the list and the click on the same item closed it again at once (and
// jumped to href="#"). This script hooks the existing markup; ddlevelsmenu.js is not changed.
//
// Touch mode: a pointerdown or pointerup with pointerType "touch" or "pen" sets it for TouchMs (1000 ms) from that
// event; the first pointermove or pointerdown of a real mouse clears it at once. A click whose pointerType is
// "touch" or "pen" is a touch click; any other click (pointerType "mouse", empty or none) is decided by touch mode,
// because Safari on iPhone (WebKit) gives the click of a tap pointerType "mouse" (step TM2). A real mouse click
// always follows that mouse's own pointerdown, which has cleared touch mode. In touch mode:
//   - a top item's emulated mouseover, mouseout and click do not reach ddlevelsmenu; the click gets preventDefault
//     (no "#" jump) and opens or closes the item's list;
//   - a drop-down list gets only its emulated mouseover and mouseout stopped, so ddlevelsmenu's 200 ms timer cannot
//     close it; the list's click goes through untouched (the link navigates, ddlevelsmenu hides the list), and a
//     drop-down item's click never gets preventDefault.
// With a mouse nothing is stopped: hover works as before. A list opened by tap or keyboard is fitted inside the
// window (left, top, max-height, class wb-menu-scroll); whenever it is hidden, by any path, the fitting is removed,
// so a later hover opens it exactly as before. Such a list closes on a completed tap or click outside the menu (a
// touch that moves, such as the start of a page scroll, does not close it) and when the window is turned or resized
// (step TM1 C6).
//
// Keyboard: Enter or Space on a top item opens or closes its list (focus goes to the first link); Up and Down move
// in the list; Esc closes it and Tab or Shift+Tab out of it closes it, focus back on the top item. A held Enter or
// Space repeats on neither a top item nor its list (other keys repeat as before). The top items get
// aria-haspopup, aria-controls and aria-expanded (kept in step with the list, also for a hover open).

(function () {
    "use strict";

    if (!window.addEventListener || typeof ddlevelsmenu === "undefined")
        return;

    var MenuId = "ddtopmenubar";
    var TouchMs = 1000;
    var FitClass = "wb-menu-scroll";
    var MinHeight = 96;     // the smallest max-height of a fitted list (px)
    var TapSlop = 10;       // a touch that moves more than this (px) is not a tap
    var BarResize = 100;    // a height change up to this (px) is the phone's address bar, not a resize
    var touchUntil = 0;     // touch mode lasts until this time (ms)
    var passing = false;    // true while this script hands ddlevelsmenu its own mouseover
    var press = null;       // a touch or pen press outside the menu: { id, x, y }
    var sizeAtOpen = null;  // the window size when a list was fitted: { w, h }

    function now() {
        return new Date().getTime();
    }

    // The top items that own a drop-down list
    function topItems() {
        var bar = document.getElementById(MenuId);
        var out = [];
        if (!bar)
            return out;
        var links = bar.getElementsByTagName("a");
        for (var i = 0; i < links.length; i++) {
            var rel = links[i].getAttribute("rel");
            if (rel && document.getElementById(rel))
                out.push(links[i]);
        }
        return out;
    }

    function listOf(top) {
        return document.getElementById(top.getAttribute("rel"));
    }

    // ddlevelsmenu has set the list up (init ran: the list carries its menu id)
    function ready(list) {
        return list && typeof list._master !== "undefined";
    }

    function isOpen(list) {
        return list.style.visibility === "visible";
    }

    function contains(parent, node) {
        while (node) {
            if (node === parent)
                return true;
            node = node.parentNode;
        }
        return false;
    }

    // The top item whose link holds the node, or null
    function topFor(node) {
        var tops = topItems();
        for (var i = 0; i < tops.length; i++)
            if (contains(tops[i], node))
                return tops[i];
        return null;
    }

    // The top item whose drop-down list holds the node, or null
    function topOfList(node) {
        var tops = topItems();
        for (var i = 0; i < tops.length; i++)
            if (contains(listOf(tops[i]), node))
                return tops[i];
        return null;
    }

    function isTouch(e) {
        if (e.pointerType === "touch" || e.pointerType === "pen")
            return true;
        return now() < touchUntil;
    }

    // Removes the fitting of a tap or keyboard open; left and top keep the closed values ddlevelsmenu's hidemenu
    // gives them (0 and -1000px), as after a hover
    function unfit(list) {
        if (!list._tm1Fitted)
            return;
        list._tm1Fitted = false;
        list.style.maxHeight = "";
        list.scrollTop = 0;
        ddlevelsmenu.css(list, FitClass, "remove");
    }

    function closeList(list) {
        if (ready(list) && isOpen(list))
            ddlevelsmenu.hidemenu(list);
        unfit(list);
    }

    // Closes every open list but the one given
    function closeOthers(keep) {
        var tops = topItems();
        for (var i = 0; i < tops.length; i++) {
            var list = listOf(tops[i]);
            if (list !== keep)
                closeList(list);
        }
    }

    // Keeps a tap or keyboard open inside the window: under its top item, 4 px from each side, and no taller than
    // the room below the item, at least MinHeight (a long list scrolls inside, class wb-menu-scroll)
    function fit(top, list) {
        var height = window.innerHeight || document.documentElement.clientHeight;
        var rect = top.getBoundingClientRect();
        // Less room below the item than the smallest list: bring the item to the top of the window first
        if (height - rect.bottom - 8 < MinHeight && top.scrollIntoView) {
            top.scrollIntoView(true);
            rect = top.getBoundingClientRect();
        }
        var scrollX = window.pageXOffset || 0;
        var scrollY = window.pageYOffset || 0;
        var width = document.documentElement.clientWidth || window.innerWidth;
        var left = parseFloat(list.style.left);
        if (isNaN(left))
            left = rect.left + scrollX;
        left = Math.min(left, scrollX + width - list.offsetWidth - 4);
        left = Math.max(left, scrollX + 4);
        list._tm1Fitted = true;
        ddlevelsmenu.css(list, FitClass, "add");
        list.style.left = left + "px";
        list.style.top = (rect.bottom + scrollY) + "px";
        list.style.maxHeight = Math.max(MinHeight, Math.floor(height - rect.bottom - 8)) + "px";
        sizeAtOpen = { w: window.innerWidth, h: window.innerHeight };
    }

    // Closes the lists this script opened (a hover open is ddlevelsmenu's)
    function closeFitted() {
        var tops = topItems();
        for (var i = 0; i < tops.length; i++)
            if (listOf(tops[i])._tm1Fitted)
                closeList(listOf(tops[i]));
    }

    function inMenu(node) {
        return !!(topFor(node) || topOfList(node));
    }

    // Opens the list through ddlevelsmenu's own mouseover handler (its position and the "selected" class), without
    // the swipe; the fade is ended at once so nothing of the animation is left to undo the fitting
    function openList(top, list) {
        closeOthers(list);
        var swipe = ddlevelsmenu.effects.enableswipe;
        passing = true;
        try {
            ddlevelsmenu.effects.enableswipe = false;
            var over;
            if (typeof MouseEvent === "function")
                over = new MouseEvent("mouseover", { bubbles: true, cancelable: true, view: window });
            else {
                over = document.createEvent("MouseEvents");
                over.initMouseEvent("mouseover", true, true, window, 0, 0, 0, 0, 0, false, false, false, false, 0, null);
            }
            top.dispatchEvent(over);
            clearInterval(list._animatetimer);
            ddlevelsmenu.setopacity(list, 1);
            list.style.filter = "";
        }
        finally {
            ddlevelsmenu.effects.enableswipe = swipe;
            passing = false;
        }
        if (isOpen(list))
            fit(top, list);
    }

    function toggle(top) {
        var list = listOf(top);
        if (!ready(list))
            return false;
        if (isOpen(list))
            closeList(list);
        else
            openList(top, list);
        return isOpen(list);
    }

    function listLinks(list) {
        return list.getElementsByTagName("a");
    }

    // Touch mode on and off
    window.addEventListener("pointerdown", function (e) {
        if (e.pointerType === "touch" || e.pointerType === "pen")
            touchUntil = now() + TouchMs;
        else if (e.pointerType === "mouse")
            touchUntil = 0;

        // A touch or pen press outside the menu: remembered, so that its pointerup can tell a tap from a scroll
        press = null;
        if ((e.pointerType === "touch" || e.pointerType === "pen") && !inMenu(e.target))
            press = { id: e.pointerId, x: e.clientX, y: e.clientY };
    }, true);

    // A completed tap outside the menu (no more than TapSlop px of movement) closes the lists this script opened;
    // a touch the browser takes for a scroll ends in pointercancel and closes nothing
    window.addEventListener("pointerup", function (e) {
        if (e.pointerType === "touch" || e.pointerType === "pen") {
            touchUntil = now() + TouchMs;
            if (press && press.id === e.pointerId && Math.abs(e.clientX - press.x) <= TapSlop
                && Math.abs(e.clientY - press.y) <= TapSlop)
                closeFitted();
        }
        press = null;
    }, true);

    window.addEventListener("pointercancel", function () {
        press = null;
    }, true);

    window.addEventListener("pointermove", function (e) {
        if (e.pointerType === "mouse")
            touchUntil = 0;
    }, true);

    // Emulated mouseover and mouseout of the top items and of the lists never reach ddlevelsmenu in touch mode
    function onMouseOverOut(e) {
        if (passing)
            return;
        var top = topFor(e.target);
        var listTop = top ? null : topOfList(e.target);
        if (!top && !listTop)
            return;
        if (isTouch(e)) {
            e.stopPropagation();
            return;
        }
        // A real mouse on a top item: a list opened by tap or keyboard is closed (another item) or loses its
        // fitting (its own item, which ddlevelsmenu then opens as on any hover)
        if (top && e.type === "mouseover") {
            var tops = topItems();
            for (var i = 0; i < tops.length; i++) {
                var list = listOf(tops[i]);
                if (!list._tm1Fitted)
                    continue;
                if (tops[i] === top)
                    unfit(list);
                else
                    closeList(list);
            }
        }
    }
    window.addEventListener("mouseover", onMouseOverOut, true);
    window.addEventListener("mouseout", onMouseOverOut, true);

    // A tap on a top item opens or closes its list and never follows href="#", also before ddlevelsmenu has set the
    // list up; a list's click is left alone. A click outside the menu (a mouse, or a keyboard open) closes the lists
    // this script opened.
    window.addEventListener("click", function (e) {
        var top = topFor(e.target);
        if (!top) {
            if (!topOfList(e.target))
                closeFitted();
            return;
        }
        if (!isTouch(e))
            return;
        e.preventDefault();
        e.stopPropagation();
        if (ready(listOf(top)))
            toggle(top);
    }, true);

    // The phone turned or the window resized: a fitted list would be in the wrong place, so it is closed (not
    // refitted). A height change of up to BarResize px alone is the phone's address bar showing or hiding while the
    // page scrolls, and closes nothing.
    function onResize(e) {
        if (!sizeAtOpen)
            return;
        if (e.type === "orientationchange" || window.innerWidth !== sizeAtOpen.w
            || Math.abs(window.innerHeight - sizeAtOpen.h) > BarResize) {
            sizeAtOpen = null;
            closeFitted();
        }
    }
    window.addEventListener("resize", onResize, false);
    window.addEventListener("orientationchange", onResize, false);

    // Keyboard
    document.addEventListener("keydown", function (e) {
        var key = e.key;
        var top = topFor(e.target);
        if (top) {
            // A held Enter or Space: its repeated keydown would open and close the list again and again (other keys,
            // a held Tab included, repeat as before)
            if (e.repeat && (key === "Enter" || key === " " || key === "Spacebar")) {
                e.preventDefault();
                return;
            }
            if (key === "Enter" || key === " " || key === "Spacebar") {
                if (!ready(listOf(top)))
                    return;
                e.preventDefault();
                if (toggle(top)) {
                    var first = listLinks(listOf(top))[0];
                    if (first)
                        first.focus();
                }
            }
            else if (key === "Escape" || key === "Esc") {
                if (isOpen(listOf(top))) {
                    e.preventDefault();
                    closeList(listOf(top));
                }
            }
            return;
        }

        var owner = topOfList(e.target);
        if (!owner)
            return;
        var list = listOf(owner);
        var links = listLinks(list);
        var at = -1;
        for (var i = 0; i < links.length; i++)
            if (links[i] === e.target)
                at = i;
        if (at < 0)
            return;

        // The same held Enter or Space that opened the list now repeats on its first link: it must not follow it
        if (e.repeat && (key === "Enter" || key === " " || key === "Spacebar")) {
            e.preventDefault();
            return;
        }

        if (key === "ArrowDown" || key === "Down") {
            e.preventDefault();
            links[(at + 1) % links.length].focus();
        }
        else if (key === "ArrowUp" || key === "Up") {
            e.preventDefault();
            links[(at - 1 + links.length) % links.length].focus();
        }
        else if (key === "Escape" || key === "Esc") {
            e.preventDefault();
            closeList(list);
            owner.focus();
        }
        else if (key === "Tab" && ((e.shiftKey && at === 0) || (!e.shiftKey && at === links.length - 1))) {
            e.preventDefault();
            closeList(list);
            owner.focus();
        }
    }, false);

    // aria on the top items, and the clean-up of a fitted list hidden by any path (ddlevelsmenu's own hide on a
    // list click or a mouseout included)
    function setUp() {
        var tops = topItems();
        for (var i = 0; i < tops.length; i++) {
            var top = tops[i];
            var list = listOf(top);
            top.setAttribute("aria-haspopup", "true");
            top.setAttribute("aria-controls", list.id);
            top.setAttribute("aria-expanded", isOpen(list) ? "true" : "false");
            if (typeof MutationObserver === "function") {
                (function (top, list) {
                    new MutationObserver(function () {
                        var open = isOpen(list);
                        if (top.getAttribute("aria-expanded") !== (open ? "true" : "false"))
                            top.setAttribute("aria-expanded", open ? "true" : "false");
                        if (!open)
                            unfit(list);
                    }).observe(list, { attributes: true, attributeFilter: ["style"] });
                })(top, list);
            }
        }
    }

    if (document.readyState === "loading")
        document.addEventListener("DOMContentLoaded", setUp, false);
    else
        setUp();
})();
