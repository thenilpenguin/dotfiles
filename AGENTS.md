# AGENTS.md — System Customization Memory

Concise, persistent decision log and context for customizing this Arch Linux system. Update whenever a decision is made.

## System Context
- **OS**: Arch Linux
- **WM / Desktop**: Hyprland + dux shell
- **Shell**: `fish`
- **Dotfiles repo**: `~/Work/dotfiles` (managed via GNU Stow; see `README.md` and `.stow-local-ignore`)
- **Currently tracked in repo**: `.config/nvim`, `.config/emacs`, `.config/fish`

## Conventions
- Document every customization decision concisely in this file so context survives long conversations and compaction.
- Prefer keeping managed configs inside `~/Work/dotfiles` (Stow layout) unless a config should stay machine-local or untracked.

## Decisions Log
- **2026-12-21**: Established `~/Work/dotfiles/AGENTS.md` as the concise persistent memory and decision log for this customization project.
