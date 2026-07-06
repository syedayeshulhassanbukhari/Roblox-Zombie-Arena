# Coin System & Upgrade Shop Specification

## Coin Rewards

### Zombie Rewards

| Zombie Type  | Coins |
| ------------ | ----- |
| Basic Zombie | 5     |
| Fast Zombie  | 8     |
| Tank Zombie  | 20    |

---

### Wave Completion Rewards

Formula:

```text
Wave Number × 20
```

Examples:

```text
Wave 1 = 20 Coins
Wave 5 = 100 Coins
Wave 10 = 200 Coins
```

---

### Total Expected Earnings

Approximate earnings:

```text
Wave 1: 45 Coins
Wave 2: 60 Coins
Wave 3: 90 Coins
Wave 4: 120 Coins
Wave 5: 200+ Coins
```

This allows the player to purchase upgrades regularly without progressing too quickly.

---

# Upgrade Shop

## Access Method

Shop is NOT always open.

Player can open shop:

* During intermission
* By clicking Shop button on HUD

Shop automatically closes when next wave starts.

---

# HUD Layout

Top Left:

```text
❤️ Health: 100 / 100
```

Top Right:

```text
🪙 Coins: 245
🌊 Wave: 5
```

Bottom Right:

```text
[ SHOP ]
```

Pressing SHOP opens upgrade menu.

---

# Shop Window Layout

```text
---------------------------------
        UPGRADE SHOP
---------------------------------

Coins: 245

[ Damage Upgrade ]
Increase weapon damage
Cost: 150

[ Buy ]

-------------------------------

[ Health Upgrade ]
+20 Max Health
Cost: 100

[ Buy ]

-------------------------------

[ Speed Upgrade ]
+2 WalkSpeed
Cost: 120

[ Buy ]

-------------------------------

[ Close ]
```

---

# Upgrade System

## Health Upgrade

Effect:

```text
+20 Max Health
```

Cost:

```text
100 Coins
```

Maximum Purchases:

```text
5
```

Maximum Health:

```text
200
```

---

## Damage Upgrade

Effect:

```text
+10% Damage
```

Cost:

```text
150 Coins
```

Maximum Purchases:

```text
5
```

Maximum Bonus:

```text
+50% Damage
```

---

## Speed Upgrade

Effect:

```text
+2 WalkSpeed
```

Cost:

```text
120 Coins
```

Maximum Purchases:

```text
5
```

Maximum WalkSpeed:

```text
26
```

Starting WalkSpeed:

```text
16
```

---

# Future Upgrades (Not Version 1)

DO NOT IMPLEMENT YET

* Critical Hit Chance
* Life Steal
* Armor
* Sprint
* Reload Speed
* Attack Cooldown Reduction
* Pet System
* Companion NPCs

---

# Data Persistence

Version 1:

Use DataStore.

Save:

* Coins
* Highest Wave
* Damage Upgrade Level
* Health Upgrade Level
* Speed Upgrade Level
* Purchased Weapons

Do Not Save:

* Current Wave
* Current Health
* Active Match State

---

# MCP Rules

Claude must implement only:

1. Coin Rewards
2. Coin Counter UI
3. Shop UI
4. Health Upgrade
5. Damage Upgrade
6. Speed Upgrade

No additional upgrades should be added without approval.

This document overrides previous economy values.
