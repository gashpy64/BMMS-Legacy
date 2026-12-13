// Step E1: a failed UpdatePanel postback is shown in the message bar of the page (div#wbAsyncError in
// Main.Master, MainNoMenu.Master and Default.aspx) instead of only in the browser console. The server has
// already written the error to the error log (Utilities.LogAsyncPostBackError) and sends only a fixed text,
// so no exception text reaches the browser. Never uses alert or confirm.
//
// A page's own endRequest handler added in Sys.Application.add_init (Reset Database) runs before this one;
// when it calls args.set_errorHandled(true), this one does nothing. A page that adds its own handler later
// must check args.get_errorHandled() itself.

(function () {
    // Step SX10 (W2): no word of the error log. The master pages set window.bmmsServerErrorText to this text with the
    // ending of the reader's role (Utilities.ServerErrorBarText); without it (the sign-in page) "tell your Admin".
    // Step SX10 (G2): the timeout text the same way, through window.bmmsTimeoutText (Utilities.TimeoutBarText),
    // set in the same script block
    var ServerErrorText = "This action could not be completed because of an error on the server. Reload the page and check what was saved, then try again. If it happens again, tell your Admin.";
    var TimeoutText = "The server did not answer in time. Reload the page and check what was saved, then try again. If it happens again, tell your Admin.";
    // Step SP2: a form field refused by request validation (Global.asax answers with code 400; the same text as
    // Utilities.RequestValidationMessage)
    var RequestValidationText = "Nothing was saved. The text contains characters that are not allowed, such as < or &#. Remove them and save again.";

    function showMessage(text) {
        var bar = document.getElementById("wbAsyncError");
        if (!bar)
            return;
        // The text replaces whatever the bar showed before: one message, never two
        while (bar.firstChild)
            bar.removeChild(bar.firstChild);
        bar.appendChild(document.createTextNode(text));
        bar.style.display = "block";
    }

    function hideMessage() {
        var bar = document.getElementById("wbAsyncError");
        if (bar)
            bar.style.display = "none";
    }

    function onBeginRequest(sender, args) {
        hideMessage();
    }

    function onEndRequest(sender, args) {
        var error = args.get_error();
        if (error == null || args.get_errorHandled())
            return;

        args.set_errorHandled(true);
        if (error.name == "Sys.WebForms.PageRequestManagerTimeoutException")
            showMessage(typeof (window.bmmsTimeoutText) == "string" ? window.bmmsTimeoutText : TimeoutText);
        else if (error.name == "Sys.WebForms.PageRequestManagerServerErrorException" && error.httpStatusCode == 400
                 && String(error.message).indexOf(RequestValidationText) >= 0)
            showMessage(RequestValidationText);
        else
            showMessage(typeof (window.bmmsServerErrorText) == "string" ? window.bmmsServerErrorText : ServerErrorText);

        // The error name only, for whoever looks at the console; the message stays on the server
        if (window.console && window.console.error)
            window.console.error("Partial postback failed: " + error.name);
    }

    if (typeof (Sys) == "undefined")
        return;

    // Sys.Application "load" fires again after every partial postback: register the handlers once per page
    Sys.Application.add_load(function () {
        if (window.bmmsAsyncErrorHandlersAdded)
            return;
        window.bmmsAsyncErrorHandlersAdded = true;

        var prm = Sys.WebForms.PageRequestManager.getInstance();
        prm.add_beginRequest(onBeginRequest);
        prm.add_endRequest(onEndRequest);
    });
})();

if (typeof (Sys) != "undefined")
    Sys.Application.notifyScriptLoaded();
