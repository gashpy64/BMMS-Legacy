# Page assets pack (step UN6e)

The pack proves on every run that each local stylesheet link of the pages visited carries the version stamp of its
file (`?v=` and the first 8 hex characters, lower case, of the SHA-256 of the file; BMMS\AssetVersion.cs, owner
decision UN6e R30), and that the Dashboard of the Controller keeps its ViewState small (R29: the lists are not kept
in ViewState). Since step TM1 it also proves the stamp on the menu script's link, and since step SX1 on the link of
`JScript/Validation.js` (the sign-in page and both master pages), and since step SX5 on the link of
`JScript/AsyncPostBackError.js` (the same three pages). Database\README.md, sections
"Step UN6e" and "Step TM1", have the rules.

## Files

| File | What | Who changes it |
|---|---|---|
| `expected.json` | `pages`: the role, the address and the local stylesheets of each page, in the order of the page (MainMaster.css is linked twice by both master pages, so it is listed twice). `scripts`: the role, the address and one local script whose link must carry the stamp (step TM1; three rows for `JScript/Validation.js` since step SX1 and three for `JScript/AsyncPostBackError.js` since step SX5). `viewState`: the role, the address and the largest `__VIEWSTATE` allowed, in characters of the field as first loaded. | The owner, or Claude on the owner's instruction (the build report lists it under "expectations changed"). Never the tester. |
| `pack.js` | The checks. | Claude, in a reviewed step. |

## The checks

1. One check per page of `pages` (ten): the page opens, and its local stylesheet links (`<link rel="stylesheet">`
   on this site whose path ends in `.css`) are exactly the files listed, in order, each with `?v=` and the stamp of
   that file in `Tests\_site`. The expected stamps are computed by the pack from the site copy, so a changed
   stylesheet needs no change of `expected.json`; a stylesheet added to or removed from a page does. The AJAX
   toolkit's calendar stylesheet (`WebResource.axd?d=...&t=...`, on pages with a date box) is a handler with its own
   stamp, not a file, and is not counted. A link to another host is not counted (there is none).
2. One check per row of `scripts` (seven): the page opens and has exactly one `<script src>` on this site for the
   file, ending with `?v=` and the stamp of that file in `Tests\_site`. Step TM1: the Dashboard of the Controller and
   `JScript/bmms-menu-touch.js` (BMMS\AssetVersion.cs `Url`, owner decision TM1 C4). Step SX1 (owner A1):
   `JScript/Validation.js`, a ScriptManager script stamped by `AssetVersion.StampScript` (the SP2 rule), on the
   sign-in page (anonymous), the Dashboard of the Controller (Main.Master) and "Change Password" at the first
   sign-in (MainNoMenu.Master). Step SX5 (T6): `JScript/AsyncPostBackError.js`, the other ScriptManager script
   stamped by `AssetVersion.StampScript`, on the same three pages. Other scripts are not counted.
3. One check per row of `viewState` (one): the Dashboard of the Controller (qa_ctrl) as first loaded has a
   `__VIEWSTATE` of at most `maxBytes` characters.

## The limit

`maxBytes` is 12,900 (owner decision 2026-11-18): the fixture value the tester saw for qa_ctrl with step UN6e, 10,312
characters (run 2026-11-18_121946, after the other packs), plus about 25 percent. The first limit, 9,800, came from a
copy of BMMS_Test (7,788 plus 25 percent) and was too low for the fixture, whose Dashboard is larger.

The limit catches the stored Action Items table coming back: the code before UN6e (commit dbc48ca), measured on a
scratch build against a copy of the tester's baseline with the fixture dates set, gives 24,288 characters for the same
page and account; this step's build on that copy gives 10,712. (Stage B, the row state of the grids, is not built:
owner decision.) For scale: on a copy of BMMS_Test filled to about one year of use the Controller's Dashboard was
899,196 characters before UN6e and 21,908 after.

## The data

The fixture (Tests\fixture). The pack changes no data: it only opens pages. The first-sign-in password page
(ChangePasswordFirst.aspx) is opened, not submitted; it is the one page of the second master page (MainNoMenu.Master).
