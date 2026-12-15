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

- **Monitor Navigation Keybindings (`~/.config/hypr/bindings.lua`):**
  - Rebind `Super + Ctrl + Left/Right` (and `Up/Down`) to move focus across monitors:
    ```lua
    o.rebind("SUPER + CTRL + LEFT", "Focus on left monitor", hl.dsp.focus({ monitor = "l" }))
    o.rebind("SUPER + CTRL + RIGHT", "Focus on right monitor", hl.dsp.focus({ monitor = "r" }))
    o.bind("SUPER + CTRL + UP", "Focus on above monitor", hl.dsp.focus({ monitor = "u" }))
    o.bind("SUPER + CTRL + DOWN", "Focus on below monitor", hl.dsp.focus({ monitor = "d" }))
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
