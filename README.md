# 🧟 Survival Arena

A single-player wave-based zombie survival game built in Roblox using **Rojo**, **Luau**, and **Claude Code**.

The player is trapped inside an abandoned military outpost and must survive increasingly difficult waves of zombies. Defeating enemies rewards coins that can be spent on stronger weapons and permanent upgrades.

This project is intentionally designed as a beginner-friendly Roblox game that teaches core game development concepts such as NPC AI, pathfinding, wave systems, progression systems, save data, and UI development.

---

## 🎮 Game Overview

### Genre

Wave Survival

### Perspective

Third Person

### Player Count

1 Player (Single Player Only)

### Session Length

10–30 Minutes

### Theme

Abandoned Military Outpost

---

## 🔄 Core Gameplay Loop

1. Player enters the game.
2. Tutorial message appears.
3. Wave 1 begins.
4. Zombies spawn.
5. Player defeats all zombies.
6. Coins are rewarded.
7. Intermission begins.
8. Player purchases upgrades.
9. Next wave starts.
10. Difficulty increases.
11. Repeat until the player dies.
12. Game Over screen is displayed.
13. Progress is saved.
14. Player may restart and attempt a higher score.

---

# 🏟 Arena Layout

The arena is designed to be compact and easy to navigate.

### Areas

* Center Combat Zone
* North Spawn Gate
* South Spawn Gate
* East Spawn Gate
* West Spawn Gate
* Shop Area
* Safe Intermission Zone

---

# ❤️ Player System

## Health

| Property        | Value            |
| --------------- | ---------------- |
| Starting Health | 100              |
| Maximum Health  | 100              |
| Death Condition | Health reaches 0 |

---

## Movement

| Property  | Value |
| --------- | ----- |
| WalkSpeed | 16    |
| JumpPower | 50    |

### Version 1 Restrictions

* No sprint system
* No stamina system

---

# 🪙 Currency System

### Currency Name

**Coins**

---

## Rewards

### Zombie Kills

| Enemy Type   | Reward   |
| ------------ | -------- |
| Basic Zombie | 5 Coins  |
| Fast Zombie  | 8 Coins  |
| Tank Zombie  | 20 Coins |

### Wave Completion

Reward Formula:

```text
Wave Number × 20
```

Example:

```text
Wave 5 Complete

Reward = 5 × 20

Reward = 100 Coins
```

---

# ⚔ Weapons

## Starting Weapon

### Wooden Bat

| Stat     | Value    |
| -------- | -------- |
| Damage   | 15       |
| Range    | 5 Studs  |
| Cooldown | 1 Second |

---

## Unlockable Weapons

### Baseball Bat

| Stat   | Value     |
| ------ | --------- |
| Damage | 25        |
| Cost   | 100 Coins |

---

### Iron Sword

| Stat   | Value     |
| ------ | --------- |
| Damage | 40        |
| Cost   | 250 Coins |

---

### Assault Rifle

| Stat      | Value         |
| --------- | ------------- |
| Damage    | 10 Per Bullet |
| Magazine  | 30            |
| Fire Rate | 8 Rounds/sec  |
| Cost      | 1000 Coins    |

---

# 🧟 Zombie System

## Basic Zombie

| Stat      | Value   |
| --------- | ------- |
| Health    | 50      |
| Damage    | 10      |
| WalkSpeed | 10      |
| Reward    | 5 Coins |
| Appears   | Wave 1+ |

---

## Fast Zombie

| Stat      | Value   |
| --------- | ------- |
| Health    | 40      |
| Damage    | 15      |
| WalkSpeed | 16      |
| Reward    | 8 Coins |
| Appears   | Wave 3+ |

---

## Tank Zombie

| Stat      | Value    |
| --------- | -------- |
| Health    | 200      |
| Damage    | 25       |
| WalkSpeed | 6        |
| Reward    | 20 Coins |
| Appears   | Wave 5+  |

---

# 🤖 Zombie AI

Zombie behavior follows a simple priority system:

1. Find player.
2. Move toward player.
3. Attack if in range.
4. Continue chasing while player is alive.
5. Return idle if player cannot be found.

---

## AI Settings

| Property        | Value     |
| --------------- | --------- |
| Detection Range | 100 Studs |
| Attack Range    | 4 Studs   |
| Attack Cooldown | 1 Second  |

### Pathfinding Requirements

* Use Roblox PathfindingService
* Navigate around obstacles
* Recalculate paths every 2 seconds
* Recover from blocked paths

---

# 🌊 Wave System

## Waves

| Wave | Zombies |
| ---- | ------- |
| 1    | 5       |
| 2    | 8       |
| 3    | 12      |
| 4    | 16      |
| 5    | 20      |

### Wave 6+

```text
Zombie Count = Wave Number × 5
```

---

## Wave Flow

```text
Start Wave
    ↓
Spawn Enemies
    ↓
Combat
    ↓
All Enemies Defeated
    ↓
Grant Rewards
    ↓
15 Second Intermission
    ↓
Start Next Wave
```

---

# 🛒 Upgrade Shop

## Health Upgrade

```text
+20 Max Health
Cost: 100 Coins
Max Purchases: 5
```

---

## Damage Upgrade

```text
+10% Damage
Cost: 150 Coins
Max Purchases: 5
```

---

## Speed Upgrade

```text
+2 WalkSpeed
Cost: 120 Coins
Max Purchases: 5
```

---

# 💾 Save Data

## Saved

* Coins
* Highest Wave Reached
* Purchased Weapons
* Purchased Upgrades

---

## Not Saved

* Current Health
* Current Wave
* Active Match State

---

# 🖥 User Interface

## Main HUD

Displays:

* Health
* Coins
* Current Wave
* Zombies Remaining

---

## Wave Banner

Examples:

```text
WAVE 1

INTERMISSION

BOSS INCOMING
```

---

## Game Over Screen

Displays:

* Highest Wave Reached
* Zombies Killed
* Coins Earned
* Personal Best

---

# 🔊 Audio Requirements

Required sound effects:

* Zombie Groan
* Zombie Attack
* Bat Swing
* Sword Swing
* Gunshot
* Wave Start
* Wave Complete
* Coin Reward
* Game Over

---

# 🛠 Technical Requirements

This project is strictly single-player.

### Not Allowed

* Multiplayer systems
* Matchmaking
* Teams
* PvP
* Network ownership management
* Player synchronization systems

---

# 📁 Project Structure

```text
src/
│
├── ServerScriptService/
│   ├── GameManager/
│   │   ├── WaveManager.lua
│   │   ├── ZombieManager.lua
│   │   ├── RewardManager.lua
│   │   ├── DataManager.lua
│   │   └── ShopManager.lua
│   │
│   └── NPC/
│       └── ZombieAI.lua
│
├── Shared/
│   └── Config/
│       ├── Weapons.lua
│       ├── Zombies.lua
│       ├── Waves.lua
│       └── Upgrades.lua
│
└── Client/
    ├── UI/
    │   ├── HUDController.lua
    │   ├── WaveUI.lua
    │   └── ShopUI.lua
    │
    └── Weapons/
        └── WeaponController.lua
```

---

# 🤝 Development Rules

This repository follows a strict specification-driven development process.

### Claude Code Rules

* Do not invent mechanics.
* Do not add multiplayer features.
* Do not modify gameplay formulas without approval.
* Do not create weapon types not listed in this document.
* Implement systems exactly as specified.
* Ask for clarification when requirements are unclear.

This README is the project's source of truth.
