# Changes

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
