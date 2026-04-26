# nvim-menu-keybindings — Installation & Portability Guide

A small Bash launcher that shows your **Neovim** keybindings in a fuzzy-search
overlay, modeled after Omarchy's `omarchy-menu-keybindings` (Super+K) tool.

This document describes what the script needs and how to install it on a fresh
machine.

## What the script does
1. Spawns a headless `nvim` that loads your real `init.lua`.
2. Force-loads every `lazy.nvim` plugin (best effort) so plugin keymaps register.
3. Dumps `vim.api.nvim_get_keymap` for modes `n i v x s o t c`, prettifies
   `<leader>` / `<localleader>`, and emits a deduplicated, sorted list.
4. Pipes the list into the first available launcher
   (`walker → fuzzel → wofi → rofi → fzf`).

## Required dependencies
These must be present on every machine you install the script on.

- `bash` 4+ — script interpreter (uses `mktemp`, `[[ ]]`, `pipefail`).
- `nvim` (Neovim 0.9+ recommended) — provides `--headless`, `-c luafile`,
  and `vim.api.nvim_get_keymap`.
- Standard Unix tools: `awk`, `sort`, `mktemp`, `cat`, `printf`, `sed`.
  All present on any modern Linux/macOS install.

## At least one launcher
The script picks the first one found, in this order:

- `walker` — best UX on Omarchy/Hyprland (graphical dmenu overlay).
- `fuzzel` — Wayland alternative.
- `wofi` — Wayland alternative.
- `rofi` — X11 alternative (also Wayland with `rofi-wayland`).
- `fzf` — terminal fallback. Useful when running the command inside a shell.

If none of these are installed the script prints the formatted list to stdout
and exits with status 1.

## Optional dependencies
These improve the experience but are not required.

- `hyprctl` + `jq` — used only to size the overlay to 40% of the focused
  monitor's height. Without them, the script falls back to a 600px height.
- `lazy.nvim` — if your config uses it, the script will force-load every
  plugin so their keymaps appear in the list. If you don't use lazy.nvim the
  script silently skips that step.

## Install on a new machine

Run the following on the **target** machine. Adjust the source host to match
how you copy files (rsync, scp, dotfiles repo, etc.).

```bash
# 1. Make sure the destination directory is on PATH.
mkdir -p ~/.local/bin
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc ;;
esac

# 2. Copy the script and this docs file from the source machine.
#    Replace `source-host` with your other machine's hostname/SSH alias.
scp source-host:~/.local/bin/nvim-menu-keybindings ~/.local/bin/
mkdir -p ~/.local/share/nvim-menu-keybindings
scp source-host:~/.local/share/nvim-menu-keybindings/INSTALL.md \
    ~/.local/share/nvim-menu-keybindings/

# 3. Make the script executable.
chmod +x ~/.local/bin/nvim-menu-keybindings

# 4. Install dependencies (Arch / Omarchy example).
sudo pacman -S --needed neovim jq                     # core
sudo pacman -S --needed walker || sudo pacman -S fuzzel wofi rofi fzf
# On Debian/Ubuntu: sudo apt install neovim jq fzf rofi
# On Fedora:        sudo dnf install neovim jq fzf rofi
# On macOS:         brew install neovim jq fzf
#                   (use Raycast/Alfred or `fzf` instead of walker)
```

## Verify it works

```bash
# Print the formatted keymap list (no UI). Should produce many lines.
nvim-menu-keybindings --print | head

# Print raw mode<TAB>lhs<TAB>desc lines (good for scripting).
nvim-menu-keybindings --raw | head

# Open the fuzzy overlay in your launcher.
nvim-menu-keybindings
```

If `--print` returns nothing or only a handful of built-in defaults, the
headless `nvim` likely failed to load your config. Check by running:

```bash
nvim --headless -c "lua print(vim.fn.stdpath('config'))" -c "qa!" 2>&1
```

That should print your Neovim config directory. If it's missing, set
`XDG_CONFIG_HOME` or `NVIM_APPNAME` accordingly before invoking the script.

## Bind it in your window manager

### Hyprland (Omarchy)
Add to `~/.config/hypr/bindings.conf`:

```conf
bindd = SUPER SHIFT, K, Show Neovim keybindings, exec, $HOME/.local/bin/nvim-menu-keybindings
```

**Why the absolute path?** Hyprland's `exec` dispatcher inherits the PATH that
was set when the compositor was started by uwsm/systemd, which on Omarchy does
*not* include `~/.local/bin`. A bare `nvim-menu-keybindings` will resolve fine
in your shell but silently fail when fired from a keybinding. The
`$HOME/.local/bin/...` form sidesteps PATH entirely and is portable across
machines.

Hyprland auto-reloads on save. Confirm the binding is registered (and that
`arg` is the full path):

```bash
hyprctl -j binds | jq -r '.[] | select(.description == "Show Neovim keybindings")'
```

### Sway
```conf
bindsym $mod+Shift+k exec nvim-menu-keybindings
```

### i3
```conf
bindsym $mod+Shift+k exec --no-startup-id nvim-menu-keybindings
```

### GNOME / KDE
Use the system's keyboard-shortcuts settings panel and point a custom shortcut
at `nvim-menu-keybindings`.

### macOS
Use Raycast, Alfred, or Hammerspoon to bind a hotkey to:

```bash
/usr/bin/env bash -lc "nvim-menu-keybindings"
```

(macOS users will most likely hit the `fzf` fallback unless they install a
graphical dmenu replacement.)

## Uninstall

```bash
rm -f ~/.local/bin/nvim-menu-keybindings
rm -rf ~/.local/share/nvim-menu-keybindings
# Remove the bindd line from ~/.config/hypr/bindings.conf (or your WM config)
```

## Troubleshooting

- **Empty / very short list** — `nvim` didn't load your config. Re-run the
  verification command above. Make sure `nvim --headless -c "lua ..."` works
  outside the script first.
- **No launcher found** — install one of `walker / fuzzel / wofi / rofi / fzf`.
- **Plugin keymaps missing** — make sure your plugin manager is `lazy.nvim`
  and that the spec uses `keys = { ... }` (those register lazy keymaps that
  this script will pick up). For non-lazy plugins, the force-load step inside
  the script materializes their setup-time keymaps.
- **`--leader` shows literal space** — set `vim.g.mapleader` in your
  config before any plugins load. The script reads `vim.g.mapleader` to
  rewrite the prefix to `<leader>`.
- **Binding doesn't trigger in Hyprland** — most often this is the PATH
  issue described in the Hyprland section above: use the `$HOME/.local/bin/...`
  form in your `bindd` line. Otherwise run `hyprctl reload` and check for
  conflicts: `hyprctl -j binds | jq '.[] | select(.modmask == 65 and .key == "K")'`.
