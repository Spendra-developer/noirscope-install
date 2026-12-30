# Changes

## 1.1.4

This version saves its data in a new way. Going back to an older one only works with a copy made before the update.

- **"All quiet" is only said when every app is really checked.** Otherwise Noirscope says "Cannot be checked" or "Nothing is
  checked yet", and for which apps. For an app that only sends logs, one click adds the alert "Its logs stop".
- **A message when the disk gets full**, at 80% and at 90%, and when there is space again. It goes to the places for all apps.
- **A message when alerts cannot be checked for 10 minutes**, when a log storage does not work, or when nothing can be saved.
- **"Last log" counts only lines that were saved.** Lines that were refused do not count any more.
- `/-/healthy` answers 503 and says why when the disk is over 90% full, nothing can be saved, a log storage does not work, or
  alerts are not checked. Docker then shows the container as unhealthy. `/-/live` is new and only says that Noirscope runs;
  the Helm chart uses it.
- Status shows the health and the disk. Admins, editors and viewers see a full disk on the first page.
- With Docker Compose, `NOIRSCOPE_RETENTION` and `NOIRSCOPE_TRUSTED_PROXIES` in `.env` work now.
- Clearer steps for sending logs from a server, steps for people who already have a Slack app, and a Help link in the menu.

## 1.1.3

**If you use the log reader (PM2, systemd, log files), renew it.** It is a copy on your server, so a new version of Noirscope
does not change it. Run this on that server; the address is the one of your Noirscope:

    curl -fsSo ~/noirscope-logs.mjs https://watch.example.com/assets/pull-logs.mjs

Then restart it: `pm2 restart noirscope-logs-my-app`, or `sudo systemctl restart noirscope-logs-my-app`. If it runs in an
open terminal, stop it with Ctrl + C and start your command again. Passwords that are already in saved logs stay there, so
change them.

- The log reader hides many more passwords, tokens, keys and cookies, such as `password: ...` and `Cookie: ...`.
- The log reader sends equal lines that come at the same moment, is much faster with many lines, and gets up to 2,000 older
  lines after a lost connection, not 200.
- An option at the end of the one Docker command no longer makes the page unreachable. New settings: `NOIRSCOPE_RETENTION`
  and `NOIRSCOPE_TRUSTED_PROXIES`.
- For logs like `status=500 path=/cart`, the counts are right when you filter by a field. Names such as `took-ms` work too.
- The steps for Slack and email are easy to read again.
- Built with Go 1.26.12, which closes known security holes.

## 1.1.2 and older

See the [tags](https://github.com/Spendra-developer/noirscope-install/tags).
