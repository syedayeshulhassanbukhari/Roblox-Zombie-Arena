# Survival Arena

## Project Overview

Survival Arena is a single-player wave-based survival game built in Roblox.

The player is trapped inside an arena and must survive endless waves of zombies. Each completed wave rewards coins that can be spent on weapons and upgrades. The difficulty increases over time as stronger zombie variants begin spawning.

The project is intentionally designed as a beginner-friendly Roblox game that teaches:

* NPC AI
* Pathfinding
* Wave Systems
* Health Systems
* Save Data
* Shops
* Progression Systems

This game is strictly single-player in Version 1.

No multiplayer features should be implemented.

---

# Core Gameplay Loop

1. Player enters game.
2. Tutorial message appears.
3. Wave 1 begins.
4. Zombies spawn.
5. Player defeats all zombies.
6. Reward coins granted.
7. Intermission begins.
8. Player purchases upgrades.
9. Next wave starts.
10. Difficulty increases.
11. Repeat until player dies.
12. Game Over screen displayed.
13. Progress saved.
14. Player may restart run.

---

# Game Type

Genre:
Wave Survival

Perspective:
Third Person

Player Count:
1

Session Length:
10–30 Minutes

---

# Arena Design

Theme:
Abandoned Military Outpost

Arena should be relatively small and easy to navigate.

### Areas

Center Combat Zone

North Spawn Gate

South Spawn Gate

East Spawn Gate

West Spawn Gate

Shop Area

Safe Intermission Zone

---

# Player System

## Health

Starting Health:
100

Maximum Health:
100

Death Condition:
Health reaches 0

---

## Movement

WalkSpeed:
16

JumpPower:
50

No sprint system in Version 1.

No stamina system in Version 1.

---

# Currency

Currency Name:
Coins

---

## Coin Rewards

Basic Zombie Kill:
+5 Coins

Fast Zombie Kill:
+8 Coins

Tank Zombie Kill:
+20 Coins

Wave Completion:
Wave Number × 20

Example:

Wave 5 Complete

Reward:
100 Coins

---

# Weapons

## Starting Weapon

Wooden Bat

Damage:
15

Range:
5 Studs

Attack Cooldown:
1 Second

---

## Unlockable Weapons

Baseball Bat

Damage:
25

Cost:
100 Coins

---

Iron Sword

Damage:
40

Cost:
250 Coins

---

Assault Rifle

Damage:
10 Per Bullet

Magazine:
30

Fire Rate:
8 Rounds Per Second

Cost:
1000 Coins

---

# Zombie System

## Basic Zombie

Health:
50

Damage:
10

WalkSpeed:
10

Reward:
5 Coins

Appears:
Wave 1+

---

## Fast Zombie

Health:
40

Damage:
15

WalkSpeed:
16

Reward:
8 Coins

Appears:
Wave 3+

---

## Tank Zombie

Health:
200

Damage:
25

WalkSpeed:
6

Reward:
20 Coins

Appears:
Wave 5+

---

# Zombie AI

Zombie Behavior:

1. Find player.
2. Move toward player.
3. Attack if in range.
4. Continue chasing until player dies.
5. Return idle if player not found.

---

Detection Range:
100 Studs

Attack Range:
4 Studs

Attack Cooldown:
1 Second

---

Use PathfindingService.

Required:

* Navigate around obstacles
* Recalculate paths every 2 seconds
* Recover from blocked paths

---

# Wave System

Wave 1:
5 Zombies

Wave 2:
8 Zombies

Wave 3:
12 Zombies

Wave 4:
16 Zombies

Wave 5:
20 Zombies

Wave 6+:
Wave Number × 5

---

Wave Flow

Start Wave

↓

Spawn Enemies

↓

Combat

↓

All Enemies Dead

↓

Grant Rewards

↓

15 Second Intermission

↓

Start Next Wave

---

# Upgrade Shop

## Health Upgrade

+20 Max Health

Cost:
100 Coins

Max Purchases:
5

---

## Damage Upgrade

+10% Damage

Cost:
150 Coins

Max Purchases:
5

---

## Speed Upgrade

+2 WalkSpeed

Cost:
120 Coins

Max Purchases:
5

---

# Save Data

Save:

* Coins
* Highest Wave Reached
* Purchased Weapons
* Purchased Upgrades

Do Not Save:

* Current Health
* Current Wave
* Active Match State

---

# User Interface

## Main HUD

Display:

* Health
* Coins
* Current Wave
* Zombies Remaining

---

## Wave Banner

Examples:

WAVE 1

INTERMISSION

BOSS INCOMING

---

## Game Over Screen

Display:

* Highest Wave
* Zombies Killed
* Coins Earned
* Personal Best

---

# Sound Effects

Required Sounds:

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

# Technical Requirements

This game is SINGLE PLAYER.

No multiplayer systems.

No player matchmaking.

No team systems.

No PvP.

No network ownership management.

No player synchronization logic.

---

# Rojo Project Structure

src/

ServerScriptService/

GameManager/

WaveManager.lua

ZombieManager.lua

RewardManager.lua

DataManager.lua

ShopManager.lua

NPC/

ZombieAI.lua

Shared/

Config/

Weapons.lua

Zombies.lua

Waves.lua

Upgrades.lua

Client/

UI/

HUDController.lua

WaveUI.lua

ShopUI.lua

Weapons/

WeaponController.lua

---

# MCP Development Rules

This document is the source of truth.

Claude/Antigravity must not invent mechanics.

Claude/Antigravity must not add multiplayer features.

Claude/Antigravity must not add weapon types not listed here.

Claude/Antigravity must not modify formulas unless requested.

Claude/Antigravity must implement systems exactly as defined.

If requirements are unclear, Claude should request clarification rather than making assumptions.
