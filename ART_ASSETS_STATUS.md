# IRON FORCE — Visual Assets Status

## Added to the Godot project

The current visual pass is generated natively in Godot 4 by `scripts/visual_factory.gd`, so it does not depend on external asset packs or a paid model service.

- **Playable character model:** layered body, head, sports visor, chest panel, shoulder pads, forearm guards, gloves, belt, boots and backpack.
- **AI participant models:** matching modular characters with varied team colors and a small identity marker.
- **Character motion:** procedural alternating arm/leg swing while moving.
- **Parachute model:** curved canopy, four suspension lines and color variations for the player and AI participants.
- **Buildings:** collision-ready structures with roof, door, inset, windows, frames, step and chimney.
- **Vegetation:** four color variants of layered canopies, branches and trunks, with quality presets controlling density.
- **World props:** street lamps with luminous bulbs and low-poly rock clusters.
- **Collectibles:** individual visual designs for medical kits, vests, backpacks, energy drinks and supply crates, with a floating/rotating presentation.
- **Environment:** filmic tone mapping, atmospheric fog, directional lighting and existing six-region island layout.

## Still required before calling the art production-ready

1. Replace the generated character meshes with custom Blender-made, UV-unwrapped, rigged models and export optimized GLB files.
2. Create proper skeletons and authored animation clips (idle, walk, run, jump, landing, parachute, emotes and transitions). Current limb motion is procedural and intentionally simple.
3. Build unique, detailed landmarks and building kits for all six regions, plus docks, interiors, roadsides, signs and environmental storytelling.
4. Add optimized PBR texture atlases, normal/roughness maps, decals, foliage materials and LOD variants.
5. Create polished UI artwork, icons, loading/lobby backgrounds and consistent typography.
6. Add ambient audio, music, UI feedback sounds, footsteps, weather and non-combat interaction effects.
7. Profile on real low-end Android devices; tune draw calls, shadows, foliage density, texture memory, thermal load and frame rate.
8. Complete full device testing: touch layout across aspect ratios, pause/resume, save persistence, match flow, memory use and long-session stability.

## Gameplay and online work still outstanding

- Online multiplayer requires a server/backend, authoritative match state, matchmaking, accounts, persistence and anti-cheat. The current 49 participants are local AI bots, not remote players.
- AI needs broader behavior testing, navigation around obstacles/buildings, better decision-making and match balancing.
- The store, friends, events and battle pass currently use local placeholder data; they are not connected to online services.
- The Android export workflow must finish successfully and the resulting APK must be installed and tested on target phones.

**Status:** the new procedural visual models are integrated in source and are being checked by the Godot validation workflow. They are a higher-detail in-engine foundation, not a claim that final hand-authored Blender assets or a commercial production art pass are complete.
