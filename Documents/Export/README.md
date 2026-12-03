# Document Exports

- Title: Document Exports
- Audience: Gashpy Software (internal)
- Shipped: No
- Applies to: SY1 (header: the Commit field); the text user-ud1a
- Commit: cc84676
- Last updated by: SY1, based on cc84676 (Commit and Verified against; the text unchanged); WF2a, based on 021e946
- Status: Draft
- Verified against: for SY1: .gitignore (lines 68 to 70: Documents/Export/* ignored, this file kept), Documents/README.md ("Checks and export": the command and the folder `Documents/Export/<label>/`)
- To confirm:

Exports are made per release with `pwsh -File Documents/_build/Export-Documents.ps1` and land in
`Documents/Export/<label>/`. Everything in this folder except this file is ignored by git.
