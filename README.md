# quiet-details

> **Unofficial.** This project is not affiliated with, endorsed by, or maintained by T3 Tools, Inc.
> It contains small patches to the MIT-licensed T3 Code source and scripts that apply them on your
> own machine. It ships no T3 Code builds, names, logos or icons.

Two patches for the T3 Code desktop app's web frontend:

1. **Thread details starts closed on new threads.** The toggle button and its shortcut still open it,
   and a thread where you opened it remembers that.
2. **Opening Thread details with the shortcut keeps focus in the composer**, so you can keep typing.

They are a workaround for [Discussion #15119](https://github.com/pingdotgg/t3code/discussions/15119).
They are not a request to merge anything upstream.

## ⚠️ Security warning: read before using

A custom frontend runs with **your desktop permissions**. It can read your conversations, access your
connected environments and run commands. From the official
[custom frontends docs](https://github.com/pingdotgg/t3code/blob/main/docs/user/custom-frontends.md):
*"Only use code you trust."*

So that you can check what you run:

- Nothing prebuilt is downloaded. The scripts fetch the **official source** from
  `github.com/pingdotgg/t3code` at the exact version tag you have installed, apply the patches in
  [`patches/`](patches/), and build it on your machine.
- The patches are short. Read them before installing, and again whenever you pull this repo.
- Use at your own risk. To undo, choose **View → Restore Bundled Frontend** in the app.
- **This is not just a frontend change.** The patches only touch the web UI, but the scripts that apply
  them act on your system outside T3 Code's frontend:
  - **systemd user units** (`~/.config/systemd/user/quiet-details.{service,path,timer}`) that run in the
    background as your user, after every T3 Code update, 2 minutes after login and then hourly;
  - **network access**: `git` fetches the official T3 Code source from GitHub, and `pnpm install`
    downloads its npm dependencies (which may run their own install scripts);
  - **files written** under `~/.local/share/quiet-details/` (source checkout, build, logs, ~300 MB);
  - **`bin/quiet-details-activate`** (optional) edits T3 Code's own settings file
    `~/.t3/userdata/desktop-settings.json` (keeping a `.bak` copy), waits for the app to quit and
    relaunches it;
  - **desktop notifications** when a build fails or a patch stops applying.

  `uninstall.sh` removes the units and `~/.local/share/quiet-details/`. View → Restore Bundled Frontend
  (or `quiet-details-activate --off`) reverts the app setting.
- **The patches, scripts and this README were written by AI** (Claude Opus 5.5 in Claude Code, inside
  T3 Code) on behalf of mateusfbsoares, who tested them on Linux. That is one more reason to review
  them yourself before running them.

---
🤖 Written by Claude Opus 5.5 (Claude Code, in T3 Code) on behalf of mateusfbsoares.

## How it works

T3 Code's desktop app (a recent **nightly**, `0.1.16-nightly.20261208.5927` or newer) has
**View → Use Custom Frontend…**, which loads a web UI from a folder you choose. The official backend
keeps running unchanged. `bin/quiet-details-update`:

1. reads the installed version from `~/.t3/userdata/desktop-last-started-version`,
2. shallow-clones the official repo at that tag (versions must match the app),
3. applies `patches/*.patch` (if one no longer applies, it builds plain upstream and tells you),
4. builds `apps/web` and syncs it into `~/.local/share/quiet-details/frontend`.

The app watches that folder and reloads by itself. Re-running the script when nothing changed exits at
once.

### Why the automatic part is Linux-only

The frontend must be rebuilt **after every T3 Code update**, or the UI and the app drift apart. On
Linux, `install.sh` sets that up with **systemd user units**, which run outside the app:

- `quiet-details.path` watches the installed-version file and starts the rebuild when it changes,
- `quiet-details.timer` retries 2 minutes after login and then hourly (a no-op when up to date),
- `quiet-details.service` runs `bin/quiet-details-update`.

They run as your user, install nothing system-wide, and call no network services other than GitHub
(git) and the npm registry (pnpm). `uninstall.sh` removes them.

On **macOS and Windows** there is no automation yet. The patches still work if you apply them by hand
after each update (see below). Contributions of a launchd or Windows equivalent are welcome.

## Install (Linux)

Requirements: `git`, `node`, `pnpm` (or `corepack`), `rsync`, systemd.

```bash
git clone https://github.com/mateusfbsoares/quiet-details.git
cd quiet-details
less patches/*.patch        # read what you are about to run
./install.sh
```

Then, once, in T3 Code: **View → Use Custom Frontend…** and pick `~/.local/share/quiet-details/frontend`.
On Linux the menu bar is hidden; press **Alt** to show it. If it does not appear, run
`systemd-run --user --collect ./bin/quiet-details-activate` and quit T3 Code: it sets the folder in
`~/.t3/userdata/desktop-settings.json` and reopens the app (AppImage installs).

## Manual use (macOS, Windows, or without systemd)

After **each** T3 Code update:

- **macOS** (untested): run `./bin/quiet-details-update`, then use View → Use Custom Frontend… with the
  printed folder the first time.
- **Windows**: there is no script. Check out the tag that matches your installed version
  (`v<version>`) from `github.com/pingdotgg/t3code`, run `git apply` with each file in `patches/`,
  run `pnpm install` and `pnpm run build` in `apps/web`, then point View → Use Custom Frontend… at
  `apps/web/dist`.

## Uninstall

In T3 Code choose **View → Restore Bundled Frontend**, then run `./uninstall.sh`.

## License

MIT. See [LICENSE](LICENSE). The patches modify code from the T3 Code repository, which is
MIT-licensed; its copyright notice is included in LICENSE.
