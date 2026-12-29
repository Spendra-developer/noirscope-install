# Run Noirscope with Docker Compose

You need Docker, and the files of this repository: download them as a ZIP from its page, or use `git clone`.
Then, in that folder:

    mkdir -m 700 secrets
    openssl rand -hex 16 > secrets/admin_password
    chmod 444 secrets/admin_password
    echo 'NOIRSCOPE_ADMIN_EMAIL=you@example.com' >> .env
    docker compose up -d

Open http://localhost:9090. Sign in with that email address; the password is in `secrets/admin_password`.
If you installed it on a server, run `ssh -L 9090:localhost:9090 you@your-server` on your own computer first, and leave it open.
Without an address, sign in with the name `admin` and add yours under Settings.
The folder is private to you (700). The file itself must be readable by the container's own user (444).

That password is only used to create the `admin` account on the first start. Change it afterwards under
Settings. If you lose it:

    docker compose exec app /bin/noirscope reset-password you@example.com

Put dashboard files in `config/dashboards/` and reload with `docker compose kill -s HUP app`.
To let people look without an account, add `--anonymous.viewer` to the command in `compose.yaml`.
They then see all apps, so this cannot be combined with people who may only see chosen apps.

## Let other people in

By default only this computer can open Noirscope. For a team, put it behind a web server with HTTPS
(Caddy, nginx, Traefik) that forwards to port 9090, and tell Noirscope its public address:

    echo 'NOIRSCOPE_URL=https://watch.example.com' >> .env
    docker compose up -d

Then set up **Settings > Email** with your mail server, and go to **People > Invite someone**. The invite arrives by email.
Without a mail server you get a link to send yourself. Without HTTPS, passwords travel unprotected.
If the web server runs on another machine, also add `NOIRSCOPE_BIND=0.0.0.0` to that file.

## Add your app

Press **Add an app** and give everything in one form: its name, where its logs are saved, how many days they are
kept, and (optional) the address of its metrics. Noirscope runs in a container, so use the address as seen from there:

| Your app runs | Address to enter |
|---|---|
| directly on this computer | `http://host.docker.internal:3000/metrics` |
| in another container | join it to the `noirscope_default` network, then `http://container-name:3000/metrics` |
| on another machine | `http://its-address:3000/metrics` |

## Where logs are saved

Each app has its own choice, made in the interface. There is no file to edit.

| Choice | What happens |
|---|---|
| Default | Noirscope sets up a log store on this computer. Nothing to fill in. |
| My own storage | Amazon S3 and anything that speaks S3 (Cloudflare R2, Backblaze B2, SeaweedFS, Garage), Google Cloud Storage or Azure Blob Storage. **Test connection** saves, reads and deletes a small file first. |

To change it later, open the app, then **Settings > Change storage**. New logs go to the new place. You choose whether
the older ones stay readable where they are or are deleted. When no app uses Default any more, you can delete it under
**Settings > Log storages**.

Lines that are already some hours old when they arrive show up at once in Default, and after about 5 minutes in a
storage of your own. If your bucket has a rule of its own that deletes old files, it must keep them longer than
Noirscope does.

Keep some space free: while the disk of this computer is more than 90% full, new logs are not saved, and Noirscope says so on
the page **Apps**. `docker system df` shows what Docker itself uses. It goes on by itself once there is space.

The keys of your storages are in the volume `noirscope_app-data`, readable only by Noirscope. Keep backups of it private.

Set `NOIRSCOPE_PORT` in `.env` to use another port. Alertmanager has no login, so it is not published to the host.

## Update

In the folder of this repository:

    git checkout main
    git pull
    docker compose pull
    docker compose up -d

Your data stays. Make a copy first: an update can change how data is saved, and then the older version cannot read it any more.
This is so since 1.1.0: going back to 1.0.1 or 1.0.0 only works with the copy.
Noirscope is off for this short time, and the copy holds your keys and passwords, so keep it private.

    docker compose stop app
    (umask 077; docker run --rm -v noirscope_app-data:/data:ro alpine:3 tar cz -C /data . > noirscope-backup.tgz)

To go back, get the files of the older version (for example `git checkout v1.0.1`), then:

    docker compose stop app
    docker run --rm -i -v noirscope_app-data:/data alpine:3 sh -c 'find /data -mindepth 1 -delete && tar xz -C /data' < noirscope-backup.tgz
    docker compose up -d
