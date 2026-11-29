# PP-AUDIO-001 — Audio integration

Historical baseline. [PP-AUDIO-002 refinement](AUDIO_REFINEMENT.md) supersedes the
track pool, gains/defaults, bell/rumble and SFX-zero migration described below.

29 November 2026. Main development place **127176765363804**, universe
**10772215833**. Development only; **do not publish**.

## Foundation and audit

Before this change, `Presentation` had eight empty audio slots, a stock ping for
completion and a stock landing clip for the tower. There were no authored Sound
instances in Edit, no soundtrack or ambience controller, and one saved SFX volume
in 20% increments. Roblox character sounds could not reliably represent the
server's arbitrary-gravity motor.

`AudioCatalogue` now holds real Creator Store asset IDs, attribution, theme pools,
event gains, pitch variation, shared cooldown families and preference defaults.
`AudioController` owns one local mixer under `SoundService.ParallaxAudio`:
`Master` contains the separate **Music**, **SFX** and **Ambience** SoundGroups.
`Presentation:cue` delegates to this controller. The controller never sends audio
remotes or creates server Sound instances.

Music uses shuffled bags, avoids immediate repeats, prefetches the next track and
uses four-second equal-power crossfades. Only two music decks can exist during a
transition. The outgoing deck remains audible until the incoming playhead starts.
Level changes within a theme, character deaths and respawns keep the current
track. Shared tracks can continue when changing theme. Rapid theme changes finish
the active crossfade before starting another. Important success cues briefly duck
music to 60% of its chosen channel level.

Theme pools:

- Tutorials, Levels 1–3: Quiet Interlude / Floating On Air.
- Regular, Levels 4 onward: Celestial Aurora / Ethereal Drone.
- Hangout/waiting, context 0: Floating On Air / Quiet Interlude / Celestial Aurora.

Ambience blends a low desert wind bed with a much quieter architectural rumble.
Level 5 reduces exterior wind and increases resonance. A very soft, attenuated
bell resonates near the current portal at most once every 30 seconds. It is
client-local, distance-limited and routed through Ambience.

## Integrated Creator Store assets

All are free Audio listings. IDs came from Studio Creator Store search results;
none were invented or uploaded. Lengths below are decoded Studio measurements.

| Asset | Creator | ID | Seconds | Use |
|---|---|---:|---:|---|
| Celestial Aurora | APMOfficial | [1841460294](https://create.roblox.com/store/asset/1841460294) | 181.588 | Regular/hangout music |
| Ethereal Drone | APMOfficial | [1837463526](https://create.roblox.com/store/asset/1837463526) | 122.693 | Regular music |
| Floating On Air | APMOfficial | [1836657116](https://create.roblox.com/store/asset/1836657116) | 150.178 | Tutorial/hangout music |
| Quiet Interlude | DistrokidOfficial | [125032085440264](https://create.roblox.com/store/asset/125032085440264) | 151.840 | Tutorial/hangout music |
| Desert Wind Whistley Light Gusts 1 (SFX) | ProSoundEffects | [9114057104](https://create.roblox.com/store/asset/9114057104) | 37.384 | Exterior wind |
| Rumble Ambience Interior Wind Turbo Shaft 5 (SFX) | ProSoundEffects | [9118747853](https://create.roblox.com/store/asset/9118747853) | 40.139 | Low architectural resonance |
| Magic Glows Soft Clusters Of Chiming Hits 1 (SFX) | ProSoundEffects | [9116394545](https://create.roblox.com/store/asset/9116394545) | 1.431 | Alignment, hints, rewards, respawn, requests |
| Magic Glows Soft Clusters Of Chiming Hits 2 (SFX) | ProSoundEffects | [9116394876](https://create.roblox.com/store/asset/9116394876) | 2.006 | Bridge appearance, unlock, acceptance |
| Magic Glows Soft Clusters Of Chiming Hits 4 (SFX) | ProSoundEffects | [9116395089](https://create.roblox.com/store/asset/9116395089) | 2.462 | Completion, collection, credited purchase |
| Magic Zoom Up Sharp Tubular Whoosh Fast Hiss (SFX) | ProSoundEffects | [9125648149](https://create.roblox.com/store/asset/9125648149) | 0.723 | Gravity/object rotation, jump, portal entry, death, disconnection |
| Stone Footstep 5 (SFX) | YuvoNet | [140594308250996](https://create.roblox.com/store/asset/140594308250996) | 0.495 | Footsteps/landing variation |
| Stone Footstep 6 (SFX) | YuvoNet | [82615619091463](https://create.roblox.com/store/asset/82615619091463) | 0.448 | Footsteps/landing variation |
| ui-simple-button-click | AmbientSorcery | [88442833509532](https://create.roblox.com/store/asset/88442833509532) | 0.034 | Buttons, unavailable/error feedback |
| Desk Bell Counter Service Single Ringing Din (SFX) | ProSoundEffects | [9125485591](https://create.roblox.com/store/asset/9125485591) | 4.530 | Occasional localized resonance |

Usage basis: Roblox documents Creator Store audio as free to use within Roblox
experiences, including partner music/SFX: [Audio assets](https://create.roblox.com/docs/audio/assets).
The free listing and successful decoding/playback in the target development
experience were checked. This is an in-Roblox integration; audio files were not
downloaded, generated, exported, uploaded or redistributed.

No integrated audio was inaccessible at verification. Two other loaded candidates
were deliberately excluded: Le Village Sous La Mer **1835814499** is a short
22.147-second edit; Vocal Wind **9126166227** is a voiced effect rather than the
chosen natural wind. Unselected search results, including soundtrack/game rips,
were not integrated. Asset availability can change after verification.

## Gameplay and mixing contracts

- Existing server-confirmed state/sphere snapshots drive rotation, alignment and
  optical bridge appearance/disappearance. Shared cooldowns coalesce duplicate
  state delivery. Golden object cues follow accepted object acknowledgements.
- Actual contact and successful launch from `continuous/Runtime.motion` publish
  two cosmetic root attributes. No force, collision, camera, movement validation,
  jump rule or level geometry changed. Footstep distance is projected onto the
  current gravity tangent plane; air/hold/teleport states suppress footsteps.
- The audio subject is exactly the controlled/watched avatar. Guide participants
  each hear one listener-side cue; other players' movement is not replayed into
  the mix. Local stock character Sounds are muted/restored through lifecycle
  bindings, including late additions and stock volume rewrites. Voice chat is not
  altered. Death observes both `Died` and health because gravity disables the
  automatic Dead transition; per-character deduplication prevents double cues.
- Collection follows newly verified sphere ownership. Gleams audio follows a
  positive server wallet delta. Unlock follows progression advancement; completion
  retains its existing completion-key guard and single cue. Portal entry retains
  the existing entry hook. Hint and purchase sounds follow the existing tutorial,
  authored-hint response and server credit/ownership feedback paths. Audio never
  grants hints, rewards, ownership or purchases.
- Existing Parallax buttons are bound once, including dynamically created menus.
  Requests, acceptance, cancellation, disconnection, Watch, and unavailable/error
  feedback use their existing UI/protocol paths.
- The update runs at 20 Hz, with no new physics queries or per-frame scene scan.
  SFX have a 12-voice limit, per-family cooldowns, small pitch variation and two
  footstep samples. Spatial cues use 18–180 stud inverse-tapered attenuation.
  Movement is a quiet listener-local cue so distant authored optical cameras do
  not make the controlled avatar inaudible. Templates and playlist pools are
  bounded. Teardown removes connections/voices/emitters and restores stock audio.
- Asset loading runs outside gameplay. Unavailable cues are dropped rather than
  played late; failed music candidates fall through to other tracks. One warning
  per unavailable asset replaces repeat warning spam. No placeholder IDs exist.

## Preferences

The existing Settings scroll panel now provides four sliders with 5% steps,
keyboard/gamepad increment buttons, a global mute toggle and reset-to-defaults:

| Preference | Default | Saved key |
|---|---:|---|
| Master Volume | 100% | `masterVolume` |
| Music | 35% | `musicVolume` |
| Sound Effects | 80% | existing `volume` |
| Ambience | 45% | `ambienceVolume` |
| Mute all audio | Off | `audioMuted` |

Preferences use the existing validated, acknowledged wallet save pipeline and
profile schema. Legacy SFX volume is preserved; a legacy zero volume also migrates
to global mute. Reset affects audio only. Invalid/nonfinite/out-of-range values
are rejected. Studio wallets intentionally remain in memory, including Manual;
the production persistence path is retained without accessing production records.

## Verification

- **49/49 checks passed** in the final actual two-client test. See
  `evidence/PP-AUDIO-001/multiplayer.json`. All 14 integrated assets decoded with
  nonzero lengths and advancing playheads. The test exercised the real mixer,
  acknowledged preference changes/reset, mute isolation, actual movement and
  jump/landing, Guide requests/acceptance/disconnection, one jump per listener,
  Watch subject selection, death/respawn, music continuity, shuffle, crossfade,
  saved-schema round trips, invalid preferences and client/server isolation.
- Seven isolated orientation probes (six signed cardinal axes plus an arbitrary
  normalized direction) each produced step, jump and landing cues. These probes
  were simulations of audio inputs, separate from real physics verification.
- **Real Level 2 clear:** existing `RisingPath.client.studio.luau` traversed from
  spawn to the wall, rotated gravity 90 degrees and walked into the wall-mounted
  portal without jumps or teleports. Hold drift was **0.320 studs**. Observation
  recorded **four floor steps, four wall steps, five rotation cues and one
  completion cue**. The server awarded IQ, unlocked Level 3 and transitioned
  through the existing entry path. Floating On Air continued across Level 2→3
  without restarting. Authored non-gateway geometry remained at its original
  transforms. See `evidence/PP-AUDIO-001/solo.json`.
- All **23 cue definitions** played in the isolated cue smoke check, including
  purchase/collection/error feedback. This was direct audio invocation, not a real
  purchase. Repeated alignment was suppressed; a 30-request burst admitted only
  available voices and stayed at the **12-voice** limit. Solo teardown removed
  the mixer and restored the original stock character volumes.
- The controller's warmed 1,000-step desktop microbenchmark averaged approximately
  **0.0054 ms/step**. This measures controller Lua work only, not audio decoding,
  mixer CPU, frame time or mobile performance.
- Existing **Gleams2 suite: 18/18 groups passed**, including reward/receipt
  idempotency and retry behavior. The historical Monetization suite stops at line
  45 asserting `not Config.purchasesEnabled`; the existing configuration is
  `true`, matching the prior preserved checkout direction. It was not changed to
  make an outdated test pass. No real purchase, native checkout, live record or
  sale-setting operation occurred.
- All eight changed Studio sources compile and match the repository source
  hashes. Rojo build and `git diff --check` pass. Existing Studio/plugin warnings
  include an unrelated image-type mismatch for **203785492**; no integrated audio
  ID failed final playback verification.
- Temporary test profile/remote/client append/server fixture and result attributes
  were removed. **Manual** Studio mode is restored. No publication occurred.
  Saved to the main cloud development place as **version 335**, unpublished.

The repository fixtures `tests/Audio.client.studio.luau` and
`tests/AudioMultiplayer.server.luau` are not mapped by Rojo. The client fixture is
temporarily appended to the production client so it exercises the actual
presentation controller, preference pipeline and consent remotes. It is removed
before the development save. Orientation simulation is explicitly separate from
real movement/jump/Guide checks. Playlist scheduling uses a temporary fixture
override; it does not grant or change player progression.

Physical phone/tablet/gamepad listening, headphone/speaker balance, long-session
memory profiling, real production rejoin persistence and published-server audio
authorization remain outside this Studio verification. No real checkout was
triggered. Loaded/advancing playback and measured loudness are engine evidence;
they do not establish subjective listening quality on physical devices.
