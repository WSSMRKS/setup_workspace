# setup_workspace — Project Context

Unified developer environment with Zsh, Neovim, and tmux using Catppuccin Mocha theme.

## Key Configuration Decisions

### zsh-autosuggestions keybinding

**Problem:** Right arrow accepts autosuggestions, but no easy alternative existed without conflicting with existing bindings (Tab is autocomplete menu, Ctrl-r/t/l are fzf/clear).

**Solution:** Bound `Ctrl+Space` to accept autosuggestions via `zsh-autosuggestions`.

**File:** `zshrc` line ~119

**Why:** 
- Ergonomic and standard in many contexts (VSCode, readline)
- Doesn't conflict with existing fzf bindings or Tab autocomplete
- Allows accepting suggestions without reaching for the arrow key

Both `Ctrl+Space` and right arrow work now — use whichever feels natural.

### Clipboard (tmux + nvim)

**Setup:** tmux copy-mode `y`/`Y` pipe to `wl-copy || xclip -selection clipboard || pbcopy` (`tmux.conf` copy-mode section, mirrored in `@override_copy_command` for tmux-yank). nvim uses `clipboard=unnamedplus`. The user runs Wayland, so `wl-clipboard` is the real dependency; `xclip` is only the X11/XWayland fallback. `install.sh` installs both; `install_nosudo.sh` can't and only warns.

**tmux-yank gotcha:** tmux-yank binds its own copy-mode keys (`y`, `Y` = copy and paste to command line, `M-y`, `!`), and because TPM runs at the bottom of `tmux.conf`, its bindings override ours. Our `Y` (yank current line, no selection needed) only survives because `@copy_mode_put` is set to `'P'`. Don't remove or empty that option: tmux-yank treats an empty value as "use default" and takes `Y` back. The user is fine with `P` existing.

**Mouse selection:** `mouse on` means a drag is handled by tmux-yank's `MouseDragEnd1Pane` → `copy-pipe-and-cancel`: it copies via `wl-copy` and the highlight vanishes on release. If `wl-copy` is broken, mouse copying silently does nothing. `Shift` + drag bypasses tmux (terminal-native selection, `Ctrl+Shift+C`). The user wants this kept prominent in the docs (README, CHEATSHEET.md, cheatsheets/tmux.md).

**Testing tmux config:** use an isolated server (`tmux -L test -f ./tmux.conf new -d`, then `list-keys`, then `kill-server`) rather than the user's live server. A running server keeps old bindings until `prefix + r` / `tmux source ~/.tmux.conf`.

### Plugin installation

All three install scripts install plugins automatically: `nvim --headless +PlugInstall +qa` (not in `install_server.sh`, since `init.server.vim` has no plugins) and `~/.tmux/plugins/tpm/bin/install_plugins` (works without a running tmux server). `prefix + I` (capital) is only the manual fallback.

## File Structure

- `zshrc` — Starship prompt, plugins, aliases, functions, keybindings
- `starship.toml` — Prompt configuration with Catppuccin Mocha
- `tmux.conf` — Session management, plugins, vim navigation
- `init.vim` — vim-plug, coc.nvim (LSP), Catppuccin theme (symlinked to `~/.config/nvim/init.vim`)
- `CHEATSHEET.md` — Quick reference (view with `glow -p CHEATSHEET.md`)
- `cheatsheets/` — Individual guides for tmux, vim, zsh, tools

## Installation

See `README.md` for setup instructions. Key point: `install.sh` symlinks these files into `~/.config/` and `~`, so edits here are live immediately.

## Windows (`windows/`)

`windows/install.ps1` is the Windows counterpart of `install_nosudo.sh`: winget packages, configs, Windows Terminal fragment, vim-plug, spell files, `:PlugInstall`. No zsh/tmux on Windows; Git Bash (`windows/bashrc`) and PowerShell (`windows/powershell_profile.ps1`) mirror `zshrc` where it makes sense.

- **Shared files:** `init.vim` and `starship.toml` are used unchanged on Windows. Keep them cross-platform: no shell pipes or `/dev/null` in `system()` calls (nvim on Windows runs them through cmd.exe). Use the list form, e.g. `systemlist(['git', ...])`, as `GitBranch()` does.
- **nvim paths on Windows:** config `%LOCALAPPDATA%\nvim\init.vim`, data (`stdpath('data')`) `%LOCALAPPDATA%\nvim-data`. vim-plug goes into `nvim-data\site\autoload`, spell files into `nvim-data\site\spell`. The `~/.local/share/nvim/...` paths in `init.vim` (plugged, undodir) work as-is on Windows (`~` = `%USERPROFILE%`).
- **Encoding:** `install.ps1` and `powershell_profile.ps1` must stay ASCII-only (Windows PowerShell 5.1 reads BOM-less files as ANSI). Write files with Git Bash heredocs or the editor tool, never PowerShell `echo >`/`Out-File` (UTF-16). `.gitattributes` forces LF so a clone with `core.autocrlf=true` can't break `bashrc`.
- **Symlink vs copy:** symlinks need Developer Mode or admin; otherwise `install.ps1` copies and edits in the repo are not live until it's re-run.
- **Windows Terminal:** themed via a JSON fragment (`%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\setup_workspace\`), always copied, never touching `settings.json`. The `updates` GUIDs are Windows Terminal's fixed GUIDs for Git Bash, Windows PowerShell and cmd.
- **PowerShell aliases:** `gc`, `gp`, `gl` are built-in aliases (Get-Content, Get-ItemProperty, Get-Location); the profile removes them so the git shortcuts match `zshrc`.

### Autocompletion popup (coc.nvim)

The popup while typing is coc.nvim's default completion menu; `init.vim` has no completion mappings and no `coc-settings.json` exists. Keys: `Ctrl-n`/`Ctrl-p` select, `Ctrl-y` accept, `Ctrl-e` close; `Tab`/`Enter` are deliberately not mapped (user's choice for now, documented in `cheatsheets/vim.md`). Commit `2ec92ed` ("removed autocomplete from vim") only set `formatoptions-=ro` (no comment-leader repeat); it did not touch completion.
