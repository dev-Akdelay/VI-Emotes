## VI Emotes v1.2.1 (Hotfix)

Hotfix on top of **v1.2** that fixes the **forearm / clavicle regression** introduced in v1.2, blocks GTA VI's **idle stances** from bending your arms during emotes, makes **Party Mode** keep every NPC in sync while you move around, and adds a **rotation lock** while emoting.

### What's New in v1.2.1

- **Arm & Shoulder Regression Fix (`vi-emotes-pose.asi` v1.0.23)**:
  - Restored the **v1.1.1 arm look**: forearms and upper arms keep the roll the clips were authored with (v1.2 forced every elbow onto a hinge with GTA VI's bind forearm twist), and clavicles are no longer soft-clamped (shrugs and raised shoulders are back).
  - Arm/shoulder helper bones (deltoid, bicep, forearm-twist correctives) now stay live with a **runaway guard**, instead of being pinned to bind every frame (flat shoulders in v1.2).
  - New **`plugins/vi-emotes-pose.ini`** (`[arms]`) to switch any of these back to v1.2 behaviour — re-read every time you start an emote, no restart needed.

- **Idle Stances Blocked During Emotes**:
  - GTA VI's standing idle stances (crossed arms, hands on hips...) no longer kick in under a long emote and twist the arms, including the half-second glitch when switching emotes after standing still for a while.

- **Party Mode (NPC Sync) Fixes**:
  - **NPCs no longer stop dancing when you walk up to them**: NPCs switching from crowd LOD to near LOD (or rebuilding their skeleton) are automatically re-armed and rejoin **in time** with everyone.
  - **No more NPCs dropping out of the party while you move**: NPCs that briefly lose their skeleton or can't be resolved during LOD/streaming changes now wait in sync and resume, instead of falling back to a GTA dance and being re-recruited.
  - Large crowds no longer risk stalling the NPC sync worker: the area rescan and NPC upkeep are spread across frames, and a single failing job can no longer stop `Y` / wheel / Reset from responding.

- **Rotation Lock During Emotes (`Lock rotation during emotes` — ON by default)**:
  - Your character keeps facing the same way while you turn the camera during an emote (walking emotes still turn while they walk).
  - Toggleable anytime in **`Insert` -> `Extensions & Custom Menus` -> `VI Emotes` -> `Lock rotation during emotes`**.

---

### Which File Should I Download?
- **Already have VI Emotes v1.2 installed?** -> Download **`VI-Emotes-v1.2.1-hotfix.zip`** (lightweight patch: `plugins/vi-emotes-pose.asi`, `plugins/vi-emotes-pose.ini`, `scripts/vi_emotes.luau`) and extract it into your VISE root folder (`vodka\` or `larp-more-better\bin\`), overwriting existing files.
- **Fresh install (or upgrading from v1.1.1 or older)?** -> Download **`VI-Emotes-v1.2.1.zip`** (full package with all 129 emotes, audio, icons, scripts, and `vi-emotes-pose.asi` v1.0.23) and extract it into your VISE root folder.

After installing, `vise.log` should show `[VI Emotes] body animations: vi-emotes-pose 1.0.23`.

> **Requires VISE 0.6.2+** (ABI 1.7) on **VODKA 0.7.6+** or **larp-more-better 0.6.1+**.

---

### Included from v1.2
- **129 emotes across 17 wheel pages**, including 11 new Fortnite emotes and the **Experimental Prop Emote `Office Chariot`**.
- Zero-stutter emote switching (async XAudio2 loading, 64-clip RAM cache, wheel icon pre-warming).
- **Hold-Only wheel** by default (`Quick-tap emote` OFF) and controller menu conflict fix.

### Credits
- Built on **[VISE](https://github.com/letilav0/VISE)** by `letilav0`.
- Based on the RDR2 **[Emote Wheel and HUD](https://www.nexusmods.com/reddeadredemption2/mods/11628?tab=files&file_id=34928)** mod on Nexus Mods.
