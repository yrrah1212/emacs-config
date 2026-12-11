# emacs-config

A portable Doom Emacs configuration with Evil, Eglot, Magit, vterm, EasySession, and session-local tabs.

The configuration is self-contained. Runtime packages, Doom, generated state, and EasySession files are ignored by Git.

## Install

Clone the repository and run the installer:

```sh
git clone <this-repository-url> ~/Documents/projects/emacs-config
cd ~/Documents/projects/emacs-config
./install.sh
```

`install.sh` supports:

- Debian/Ubuntu (`apt-get`)
- Fedora (`dnf`)
- Arch Linux (`pacman`)
- macOS (`brew`)

It installs Emacs and native build/runtime prerequisites, then downloads Doom and the configured packages. It may ask for `sudo` access on Linux.

To install only repository-local dependencies without changing system packages:

```sh
./install.sh --no-system
```

The no-system path expects the normal prerequisites to be present. On Debian/Ubuntu it can also build vterm using a repository-local CMake and libvterm installation.

After the initial install, use `bin/bootstrap` when changing Doom modules or `doom/packages.el`, and `bin/sync` for ordinary package synchronization.

## Start

```sh
bin/doom-emacs --daemon=doom
bin/doom-client
```

`bin/doom-client` opens a GUI frame without blocking the terminal. The daemon preserves live buffers and processes across client disconnects.

The user's normal `~/.emacs.d` is not used or modified. Everything for this configuration lives below the repository:

```text
doom/                 Tracked Doom configuration
bin/                  Install, sync, daemon, and client scripts
runtime/emacs/        Doom and package installations (ignored)
runtime/easysession/  Saved EasySession environments (ignored)
runtime/tools/        Optional local build tools (ignored)
runtime/sysroot/      Optional local libvterm files (ignored)
```

## Interaction model

### Sessions

EasySession sessions are named saved environments containing buffers, tabs, window layouts, and selected frame state.

- **`SPC TAB TAB`** opens the session picker.
- Select a saved session to restore it.
- Enter a new name and confirm to create an empty session.
- The current session saves before switching.
- Only the active session's tabs appear in the tab bar.
- The last active session is restored after a daemon restart.

Other commands available through `M-x` include `easysession-save`, `easysession-rename`, `easysession-delete`, and `easysession-unload`.

### Tabs

**`SPC TAB`** opens local tab operations:

| Binding | Action |
| --- | --- |
| `SPC TAB n` | New empty tab |
| `SPC TAB x` | Close current tab |
| `SPC TAB X` | Close other tabs in the current session |
| `SPC TAB h` | Previous tab |
| `SPC TAB l` | Next tab |
| `SPC TAB r` | Rename tab |
| `SPC TAB t` | Switch to a tab by name |
| `SPC TAB d` | Duplicate the current tab/layout |
| `SPC TAB u` | Undo a closed tab |
| `SPC TAB m` | Move the current tab |

New tabs start with `*scratch*`. `SPC t` remains Doom's toggle menu.

### Jump anywhere in the current session

**`SPC j`** opens a unified jump menu:

- **Window:** any pane in any tab of the current session, including inactive tabs' saved layouts. Selecting one switches to its tab and focuses the matching pane.
- **Tab:** a tab in the current session.
- **Session:** another EasySession session; selecting it restores that session's saved active tab and window without another prompt.

### Terminals

- **`SPC o T`** opens vterm in the current window.
- **`C-u M-x vterm RET`** creates an independent terminal process.
- **`SPC o t`** toggles Doom's popup terminal.

For a terminal in a new tab, use `SPC TAB n` followed by `SPC o T`.

## Markdown preview

**`SPC m m`** toggles between raw Markdown and a rendered EWW preview in the same window. The source buffer is restored with its cursor and scroll position intact, and no extra split is created.

- Preview requires a file-backed Markdown buffer.
- Saving the source refreshes the live preview through `markdown-live-preview-mode`.
- `bin/bootstrap` installs the repository-local Mistune converter; Pandoc is not required.
- Headings, emphasis, lists, tables, code blocks, links, and local images are supported by the Mistune/EWW path.
- Advanced browser-specific rendering such as Mermaid is not part of this inline preview; use a browser preview for those documents.

The converter is `bin/markdown-render`, and `doom/config.el` wires it to `markdown-command` and the local-leader binding. The toggle is installed in both `markdown-mode-map` and `eww-mode-map`, so `SPC m m` works in either direction.

## Editing and projects

The configuration retains Doom's standard facilities:

- Evil editing and Space-leader commands.
- Corfu, Vertico, Consult, and Orderless.
- Eglot, Xref, and Doom lookup commands.
- Magit and Doom's VC gutter.
- Dired with Dirvish.
- Python, Rust, Emacs Lisp, JSON, Markdown, Org, and shell modes.

EasySession sessions and Projectile/project.el projects are independent: a session can contain one project or several, and one project can have several sessions. Project commands determine the filesystem/LSP root per buffer.

Rust validation requires `rustup component add rust-analyzer`.

## Optional fonts

Doom's icon packages work best with a Nerd Font and Symbola. On Debian/Ubuntu the installer installs Symbola. If icons are missing, run:

```text
M-x nerd-icons-install-fonts
```

## Configuration map

- `doom/init.el`: Doom modules; Doom workspaces is disabled so EasySession is the only session abstraction.
- `doom/packages.el`: adds EasySession.
- `doom/config.el`: EasySession setup, session-local tab bar, tab/jump bindings, last-session restoration, and Markdown preview toggling.
- `install.sh`: optional OS package installation followed by bootstrap.
- `bin/bootstrap`: Doom/package installation and vterm native-module build.
- `bin/sync`: Doom/package synchronization.
- `bin/doom-emacs`: isolated daemon/Emacs launcher.
- `bin/doom-client`: non-blocking GUI client.
- `bin/markdown-render`: repository-local Markdown-to-HTML converter.

## Restore behavior

EasySession restores file buffers, indirect/narrowed buffers, Dired buffers, window layouts, tab-bar tabs and their windows, frames, scratch contents, and Magit buffers through its extensions.

Terminal processes survive GUI client disconnects through the daemon. They are not preserved as live processes across a daemon restart; shell creation/restoration behavior should be evaluated separately.
