local Weapons = {
	["Wooden Bat"] = {
		Name = "Wooden Bat",
		Damage = 15,
		Range = 5,
		AttackCooldown = 1,
		Cost = 0, -- Starting weapon
	},
	["Baseball Bat"] = {
		Name = "Baseball Bat",
		Damage = 25,
		Range = 5,
		AttackCooldown = 1,
		Cost = 100,
	},
	["Iron Sword"] = {
		Name = "Iron Sword",
		Damage = 40,
		Range = 6,
		AttackCooldown = 0.8,
		Cost = 250,
	},
	["Assault Rifle"] = {
		Name = "Assault Rifle",
		Damage = 10,
		Range = 100,
		AttackCooldown = 0.125, -- 8 rounds per second
		Cost = 1000,
	}
}

return Weapons
