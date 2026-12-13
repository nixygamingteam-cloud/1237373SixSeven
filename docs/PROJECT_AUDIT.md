# Project audit and production baseline

Status: foundation in progress; no playable representative level or APK has been verified.

## Understanding and coverage

The project is an offline, landscape, side-view Godot action-adventure. Apparent depth may be achieved with layered 2D artwork and parallax; gameplay, collisions and camera remain strictly side-on. The public title is undecided. Part One targets a connected, bounded world and approximately 5–8 hours, pending playtesting.

| Requirement | Status / first acceptance gate |
|---|---|
| Offline campaign, two figures, controlled branches, two endings | Design constraints recorded; narrative and campaign not implemented |
| Movement including slide and ledge grab | Basic movement foundation only; validate all states on touch before acceptance |
| Hybrid combat, distinct enemies and encounters | Not implemented; first level needs one readable enemy and melee |
| TOMB_01_ENTRY_HALL, environmental challenge, discovery and exit | Designed in outline only; not yet implemented or tested |
| Checkpoints, versioned saves, migration and recovery | Architecture proposed; not implemented |
| Hand-painted 2D art, animation, 3–5 subtle depth layers | Not supplied or approved; no production-ready art exists |
| Landscape touch UI, safe areas, menus, accessibility | Not implemented; prototype keyboard input is not a mobile control scheme |
| Audio buses and offline licensed content | Buses configured; audio and hooks not implemented |
| Android and iOS | Android CI export configured but not verified; iOS export, signing and device testing remain |
| QA, profiling, legal and store release | Not performed; no release claim |

## Fixed decisions and assumptions

Fixed: Godot; 2D side view; offline single player; no pixel art or 3D gameplay; two ambiguous figures, two earned endings, branching that reconverges; 64 px base grid; TOMB_01_ENTRY_HALL first; landscape. Provisional: Godot 4.4.1 stable, GDScript and Compatibility renderer for broad mobile support; 1280×720 design canvas and 60 Hz target; 112 px protagonist art scale; debug Android package ID `org.example.forgottencivilization` (replace before release). Existing README's Six Seven name is historical, not an approved title. Keyboard controls are a temporary development aid, not a finished UX.

Open narrative dependencies: protagonist identity, established canon, history, factions, the figures' identities and choices, ending conditions and localization languages are not provided. Do not invent them as approved canon. Art direction and character master sheet require review; final devices, OS minimums, performance targets, app identifiers, signing and store accounts remain open.

## Technical architecture

Use reusable Godot scenes for player, levels, enemies, interactables and UI; scripts should communicate through signals or explicit interfaces. Data under `data/` will use stable IDs: `TOMB_01_ENTRY_HALL`, `enemy.*`, `choice.*`, `flag.*`, `item.*` and `ability.*`. Store versioned local save dictionaries including checkpoint ID, progression, choice and discovery flags, relationships, settings and schema version. Validate loaded data, supply defaults, migrate supported versions and write a temporary file before replacing the primary, retaining a previous valid backup. Define and test interrupted writes and corruption recovery before use; never silently overwrite an incompatible newer save.

Use responsive Control anchors and device safe-area conversion for HUD; account for stretch and viewport coordinates and test notches and extreme aspect ratios. Define touch actions with release/cancel handling, multi-touch and configurable control placement/scale. Keyboard actions are an additional test path. Use independent Master, Music, SFX and Ambience buses. Essential content must be bundled locally and launch without network.

Android CI uses the pinned official Godot binary/templates, JDK and Android SDK, a debug-only CI keystore, a headless import and debug APK export. The APK is an Actions artifact, not a release build. iOS needs an Xcode export/build on macOS and Apple signing for physical devices; no release credentials belong in Git. Mobile testing must verify native runtime, safe areas, save persistence, audio and offline cold launch.

## Roadmap and dependencies

1. Audit and foundation: pin engine/config, input map, test scene, CI; acceptance: clean import, runnable scene and exported debug APK in Actions. Current status: files created, validation pending.
2. Movement and camera: state machine, collision, jumps, slide and ledge grab; acceptance: transitions, landing, forgiveness and touch tests on device.
3. Vertical slice: greybox TOMB_01_ENTRY_HALL; movement teaching, telegraphed enemy, melee, environmental challenge, checkpoint, discovery and exit. Acceptance: full mandatory route, death/respawn, save reload and offline cold launch verified, plus no softlocks.
4. Production art/audio: obtain approved character sheet, create/review/clean/integrate licensed assets, animation and coherent parallax; retain source and credits. No generated placeholder is production-ready.
5. Expand connected regions, abilities, story branches and both endings only after the slice passes integration; branch consequences and both ending paths tested with persistent saves.
6. QA and release: profile devices, compatibility, thermal behavior, accessibility, localization, signing, legal notices and store builds. Release only after blockers are resolved.

## First-level outline (provisional, not built)

ID TOMB_01_ENTRY_HALL. Narrative purpose: establish isolation and an unresolved discovery without deciding unapproved canon. Suggested 64 px grid, 64×18 cells; start (2,14), exit (61,14), camera bounds cover the room. Main path: safe run and jump, introduce double jump, single enemy on a flat platform, environmental timing challenge, checkpoint, discovery, exit. Optional elevated alcove contains lore only. Platform coordinates, jump arcs, slide/ledge opportunities, enemy and hazard placements require physical blockout and measurement before approval; no mandatory jump may land inside an unavoidable enemy attack. Completion: discovery seen and exit reached. Required art: modular terrain/transitions, tomb architecture, player/enemy animation, checkpoint, mechanism, UI, backgrounds and audio; all pending.

## Risks and verification

Large scope and hand-painted animation are the primary schedule risks; unapproved story canon blocks final narrative, not a greybox. Device memory, touch ergonomics, compatibility renderer differences, safe areas, signing, CI toolchain drift and save durability require evidence. Provisional mobile budget: 60 fps target, sustained 30 fps minimum on agreed devices; measure frame time, texture memory, draw calls and heat after each milestone rather than assuming values. Estimates and device tiers require actual profiling.

Environment capability: files can be created and GitHub Actions can run after commit/push. There is no local Godot execution tool in this chat; this repository has no web entry point and FreeMilk Run cannot execute the Godot project. Actions can validate headless import and produce an APK if the workflow succeeds, but cannot replace real-device testing. Do not call any component tested until evidence exists.
