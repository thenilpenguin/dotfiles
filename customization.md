# Omarchy Customizations

Please apply these customizations to my Omarchy setup (omitting items already managed by stowed dotfiles such as `foot` and `nvim`):

- **Hyprland Input (`~/.config/hypr/input.lua`):**
  - Map Caps Lock to Control:
    ```lua
    hl.config({ input = { kb_options = "ctrl:nocaps" } })
    ```

- **Targeted Liquid Glass (Blur & Opacity) for Antigravity, `foot`, and Emacs:**
  - Keep Omarchy's global glass mode (`require("default.hypr.glass")()`) **disabled** so all other OS windows remain opaque.
  - **Hyprland Blur (`~/.config/hypr/hyprland.lua`):** Apply custom liquid-glass blur **after** `require("default.hypr.toggles")` so `toggles` does not reset it:
    ```lua
    hl.config({
      decoration = {
        blur = {
          enabled = true,
          size = 10,
          passes = 4,
          vibrancy = 0.85,
          vibrancy_darkness = 0.55,
          contrast = 1.05,
          brightness = 0.85,
          noise = 0.015,
        },
      },
    })
    ```
  - **Antigravity (`~/.config/hypr/looknfeel.lua`):**
    ```lua
    o.window("[Aa]ntigravity", { opacity = "0.90 0.90" })
    ```
  - **`foot` (`~/.config/foot/foot.ini`):** Background-only transparency (keeps text crisp):
    ```ini
    [colors-dark]
    alpha=0.90
    blur=yes

    [colors-light]
    alpha=0.90
    blur=yes
    ```
  - **Emacs (`~/.config/emacs/early-init.el`):** Background-only transparency (keeps text crisp):
    ```elisp
    (setq default-frame-alist
          '((alpha-background . 90)))
    ```

- **Scroll Direction (`~/.config/hypr/input.lua`):**
  - Configure natural scrolling for touchpads only while keeping standard wheel scrolling for physical mice:
    ```lua
    hl.config({
      input = {
        natural_scroll = false,
        touchpad = {
          natural_scroll = true,
        },
      },
    })
    ```
  - Reload Hyprland and verify with `hyprctl reload && hyprctl configerrors`.

- **Scrolling Workspace Layout & Column Resizing:**
  - In `~/.config/hypr/looknfeel.lua`, configure the scrolling layout so each window defaults to 1 full screen width (`0.97` width with subtle peek margin) and define preconfigured widths:
    ```lua
    hl.config({
      scrolling = {
        column_width = 0.97,
        explicit_column_widths = "0.5, 0.75, 0.97",
      },
    })
    ```
  - In `~/.config/hypr/bindings.lua`, rebind `Super + Alt + F` to set column full width via `layoutmsg` so focus navigation remains unlocked, and add native column resize shortcuts that work reliably across all columns (including the rightmost):
    ```lua
    o.rebind("SUPER + ALT + F", "Full width column", hl.dsp.layout("colresize 0.97"))
    o.rebind("SUPER + code:21", "Expand column width", hl.dsp.layout("colresize +conf"))
    o.rebind("SUPER + code:20", "Shrink column width", hl.dsp.layout("colresize -conf"))
    o.bind("SUPER + equal", "Expand column width", hl.dsp.layout("colresize +conf"))
    o.bind("SUPER + minus", "Shrink column width", hl.dsp.layout("colresize -conf"))
    o.rebind("SUPER + ALT + code:21", "Set column full width (0.97)", hl.dsp.layout("colresize 0.97"))
    o.rebind("SUPER + ALT + code:20", "Set column half width (0.5)", hl.dsp.layout("colresize 0.5"))
    o.bind("SUPER + ALT + equal", "Set column full width (0.97)", hl.dsp.layout("colresize 0.97"))
    o.bind("SUPER + ALT + minus", "Set column half width (0.5)", hl.dsp.layout("colresize 0.5"))
    ```

- **Idle & Display Off Behavior (`~/.config/omarchy/shell.json`):**
  - Disable screensaver and turn display off after 2 minutes of idle:
    ```json
    "idle": {
      "lock": 120,
      "screensaver": 0
    }
    ```

- **Monitor Navigation Keybindings (`~/.config/hypr/bindings.lua`):**
  - Rebind `Super + Ctrl + Left/Right` (and `Up/Down`) to move focus across monitors:
    ```lua
    o.rebind("SUPER + CTRL + LEFT", "Focus on left monitor", hl.dsp.focus({ monitor = "l" }))
    o.rebind("SUPER + CTRL + RIGHT", "Focus on right monitor", hl.dsp.focus({ monitor = "r" }))
    o.bind("SUPER + CTRL + UP", "Focus on above monitor", hl.dsp.focus({ monitor = "u" }))
    o.bind("SUPER + CTRL + DOWN", "Focus on below monitor", hl.dsp.focus({ monitor = "d" }))
    ```

- **Default Agent Keybinding (`~/.config/hypr/bindings.lua`):**
   - Rebind `Super + Shift + A` (default ChatGPT webapp) to launch the default coding agent:
     ```lua
     o.rebind("SUPER + SHIFT + A", "Agent", "omarchy-agent --pick")
     ```

- **Rclone Google Drive Bisync (`~/.config/systemd/user/rclone-bisync.{service,timer}`):**
  - The systemd user units are stowed from dotfiles (syncing `~/GoogleDrive/sync` ↔ `gdrive:sync` every 3 minutes).
  - On a new device:
    1.  Configure the `gdrive` remote: `rclone config` (do not commit `~/.config/rclone/rclone.conf`).
    2.  Create the local sync directory: `mkdir -p ~/GoogleDrive/sync`
    3.  Run the initial resync: `rclone bisync ~/GoogleDrive/sync gdrive:sync --resync`
    4.  Enable and start the timer:
        ```bash
        systemctl --user daemon-reload
        systemctl --user enable --now rclone-bisync.timer
        ```
