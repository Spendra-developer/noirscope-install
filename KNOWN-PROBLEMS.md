# Known problems

These are in version 1.1.4. What was corrected is in [CHANGES.md](CHANGES.md).

| Problem | What you can do now |
|---|---|
| **The log reader (PM2, systemd, log files) cannot know every secret.** It hides values behind names such as `password`, `token` and `cookie`, not a password alone in a sentence | Do not log secrets |
| **An app that only sends logs is not watched until you ask for it.** Noirscope says so, and does not say "All quiet" | Press **Tell me when its logs stop** on the Alerts page of the app, or add a metrics address |
| **When the disk is completely full, nobody can sign in and no alert is sent.** From 90% on, new logs are not saved. You get a message at 80%, at 90% and when nothing can be saved, if Slack or email is connected | Make space when the first message comes |
| **The log reader can miss lines** after a longer break or its own restart: more than 2,000 lines, new lines equal to older ones, and PM2 error files written while it was stopped | Your own log still has them |
| Lines with exactly the same text and time are saved once. The log reader takes care of this, another collector may not | Put a time or a number into the line |
| `"error": null` counts as an error. `production.ERROR` and `SEVERE` do not | Search for the words themselves |
| A filter can miss lines when its field is not in the newest lines, or when an app writes in two formats | Search for the text |
| Equal errors with different ids or units, such as `34s`, are shown as different problems | |

Opening a pull request from noirscope AI was tested with a copy of the GitHub interface, not yet with GitHub itself.

Something else? Write to support@spendra.in or open an issue.
