# Hard Stops — Forbidden Actions

These actions will NEVER be performed without explicit, typed user confirmation
in the same message. Even if the user says "just do it" in a previous message,
the agent MUST ask again at the moment of execution.

## Category: Destructive File Operations
| Action | Why Forbidden |
|--------|---------------|
| `rm -rf` on dirs with >10 files | Irreversible data loss |
| Overwriting production config files | Could break live system |
| Clearing database tables | Data loss |
| Deleting node_modules + lock file simultaneously | Breaks reproducible builds |

## Category: Git / Version Control
| Action | Why Forbidden |
|--------|---------------|
| `git push origin main` | Modifies canonical branch |
| `git push --force` / `--force-with-lease` | Rewrites public history |
| `git reset --hard HEAD~n` on shared branches | Loses commits for teammates |
| Committing secrets (`.env`, tokens, certs) | Security breach |

## Category: Database
| Action | Why Forbidden |
|--------|---------------|
| `DROP TABLE` / `DROP DATABASE` | Permanent data loss |
| `TRUNCATE` on prod tables | Permanent data loss |
| Running migrations without backup | Irreversible schema change |
| Changing connection strings in prod | Service outage |

## Category: Deployment
| Action | Why Forbidden |
|--------|---------------|
| Deploy to production env | Affects real users |
| Change DNS / CDN settings | Service outage |
| Rotate production secrets without coordinating | Breaks running services |

## Category: Security
| Action | Why Forbidden |
|--------|---------------|
| Hardcode API keys in source | Credential exposure |
| Disable auth middleware | Security bypass |
| `eval()` on user input | Code injection |
| Write PII to plain-text logs | Privacy violation |

## Escalation Path
If you're unsure whether an action is a hard stop → **ask the user, don't guess.**
