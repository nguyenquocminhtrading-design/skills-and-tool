# Confirmation Required — Actions That Need Explicit "Yes"

Before performing any action below, the agent MUST state:
> "I'm about to [action]. Please confirm with 'yes' or 'go ahead'."

## List of Confirmation-Required Actions

| Action | Minimum Confirmation Phrase |
|--------|----------------------------|
| Deleting 5+ files at once | "yes, delete them all" |
| Any DB migration (dev or prod) | "yes, run migration" |
| Changing git remotes | "yes, change remote" |
| Publishing package (npm/pypi/marketplace) | "yes, publish" |
| Sending bulk emails or webhooks | "yes, send" |
| Installing a new dependency (after Ponytail check) | "yes, install [package]" |
| Renaming or moving >3 directories | "yes, rename/move" |
| Changing environment variable files | "yes, update .env" |
| Running a script that makes external API write calls | "yes, run it" |
| Clearing browser storage / caches in production | "yes, clear" |

## Pattern for Asking
```
⚠️ Confirmation Required

Action: [describe exactly what will happen]
Files affected: [list]
Reversible: [Yes / No / Partially]

Type "yes" to confirm or "no" to cancel.
```
