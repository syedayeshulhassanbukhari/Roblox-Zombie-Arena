# Zombie Arena Progress

## Current Status

- Core combat loop is implemented.
- Wave progression and intermission flow exist in `src/ServerScriptService/GameManager/WaveManager.lua`.
- Weapon attack handling and melee/ranged damage exist in `src/ServerScriptService/GameManager/WeaponManager.lua`.
- `Tommy Gun` is added to weapon config and the client-side weapon controller distinguishes melee from ranged tools.
- Boss logic and zombie type distribution are present in `src/ServerScriptService/GameManager/ZombieManager.lua`.
- Shop and save data flow are wired through `ShopManager`, `CoinManager`, and `DataManager`.

## Design Update

### Wave progression plan

- Waves 1–4: only simple zombies from `ZombieTemplate`
- Wave 5: boss wave with a King Zombie plus supporting simple zombies
- After Wave 5 completes, Level 2 becomes unlocked

### Enemy tiers

- `ZombieTemplate`: simple zombies used for Waves 1–4
- Boss: King Zombie mini-boss appears on Wave 5
- Future waves may add stronger zombie variants after Level 2 unlocks

## What is done

- Added `Tommy Gun` to `src/Shared/Config/Weapons.lua`
- Implemented ranged and melee damage separation
- Added boss wave banner in wave manager
- Added placeholder boss logic in zombie manager

## Pending work

- Align wave system to actual level design:
  - Waves 1-4 spawn simple zombies only
  - Wave 5 spawns boss + simple zombies
- Implement level unlock UI and level transition flow
- Build GUI for:
  - wave banners / boss warnings
  - intermission shop state
  - HUD stat display
  - Game over screen and personal best
- Polish arena layout and spawn points
- Confirm and place actual `StarterPack` weapon assets

## Next actions

1. Update `src/Shared/Config/Waves.lua` and `src/ServerScriptService/GameManager/WaveManager.lua` to match the player progression plan.
2. Add UI feedback for unlocking Level 2 after the boss wave.
3. Confirm the `King Zombie Mini-Boss` template and boss spawn behavior in `ZombieManager.lua`.
4. Improve HUD and shop UI to show wave, coins, health, and zombies remaining.
5. Continue refining the arena layout for Level 1 and Level 2.

## Notes

- This project is currently single-player only.
- The current gameplay is focused on establishing a stable wave and weapon system before polishing visuals and UI.
- `Progress.md` is intended as the working tracker for the next development phase.
