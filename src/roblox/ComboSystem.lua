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
		local ComboSystem = require(path.To.ComboSystem)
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

local DEFAULT_CONFIG = {
	MaxCombo = 4,
	ComboResetTime = 1.2,
	ComboCooldown = 1.0,
}

local function copyTable(original)
	local newTable = {}

	for key, value in pairs(original) do
		newTable[key] = value
	end

	return newTable
end

local function buildConfig(customConfig)
	local config = copyTable(DEFAULT_CONFIG)

	if customConfig then
		for key, value in pairs(customConfig) do
			config[key] = value
		end
	end

	return config
end

function ComboSystem.new(customConfig)
	local self = setmetatable({}, ComboSystem)

	self.Config = buildConfig(customConfig)
	self.CurrentCombo = 0
	self.LastAttackTime = 0
	self.CooldownEndTime = 0

	return self
end

function ComboSystem:GetTime()
	return os.clock()
end

function ComboSystem:IsOnCooldown(currentTime)
	currentTime = currentTime or self:GetTime()
	return currentTime < self.CooldownEndTime
end

function ComboSystem:ShouldResetCombo(currentTime)
	currentTime = currentTime or self:GetTime()

	if self.CurrentCombo == 0 then
		return false
	end

	local timeSinceLastAttack = currentTime - self.LastAttackTime
	return timeSinceLastAttack > self.Config.ComboResetTime
end

function ComboSystem:ResetCombo()
	self.CurrentCombo = 0
	self.LastAttackTime = 0
end

function ComboSystem:StartCooldown(currentTime)
	currentTime = currentTime or self:GetTime()
	self.CooldownEndTime = currentTime + self.Config.ComboCooldown
end

function ComboSystem:AdvanceCombo(currentTime)
	currentTime = currentTime or self:GetTime()

	if self:ShouldResetCombo(currentTime) then
		self:ResetCombo()
	end

	self.CurrentCombo += 1
	self.LastAttackTime = currentTime

	return self.CurrentCombo
end

function ComboSystem:FinishCombo(currentTime)
	currentTime = currentTime or self:GetTime()

	self:StartCooldown(currentTime)
	self:ResetCombo()
end

function ComboSystem:Attack()
	local currentTime = self:GetTime()

	if self:IsOnCooldown(currentTime) then
		return {
			Success = false,
			Reason = "Combo is on cooldown",
			ComboStep = nil,
			CooldownRemaining = self.CooldownEndTime - currentTime,
		}
	end

	local comboStep = self:AdvanceCombo(currentTime)
	local reachedFinalHit = comboStep >= self.Config.MaxCombo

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
