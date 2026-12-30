# Noirscope

Metrics, logs, alerts and dashboards in one place. Developed by Spendra.

Noirscope runs the Prometheus engine inside one program and adds a login, roles and dashboards. It stores
logs with Loki, which it starts by itself, unmodified. It checks the alerts and sends the messages itself.

Noirscope is **free to use**, also in a business. Its source code is not public; see [Licence](#licence) for what you may do.

**Version 1.1.4.** It is tested in Chrome, and not yet in Safari or Firefox.

## Install

**With one command** (Docker):

    docker run -d --name noirscope --restart unless-stopped \
      -p 127.0.0.1:9090:9090 -v noirscope-data:/data \
      --add-host host.docker.internal:host-gateway \
      ghcr.io/spendra-developer/noirscope:1.1.4
    docker logs noirscope

The log shows the first password. Open http://localhost:9090, sign in as `admin`, and change the password under Settings.
Your data is in the volume `noirscope-data`. [DOCKER.md](DOCKER.md#one-command) has the update and your own address.

**With Docker Compose:** follow [DOCKER.md](DOCKER.md#docker-compose). It also shows the numbers of the server itself, such as
CPU and memory, and sends the alerts of rule files.

**With Helm** (Kubernetes 1.29 or newer):

    helm install noirscope oci://ghcr.io/spendra-developer/charts/noirscope --version 1.1.4 -n monitoring --create-namespace

The notes printed after the install show how to open it and where the password is. The chart is also in `charts/noirscope`,
if you want to read its settings first.

The image `ghcr.io/spendra-developer/noirscope:1.1.4` runs on Intel/AMD and ARM machines.

## First steps

1. **Add an app**: its name, where its logs are saved, how long they are kept, and the address of its metrics.
   Each app then has its own page: a ready-made dashboard and as many of your own as you like, its metrics, its logs
   (live, with filters and an easy query box), its alerts and its settings.
2. **Settings > Email** connects your own mail service: Gmail, Resend, SendGrid, Brevo, Amazon SES or any other mail server (SMTP). It is optional.
3. **People > Invite someone** sends an invite by email. You choose which apps the person can read or edit; they choose
   a password and then sign in with their email address. **Forgot password?** on the sign-in page sends a new link.
   Without a mail server you get invite links to send yourself, and an admin sets new passwords.
4. **Settings > Alert messages** connects Slack or email. A test message shows whether it works.
5. **Settings** also has your password, the look, and where to change how long data is kept.

## noirscope AI (optional)

It answers questions about the logs of an app, in your own words, and shows the lines that prove its answer. It can also
write the query for a panel, or for the Metrics and Logs pages: say what you want to see, check it, and use it.

- It is off until an admin turns it on in **Settings > noirscope AI**, with your own key from Anthropic. You pay Anthropic for
  what you use, and you set a monthly limit. Each answer shows what it cost.
- To answer, it sends your question and the lines, metrics and code it needs to Anthropic. Values that look like passwords,
  keys and email addresses are hidden first. That finds most of them, not all. While it is off, nothing is sent.
- If you connect the GitHub repository of an app, it can point to the line of code and suggest a fix. You can open that as a
  pull request. It never merges anything.
- It can be wrong. Check what it says before you change something.

## Apps on a plain server (PM2, systemd)

Your app does not need Docker or Kubernetes. After **Add an app**, Noirscope asks how your
app runs (PM2, systemd or a log file) and gives you one ready command. A small reader follows the log file or the systemd service and sends new lines. It only reads: your app is
not changed or restarted. It hides passwords, tokens, keys
and cookies that it recognises before sending. No program finds all of them, so it is still best not to log them.

## Finding logs

The Logs page has two ways to ask, and you can switch between them:

- **Filters**: search words, choose a level, add filters on any field of your
  logs (for example `status` is at least 500), and count the lines by a field.
  **Quick filters** shows the most useful values, such as each status; press one
  to see only its lines, and again to see all.
  Open a line to keep only the lines with one of its values, or to hide them.
- **Query**: the same in one line of text. The box shows what can come next.

| Query | What you get |
|---|---|
| `payment failed` | lines with both words |
| `"payment failed"` | lines with exactly this text |
| `not health` | lines without this word |
| `level = error and url contains login` | both must be true |
| `status = 500 or status = 502` | one is enough |
| `ms > 1000` | slow requests |
| `level = error \| count by url` | how many, for each address |

Fields are found by themselves in JSON lines and in `key=value` lines. LogQL,
the language of Loki, works in the same box: start with `{`.

**Search** at the top of the menu finds everything in one place: apps, pages,
dashboards, alerts, metrics, and the text of the logs of the last 7 days (in up
to 6 apps, the app you are looking at first).

## Alerts

Each app has a page **Alerts**. You choose what to watch, and see at once whether it is wrong now:

| Alert | Example |
|---|---|
| The app does not answer | for 2 minutes. Every new app has this one; it needs a metrics address |
| Its logs stop | no new line for 30 minutes |
| Too many log lines | more than 10 errors with the word "payment" in 5 minutes |
| Too much memory or CPU | over 500 MB for 5 minutes |
| Another metric | your own PromQL query, over or under a limit |

- An app that only sends logs is not watched until you press **Tell me when its logs stop** on its Alerts page. Until then
  Noirscope says that nothing is checked, and not "All quiet".
- An admin connects **Slack or email** in Settings, for all apps or for chosen ones. Programs that take the same
  messages as Slack, such as Mattermost, work too.
- You get one message when a problem starts, reminders if you want them, and one when it has been over for 2 minutes.
- If Slack or your mail server is down, Noirscope tries again for a day. The page **Alerts** shows what was sent.
- The Slack link and the mail password are saved in the data folder of Noirscope and never shown again.
- Noirscope also tells you about itself: when its disk is 80% full and again above 90%, when alerts cannot be checked for
  10 minutes, when a log storage does not work, and when nothing can be saved.
- If Noirscope itself or its server is off, nobody is told. Let a free uptime service watch the address `/-/healthy`. It
  answers 200, or 503 with the reason.

Rule files in the format of Prometheus also work. Their messages go through Alertmanager, which you set up in its own file.

## Access

| Choice | Can do |
|---|---|
| Only the apps I choose (member) | see the chosen apps only. For each app: **read** its dashboards, metrics, logs and alerts, or also **edit** its dashboards and alerts |
| See all apps (viewer) | look at everything, including all metrics and logs |
| See all apps and change dashboards and alerts (editor) | also create, change and delete dashboards and alerts |
| Admin | also manage people, apps, storages, and where messages go |

The server checks this for every request. Metrics belong to an app when their `job` label is the name of the app.

## Keyboard

| Key | Does |
|---|---|
| `Ctrl K` or `Cmd K` | search everything |
| `/` | go to the query or search box |
| `e` | edit the dashboard |
| `Ctrl S`, `Ctrl Z` | save, undo (while editing) |
| arrows, `Shift` + arrows | move or resize a panel, with its `[::]` focused |
| left and right | read values, with a chart focused |
| `t` | dark or light |

## Problems and ideas

Look at the [known problems](KNOWN-PROBLEMS.md) and the [changes](CHANGES.md) first. Then open an issue in this repository, or write to support@spendra.in, and say which
version you use (**Status** in the menu shows it). Do not put passwords, keys or private logs in it.

A security problem? Please do not open an issue, see [SECURITY.md](SECURITY.md).

## Licence

Two licences, for two things:

| What | Licence |
|---|---|
| Noirscope, the program in the image | [Elastic License 2.0](LICENSE-NOIRSCOPE): free to use, also in a business. You may not offer it to others as a hosted or managed service. |
| The files in this repository | [MIT](LICENSE): use and change them as you like |

The image also contains software of others
under their own licences:

- [Grafana Loki](https://github.com/grafana/loki/tree/v3.7.11), a separate program under AGPL-3.0, unmodified. That link has
  its source code.
- Prometheus and other libraries, listed in [NOTICE](NOTICE) and in `/THIRD_PARTY.txt` inside the image, with where to find
  their source code.
