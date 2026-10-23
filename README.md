# QueueAlert

A tiny World of Warcraft addon that plays your own sound file when a dungeon or
LFG group is ready to be accepted (the "queue pop"), so you never miss it while
alt-tabbed.

Updated for **Midnight 12.1.5** — `## Interface: 120105` (plus `120107` for the
upcoming 12.1.7 PTR), which is the current live client.

## Install

1. Copy this folder into
   `World of Warcraft\_retail_\Interface\AddOns\QueueAlert`.
   The folder **must** be named `QueueAlert`, because the game only loads
   `AddOns\QueueAlert\QueueAlert.toc`.
2. Start the game, or `/reload` if it is already running.

The addon list should show it as "QueueAlert" with no "out of date" flag.

## Usage

- The alert plays automatically on `LFG_PROPOSAL_SHOW` (the dungeon-ready dialog).
- `/qa test` — play the alert now, to check volume.
- To change the sound, replace `alert.ogg` with any `.ogg` or `.mp3` file.
- The sound is played on the **Master** channel, so the Effects slider does not
  silence it. To tie it to the Effects slider instead, change `SOUND_CHANNEL` to
  `"SFX"` at the top of `QueueAlert.lua`.

## Compatibility notes (Midnight 12.x)

Midnight reworked a lot of the addon API (secret values, removal of CLEU, `C_*`
namespaces, stricter secure-frame rules). This addon deliberately only touches
APIs that are still current in 12.1.5:

| API / event | Status |
| --- | --- |
| `LFG_PROPOSAL_SHOW` | Still fired when the LFG proposal / dungeon-ready dialog appears (payload: none). |
| `PlaySoundFile(path, channel)` | Unchanged: still accepts an addon-relative path to a `.ogg`/`.mp3` and a channel (`Master`, `SFX`, ...). |
| `PlaySound(soundKitID, channel)` + `SOUNDKIT` | Used only as a fallback if the custom file cannot play. |
| `CreateFrame`, `SlashCmdList` | Unchanged. |

Nothing here touches combat data, the combat log, secure frames or addon
messaging, so none of the 12.0 restrictions apply to it.

## Changelog

### 1.1.0 — Midnight 12.1.5
- TOC interface updated `120001` → `120105` (`120107` added for the 12.1.7 PTR),
  so the addon no longer loads flagged as out of date.
- Sound path is derived from the addon name instead of hardcoding `QueueAlert`,
  so renaming the folder does not break the alert.
- Falls back to Blizzard's ready-check sound if `alert.ogg` cannot be played,
  and prints a one-time warning instead of failing silently.
- Repeated `LFG_PROPOSAL_SHOW` events no longer double-play the alert.
- Added `/qa test` to preview the alert.
- Wrapped playback in `pcall` so a bad sound file can never raise a Lua error.

### 1.0.0
- Initial version: `LFG_PROPOSAL_SHOW` → `alert.ogg` on the Master channel.
