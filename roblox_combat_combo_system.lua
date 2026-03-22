--[[
	Roblox Combat Combo System
	--------------------------
	Features:
	- 4 hit combo
	- Cooldown after full combo
	- Combo resets if player waits too long between hits
	- Modular structure with separate helper functions
	- Clear comments for each part

	How to use:
	1. Require this module from a LocalScript or Script.
	2. Create one combo controller per player.
	3. Call :Attack() whenever the player presses the attack button.
	4. Use the returned data to drive animations, hitboxes, sounds, etc.

	Example:
		local ComboSystem = require(path.To.roblox_combat_combo_system)
		local combo = ComboSystem.new()

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local result = combo:Attack()
				if result.Success then
					print("Play combo hit animation:", result.ComboStep)
				else
					print(result.Reason)
				end
			end
		end)
]]

local ComboSystem = {}
ComboSystem.__index = ComboSystem

-- Default settings for the combo system.
-- You can override any of these when creating a new combo controller.
local DEFAULT_CONFIG = {
	MaxCombo = 4,           -- Total number of hits in one combo chain.
	ComboResetTime = 1.2,   -- Time allowed between hits before combo resets.
	ComboCooldown = 1.0,    -- Cooldown after the final hit lands.
}

-- Creates a shallow copy so each combo instance has its own config table.
local function copyTable(original)
	local newTable = {}

	for key, value in pairs(original) do
		newTable[key] = value
	end

	return newTable
end

-- Merges user-provided config values into the default config.
local function buildConfig(customConfig)
	local config = copyTable(DEFAULT_CONFIG)

	if customConfig then
		for key, value in pairs(customConfig) do
			config[key] = value
		end
	end

	return config
end

-- Constructor for a new combo controller.
function ComboSystem.new(customConfig)
	local self = setmetatable({}, ComboSystem)

	self.Config = buildConfig(customConfig)
	self.CurrentCombo = 0       -- Current combo step, from 0 to MaxCombo.
	self.LastAttackTime = 0     -- Last time Attack() was successfully used.
	self.CooldownEndTime = 0    -- Time when the combo cooldown ends.

	return self
end

-- Returns the current time.
-- Using os.clock() keeps the timing logic simple for local combat state.
function ComboSystem:GetTime()
	return os.clock()
end

-- Checks whether the combo is currently on cooldown.
function ComboSystem:IsOnCooldown(currentTime)
	currentTime = currentTime or self:GetTime()
	return currentTime < self.CooldownEndTime
end

-- Checks whether too much time has passed since the last hit.
-- If true, the combo should return to hit 1.
function ComboSystem:ShouldResetCombo(currentTime)
	currentTime = currentTime or self:GetTime()

	if self.CurrentCombo == 0 then
		return false
	end

	local timeSinceLastAttack = currentTime - self.LastAttackTime
	return timeSinceLastAttack > self.Config.ComboResetTime
end

-- Resets the combo progress back to 0.
function ComboSystem:ResetCombo()
	self.CurrentCombo = 0
	self.LastAttackTime = 0
end

-- Starts the cooldown that happens after the final combo hit.
function ComboSystem:StartCooldown(currentTime)
	currentTime = currentTime or self:GetTime()
	self.CooldownEndTime = currentTime + self.Config.ComboCooldown
end

-- Advances the combo by one hit.
-- If the combo had expired, it starts again from hit 1.
function ComboSystem:AdvanceCombo(currentTime)
	currentTime = currentTime or self:GetTime()

	if self:ShouldResetCombo(currentTime) then
		self:ResetCombo()
	end

	self.CurrentCombo += 1
	self.LastAttackTime = currentTime

	return self.CurrentCombo
end

-- Handles what happens when the combo reaches its last hit.
-- This starts the cooldown and prepares the combo to restart later.
function ComboSystem:FinishCombo(currentTime)
	currentTime = currentTime or self:GetTime()

	self:StartCooldown(currentTime)
	self:ResetCombo()
end

-- Main entry point for attacking.
-- Returns a result table that your game can use to decide what to do next.
function ComboSystem:Attack()
	local currentTime = self:GetTime()

	-- Block attacks while the combo cooldown is active.
	if self:IsOnCooldown(currentTime) then
		return {
			Success = false,
			Reason = "Combo is on cooldown",
			ComboStep = nil,
			CooldownRemaining = self.CooldownEndTime - currentTime,
		}
	end

	-- Advance to the next combo hit.
	local comboStep = self:AdvanceCombo(currentTime)
	local reachedFinalHit = comboStep >= self.Config.MaxCombo

	-- If this was the final hit, begin cooldown immediately after returning the step.
	if reachedFinalHit then
		self:FinishCombo(currentTime)
	end

	return {
		Success = true,
		Reason = reachedFinalHit and "Final combo hit" or "Combo advanced",
		ComboStep = comboStep,
		IsFinalHit = reachedFinalHit,
		CooldownRemaining = reachedFinalHit and self.Config.ComboCooldown or 0,
	}
end

-- Optional helper so other scripts can inspect current combo state.
function ComboSystem:GetState()
	local currentTime = self:GetTime()

	return {
		CurrentCombo = self.CurrentCombo,
		LastAttackTime = self.LastAttackTime,
		CooldownEndTime = self.CooldownEndTime,
		IsOnCooldown = self:IsOnCooldown(currentTime),
		WillReset = self:ShouldResetCombo(currentTime),
	}
end

return ComboSystem
