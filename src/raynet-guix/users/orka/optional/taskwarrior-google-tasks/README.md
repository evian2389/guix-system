# Taskwarrior ↔ Google Tasks

`syncall`'s `tw_gtasks_sync` bridges Taskwarrior and Google Tasks. Google Tasks
items are shown in Google Calendar's **Tasks** view; they are not timed calendar
events. This setup deliberately uses a separate Google Tasks list and a dedicated
Taskwarrior tag so unrelated tasks stay out of the first sync.

## Install

This integration is not currently packaged by Guix. The regular
`non-guix-packages.sh` run installs `syncall[google,tw]` with `uv` in an isolated
tool environment. `make reconfigure-home` runs this installer as part of its
default update flow.

The executable is `tw_gtasks_sync`. Taskwarrior is already provided by Guix
Home. The installer does not run a sync or set up a timer.

## Google OAuth

On first sync, `syncall` uses its default Google OAuth client and asks you to
authorize access in a browser. If that client is unavailable or reaches its
testing quota, create your own OAuth client in Google Cloud Console: enable the
Google Tasks API, configure the consent screen, create a **Desktop app** OAuth
client, and download its JSON outside the repository. Protect the JSON with
`chmod 600` and pass it using `--google-secret PATH`. Keep both the JSON and any
generated OAuth token out of Guix-managed source files.

## First, scoped sync

Create an empty Google Tasks list named `Taskwarrior` in Google Tasks. It will
appear in the Tasks view in Google Calendar. In Taskwarrior, add `+gcal` only to
tasks you want to sync. For example:

```sh
task add +gcal "Review calendar sync"
task add +gcal "Submit report" due:2026-11-20
```

Then run the sync once interactively, passing the OAuth client JSON:

```sh
tw_gtasks_sync \
  --gtasks-list "Taskwarrior" \
  --taskwarrior-tags gcal \
  --save-as taskwarrior-google-tasks
```

If using your own OAuth client, add
`--google-secret "$HOME/.config/syncall/google-client-secret.json"` to the
command above.

Complete Google's browser authorization if prompted. Review the summary and
check both sides. Subsequent manual runs can use the saved combination:

```sh
tw_gtasks_sync --combination taskwarrior-google-tasks
```

The integration is bidirectional and can propagate edits and deletions. Keep
the dedicated list and `+gcal` filter for this pairing; do not point it at an
existing list containing unrelated tasks. Start manually and review a few
runs before considering automation. The Google Tasks API does not preserve the
time part of due dates, and this bridge currently does not send Taskwarrior due
dates to Google Tasks. Use a normal Google Calendar event when you need a timed
block or a due date visible on the Google side.

## Reset

The saved combination and sync state are under `~/.config/syncall/`. Follow
syncall's documented reset procedure for the `taskwarrior-google-tasks`
combination before rebuilding a pairing; deleting the state while keeping both
copies can make the next initial sync create duplicates.
