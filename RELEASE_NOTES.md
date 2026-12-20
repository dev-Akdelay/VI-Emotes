## VI Emotes v2.0.1 (Hotfix)

> [!IMPORTANT]
> # IF YOU HAVE ANY ISSUES, UPDATE [VISE](https://github.com/letilav0/VISE/releases/latest) TO THE LATEST VERSION!

Hotfix for **v2.0** fixing the Left Click menu lockup ([#21](https://github.com/skicarver522/VI-Emotes/issues/21)), adding a full input-gate watchdog, fixing weapon-on-back / heavy-weapon jitter and disappearing weapons, and adding two new weapon visibility toggles.

Pose plugin: **`vi-emotes-pose.asi` 1.0.64** (was 1.0.59 in v2.0).

---

### Fixes

- **Fixed Left Mouse Button locking up all mod menus ([#21](https://github.com/skicarver522/VI-Emotes/issues/21)):**
  - `wheel_input()` assigned `walk_asked = false` before its `local` declaration, crashing `on_tick` with `attempt to modify a readonly table` right after `open_wheel(false)` had set `wheel_hold = true`.
  - Closing the wheel with KB/Mouse now releases the hold immediately (`hold = "0"`), and `wheel_release_wait` on pad has a `1.0 s` safety timeout.
  - `WH_MOUSE_LL` no longer swallows `WM_LBUTTONUP` / `WM_RBUTTONUP`, preventing stuck mouse button states.
- **Input-gate safety watchdogs (`1.0.60` / `1.0.64`):**
  - Added timeouts on both `wheel_hold` (`1.5–2.0 s`) and `wheel_open` (`2.0 s`, refreshed by `wheel_ka` every `0.5 s` while the wheel is open), plus per-tick `sync_gate_active_byte()` so other mod menus (Kerosene, vise-menu, Menyoo) always unlock automatically even if a script ever stops.
- **Fixed long guns on back & dual heavy weapons jittering / disappearing (`1.0.61–1.0.64`):**
  - Dynamic 2-bone weapon/prop group toggles (`902 <-> 904`) no longer cause `slot 0` re-arm storms or `bail=3` frame drops: the plugin now validates the immutable master skeleton prefix groups (`grp[0]`) with bounds-safe mask clamping.
  - Restricted `arm_helpers` to master group `0` and muscle/roll helper prefixes (`MH_`, `BM_`, `RB_`), preventing weapon/holster/prop attachment bones from being clamped to bind pose.
  - Added a `2.0 s` dormant grace and preserved `rate` / `rate_driven` on slot `0` rebinds/re-arms; `prepare_from_cached` and `clean_arm_helpers_after_cloth` now validate the skeleton prefix.
  - Stopped calling `TASK::CLEAR_PED_SECONDARY_TASK` every `0.15 s` (and on pose-to-pose switches), removed `_DISABLE/_ENABLE_WEAPON_SELECTION_FOR_PED` (wheel weapon keys stay blocked by `DISABLE_CONTROL_ACTION`), and removed unverified ped flag `197`.
  - Fixed weapons remaining hidden when switching from a posed emote to a GTA dance that fails to start.

### New Options (`Insert` → `Extensions & Custom Menus` → `VI Emotes` → `ANIMATION & MOVEMENT`)

- **`Hide back weapon during emotes`** — **OFF** by default (back-slung long guns stay visible during emotes).
- **`Hide hand weapon during emotes`** — **ON** by default (handheld weapons are hidden during emotes and restored when the emote ends).
- Emote list menu pages adjusted from `40` to **`53` emotes per page** (3 pages) to stay under VISE's `1024`-value limit (`1021 / 1024`).

*(Implemented in the new [`scripts/lib/vi_emotes_wpn.luau`](scripts/lib/vi_emotes_wpn.luau) helper module using `WEAPON::_SET_PED_WEAPON_ATTACH_POINT_VISIBILITY` and `WEAPON::GET_CURRENT_PED_WEAPON`.)*

---

### Install

- **Fresh install:** download **`VI-Emotes-v2.0.1.zip`** (full package with `vi-emotes-pose.asi 1.0.64`, scripts, all 157 emotes, `.vian` clips, audio, icons, and wheel fonts) and extract it directly into your VISE root folder (VODKA root, or `bin/` on `larp-more-better`).
- **Already on v2.0:** download **`VI-Emotes-v2.0.1-hotfix.zip`** (lightweight hotfix) and extract & overwrite.

Files in **`VI-Emotes-v2.0.1-hotfix.zip`**:
```text
plugins/vi-emotes-pose.asi      (1.0.64)
scripts/vi_emotes.luau
scripts/lib/vi_emotes_wpn.luau
```

After installing, `vise.log` should show `[VI Emotes] body animations: vi-emotes-pose 1.0.64`.

### Requirements

- GTA VI Xbox Series X build **1.0.2.1** on **VODKA** or **larp-more-better**.
- **Latest version of [VISE](https://github.com/letilav0/VISE/releases/latest)** (tested on **VISE 0.9.1**, optionally with the bundled **Kerosene 0.14.0-alpha**).
