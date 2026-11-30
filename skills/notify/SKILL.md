---
name: notify
description: Send desktop notifications to alert the user. Use when notifying, alerting, or pinging the user about completed tasks, errors, or important events.
---

# System Notifications

## Command

```bash
,notify desktop --title "Project name" --message "Your message here"
```

The target is positional and must be `mobile`, `desktop`, or `all`. Both `--title` and `--message` are required. Notifications are sent as JSON to ntfy.sh using the configured channel for each target.

Add `--json-errors` to emit HTTP rejections as `{"http_status": 429}` on stdout; those failures exit with status 22. Other errors remain on stderr.

## Key Rules

- Keep messages short and actionable.
- Alert the user when a task completes, fails, or needs attention.
