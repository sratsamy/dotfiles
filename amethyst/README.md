# Amethyst

Replacement for `../aerospace`. Amethyst is an automatic tiling WM (xmonad-style)
rather than a tree WM, so the config shape is different but the two features you
wanted from AeroSpace are both here.

## Files

| File | Linked to | Notes |
| --- | --- | --- |
| `amethyst.yml` | `~/.config/amethyst/` (whole dir symlinked) | Overrides the in-app Preferences UI |
| `layouts/accordion.js` | symlinked *into* `~/Library/Application Support/Amethyst/Layouts/` | Only this path is scanned — no XDG support for layouts as of 0.25.1 |

## Set up on a new Mac

An agent or a person can follow these steps on a Mac that has this dotfiles
repo pulled. Run the steps in order, and check each result before the next
step. `../bootstrap.2026.sh` has the same install commands.

### 1. Check the dotfiles link

`~/.dotfiles` must point at this repo.

```sh
ls -la ~/.dotfiles
ls ~/.dotfiles/amethyst/amethyst.yml ~/.dotfiles/amethyst/layouts/accordion.js
```

If `~/.dotfiles` does not exist, link it to the repo folder:

```sh
ln -s ~/code/dotfiles ~/.dotfiles
```

### 2. Stop AeroSpace

AeroSpace and Amethyst must not run at the same time.

```sh
pgrep -lf -i aerospace && osascript -e 'quit app "AeroSpace"'
```

Tell the user to remove AeroSpace from System Settings > General > Login Items.

### 3. Install Amethyst

```sh
brew install --cask amethyst
```

If Homebrew is not installed or is blocked, tell the user to download
Amethyst from https://github.com/ianyh/Amethyst/releases and drag it to
`/Applications`.

### 4. Link the config and the accordion layout

Before you link, look at the targets. If `~/.config/amethyst` or the layout
link already exists, show it to the user and ask before you replace it.

```sh
ls -la ~/.config/amethyst ~/Library/Application\ Support/Amethyst/Layouts 2>&1

ln -s ~/.dotfiles/amethyst ~/.config/amethyst
mkdir -p ~/Library/Application\ Support/Amethyst/Layouts
ln -s ~/.dotfiles/amethyst/layouts/accordion.js ~/Library/Application\ Support/Amethyst/Layouts/accordion.js
defaults write com.amethyst.Amethyst disable-dotfile-conflict-warning -bool true
```

`Layouts` must be a real folder with `accordion.js` linked into it. Do not
link the `Layouts` folder itself: Amethyst then ignores the layout without an
error.

### 5. Start Amethyst and give it Accessibility permission

An agent cannot grant this permission. The user must do it.

```sh
open -a Amethyst
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
```

Tell the user:

1. Find Amethyst in the list and turn it on.
2. If Amethyst is not in the list, click `+`, select `/Applications/Amethyst.app`, and click Open.
3. Confirm with the password or Touch ID.
4. Press `alt+shift+z` to relaunch Amethyst.

If the switch is greyed out, an MDM profile blocks it. The user must ask IT
to allow Amethyst.

### 6. Verify

```sh
pgrep -lf Amethyst
defaults read com.amethyst.Amethyst | grep select-accordion-layout
```

Both commands must print a line. Then ask the user to press `alt+/`. A
popup with the layout name must appear in the middle of the screen.

If `alt+/` does nothing, another app (Raycast, Alfred, an input-source
switcher) uses that shortcut. Change `cycle-layout` in `amethyst.yml`. Do not use
`alt+space`: Alfred uses it.

### 7. Optional

Tell the user they can turn on "Start at login" in Amethyst Preferences >
General. `amethyst.yml` cannot set it.

## The two features

**Auto fullscreen** — built in: the `fullscreen` layout (`alt+d`) gives every
window the whole screen and `alt+h` / `alt+l` cycles which one is on top. No
peeking neighbours.

**Accordion** — not built in; `layouts/accordion.js` implements it against
Amethyst's custom-layout JS API. It is the equivalent of AeroSpace's
`default-root-container-layout = 'accordion'` with `accordion-padding = 30`:
every window is full screen, the focused one is inset by 30px on whichever
side has a neighbour, so you see a sliver of the window before/after it in the
stack. It is first in `layouts:`, so it is the default layout. `alt+,` selects
it, matching the old `alt-comma = 'layout accordion ...'` binding.

Padding is adjustable live: `alt+-` / `alt+=` shrink/grow it, `alt+0` resets to
30. Set `AXIS = "vertical"` at the top of `accordion.js` to make neighbours peek
top/bottom instead of left/right.

## Keybindings

`mod1` = `alt`, `mod2` = `alt+shift`, matching the AeroSpace bindings.

| Keys | Action |
| --- | --- |
| `alt+h` / `alt+l` | focus prev / next window in the stack |
| `alt+shift+h` / `alt+shift+l` | swap focused window prev / next |
| `alt+m` / `alt+shift+enter` | focus main / promote to main |
| `alt+/` | cycle layout (no backward key) |
| `alt+,` `alt+d` `alt+s` `alt+b` `alt+f` | accordion / fullscreen / wide / bsp / floating (tall: no key, use `alt+/`) |
| `alt+-` `alt+=` `alt+0` | accordion padding down / up / reset (main pane ratio in tall & wide) |
| `alt+p` / `alt+n` | focus prev / next screen |
| `alt+w` `alt+e` `alt+r` | focus screen 1 / 2 / 3 |
| `alt+shift+w/e/r` | throw window to screen 1 / 2 / 3 |
| `alt+shift+n` / `alt+shift+p` | move window to next / previous screen (wraps) |
| `alt+shift+1..9` | throw window to macOS Space 1..9 |
| `alt+shift+←/→` | throw window to Space left / right |
| `alt+t` / `alt+shift+t` | float this window / disable tiling |
| `alt+i` `alt+z` `alt+shift+z` | show layout / re-scan windows / relaunch |

## Differences from AeroSpace worth knowing

- **No workspaces.** Amethyst uses macOS Spaces. It can throw a window to Space
  N but cannot focus Space N (macOS owns that — `ctrl+N`). The 30+ lettered
  AeroSpace workspaces, `workspace-to-monitor-force-assignment`,
  `on-window-detected` auto-assignment, `move-all-to-workspace.sh` and
  `move-app-to-workspace.sh` have no equivalent. If that turns out to matter,
  AeroSpace's config is still in `../aerospace`.
- **No binding modes**, so the `service` / `moveapp` modes are gone.
- **No directional focus.** Focus is index-based cycling (ccw/cw), hence h/l
  only; `alt+j` / `alt+k` are unbound because a command can take just one
  binding.
- `alt+enter` is deliberately unbound here so Hammerspoon keeps the WezTerm
  dropdown (`../hammerspoon/wezterm_dropdown.lua`).

## Editing

This file overrides the Preferences UI, so change YAML, not the GUI, then
`alt+shift+z` to relaunch. Full default key list with every available option:
`/Applications/Amethyst.app/Contents/Resources/default.amethyst`.
Custom layout API: https://github.com/ianyh/Amethyst/blob/development/docs/custom-layouts.md
