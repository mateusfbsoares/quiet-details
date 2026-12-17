# quiet-details (archived)

**Moved to [Quiet Details in t3-patches](https://github.com/mateusfbsoares/t3-patches/tree/main/patches/frontend/quiet-details).** Both patches are maintained there. The instructions below describe the retired installer.

To migrate, choose **View → Restore Bundled Frontend** in T3 Code, then run `./uninstall.sh` from this old checkout to remove its background units. Follow the [new installation guide](https://github.com/mateusfbsoares/t3-patches#install-on-linux), use `./install.sh quiet-details` and activate the new folder.

## Original documentation

> **Unofficial.** This project is not affiliated with, endorsed by, or maintained by T3 Tools, Inc.
> It contains small patches to the MIT-licensed T3 Code source and scripts that apply them on your
> own machine. It ships no T3 Code builds, names, logos or icons.

Two patches for the T3 Code desktop app's web frontend:

1. **Thread details starts closed on new threads.** The toggle button and its shortcut still open it,
   and a thread where you opened it remembers that.
2. **Opening Thread details with the shortcut keeps focus in the composer**, so you can keep typing.
   On Linux, the default shortcut is `Ctrl+Shift+B`.

**Requires the latest desktop nightly.** The custom frontend support used here first shipped in
`0.1.16-nightly.20261208.5927`.

**Made for `0.1.16-nightly.20261208.5927`.** Both patches were written and tested against that exact
version. On a later version a patch may stop applying; the update script then builds plain upstream
and notifies you.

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

  The activation script can also clear the setting with `--off`. The uninstall script removes the
  units and `~/.local/share/quiet-details/`.
- **The patches, scripts and this README were written by AI** (Claude Opus 5.5 in Claude Code, inside
  T3 Code) on behalf of mateusfbsoares, who tested them on Linux. That is one more reason to review
  them yourself before running them.

---
> Written by Claude Opus 5.5 (Claude Code, in T3 Code) on behalf of mateusfbsoares.

## How it works

The desktop app loads the built web UI from the directory saved in its settings.
`bin/quiet-details-update` does the following.

1. reads the installed version from `~/.t3/userdata/server-runtime.json` (falling back to `~/.t3/bin/t3 --version` when the app is closed, or `~/.t3/userdata/desktop-last-started-version` on older builds),
2. shallow-clones the official repo at that tag (versions must match the app),
3. applies `patches/*.patch` (if one no longer applies, it builds plain upstream and tells you),
4. builds `apps/web` and syncs it into `~/.local/share/quiet-details/frontend`.

The app watches that folder and reloads by itself. Re-running the script when nothing changed exits at
once.

### Why the automatic part is Linux-only

The frontend must be rebuilt **after every T3 Code update**, or the UI and the app drift apart. On
Linux, `install.sh` sets that up with **systemd user units**, which run outside the app:

- `quiet-details.path` watches `~/.t3/userdata/server-runtime.json` and starts the rebuild when it changes,
- `quiet-details.timer` retries 2 minutes after login and then hourly (a no-op when up to date),
- `quiet-details.service` runs `bin/quiet-details-update`.

They run as your user, install nothing system-wide, and call no network services other than GitHub
(git) and the npm registry (pnpm). `uninstall.sh` removes them.

On **macOS and Windows** there is no automation yet. The patches still work if you apply them by hand
after each update (see below). Contributions of a launchd or Windows equivalent are welcome.

## Install (Linux)

Requirements include `git`, `node`, `pnpm` (or `corepack`), `rsync`, `jq` for activation, and systemd.
Start the nightly once so it records its installed version.

```bash
git clone https://github.com/mateusfbsoares/quiet-details.git
cd quiet-details
less patches/*.patch        # read what you are about to run
./install.sh
```

For the Linux AppImage, run this once from the cloned repo while T3 Code is still open.

```bash
systemd-run --user --collect ./bin/quiet-details-activate
```

Then quit T3 Code completely, including from the tray if it is still running there. This is how I
activated the patched frontend on Linux. The background job waits for the app to exit, backs up
`~/.t3/userdata/desktop-settings.json` to `desktop-settings.json.bak`, sets `customFrontend.directory`
to the built folder, and relaunches the AppImage. If the app is already closed, the script saves the
setting and you can reopen the app yourself. For other desktop packages, use the manual activation
steps below.

## Manual use (macOS, Windows, or without systemd)

After **each** T3 Code update:

- **macOS** (untested) or **Linux without systemd**. Run `./bin/quiet-details-update` and use the
  printed frontend folder.
- **Windows** (untested). Check out the tag that matches your installed version (`v<version>`) from
  `github.com/pingdotgg/t3code`. Run `git apply` with each file in `patches/`, run `pnpm install` from
  the checkout root, then run `pnpm run build` in `apps/web`. Use the resulting `apps/web/dist` folder.

### Manual activation

Quit T3 Code completely. Back up `~/.t3/userdata/desktop-settings.json` on Linux or macOS, or
`%USERPROFILE%\.t3\userdata\desktop-settings.json` on Windows. Add or replace the top-level
`"customFrontend"` entry with an object containing `"directory"`. Keep the other settings in place.
For example, the entry on Linux looks like this.

```json
"customFrontend": {
  "directory": "/home/you/.local/share/quiet-details/frontend"
}
```

Use the full, resolved path to the folder containing the built `index.html`. On Windows, escape
backslashes in the JSON path. Save the file and reopen the app. Repeat this step if your build folder
moves.

## Uninstall

On Linux with the AppImage, run the following from the cloned repo while T3 Code is open.

```bash
systemd-run --user --collect ./bin/quiet-details-activate --off
```

Quit T3 Code completely. Once it reopens with the bundled frontend, run `./uninstall.sh` to remove the
systemd units and build. If you activated manually, quit the app and remove the top-level
`"customFrontend"` entry from the settings file before reopening it.

## License

MIT. See [LICENSE](LICENSE). The patches modify code from the T3 Code repository, which is
MIT-licensed; its copyright notice is included in LICENSE.

---

> Migration notice written by GPT-6.3 Astra (Codex, in T3 Code) on behalf of mateusfbsoares.
