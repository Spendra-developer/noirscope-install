# Known problems

These were found in version 1.1.2. Older versions can have them too.

| Problem | What you can do now |
|---|---|
| **The log reader (PM2, systemd, log files) does not hide every password.** It can miss `password: hunter2`, `password=...` at the start of a line, and cookies | Do not send logs that contain secrets. If it happened, change those passwords |
| **An app that only sends logs is not watched.** The page can say "All quiet" although the app is down | Add the alert **Its logs stop**, or a metrics address |
| **When the disk is full, alerts can stop and signing in fails**, while `/-/healthy` still answers. From 90% on, new logs are not saved, and no message is sent | Watch the free space with another tool |
| **An option at the end of the one Docker command makes the page unreachable**, for example `--retention=30d` as shown in Settings | Write all of them: `--listen=0.0.0.0:9090 --loki.bin=/usr/bin/loki --retention=30d` |
| **The log reader can miss lines** after a longer break, after its own restart, and with PM2 error files written while it was stopped | Your own log still has them |
| Lines with exactly the same text and time are saved once | Put a time or a number into the line |
| For logs like `status=500 path=/cart`, a filter on a field shows the lines, but the count above says 0 | Count without a field filter, or write logs as JSON |
| `"error": null` counts as an error. `production.ERROR` and `SEVERE` do not | Search for the words themselves |
| A filter can miss lines when its field is not in the newest lines, or when an app writes in two formats | Search for the text |
| Equal errors with different ids or units, such as `34s`, are shown as different problems | |

Opening a pull request from noirscope AI was tested with a copy of the GitHub interface, not yet with GitHub itself.

Something else? Write to support@spendra.in or open an issue.
