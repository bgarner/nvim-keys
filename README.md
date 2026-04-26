# nvim-menu-keybindings

A small Bash launcher that shows your **Neovim** keybindings in a fuzzy-search
overlay, modeled after Omarchy's `omarchy-menu-keybindings` (Super+K) tool.

It works by spawning a headless `nvim` that loads your real `init.lua`,
force-loads every `lazy.nvim` plugin, dumps `vim.api.nvim_get_keymap` for the
common modes, and pipes the result into `walker / fuzzel / wofi / rofi / fzf`
(whichever it finds first).

## Quick start

```bash
git clone <this-repo-url> ~/dev/nvim-menu-keybindings
cd ~/dev/nvim-menu-keybindings
./install.sh
```

That symlinks `bin/nvim-menu-keybindings` into `~/.local/bin/` and the docs
into `~/.local/share/nvim-menu-keybindings/`. Pass `--copy` if you'd rather
have plain file copies than symlinks.

Then bind it in your window manager. Hyprland example:

```conf
bindd = SUPER SHIFT, K, Show Neovim keybindings, exec, nvim-menu-keybindings
```

See [`INSTALL.md`](./INSTALL.md) for full dependency lists, distro-specific
package commands, bindings for Sway/i3/GNOME/KDE/macOS, and troubleshooting.

## Usage

```bash
nvim-menu-keybindings           # open fuzzy overlay
nvim-menu-keybindings --print   # formatted list to stdout
nvim-menu-keybindings --raw     # mode<TAB>lhs<TAB>desc to stdout
nvim-menu-keybindings --help    # show usage
```

## Layout

- `bin/nvim-menu-keybindings` — the script.
- `INSTALL.md` — detailed install / portability / WM-binding guide.
- `install.sh` — symlinks (or copies) the script and docs into `~/.local/`.

## Uninstall

```bash
./install.sh --uninstall
```
