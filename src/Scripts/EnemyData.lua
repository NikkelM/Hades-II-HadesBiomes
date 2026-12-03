-- Contains generic functions to handle migrating enemy data from Hades to Hades II

-- Applies modifications to base enemy objects, and then adds the new encounter objects to the game
function mod.ApplyModificationsAndInheritEnemyData(base, modifications, replacements, enemyKeyReplacements)
	local voiceCueMappings = {
		Storyteller_ = mod.VoiceoverFileNames.Storyteller .. "_",
		Charon_ = mod.VoiceoverFileNames.Charon .. "_",
		Persephone_ = mod.VoiceoverFileNames.Persephone .. "_",
		ZagreusHome_ = mod.VoiceoverFileNames.ZagreusHome .. "_",
		Intercom_ = mod.VoiceoverFileNames.Intercom .. "_",
		MegaeraHome_ = mod.VoiceoverFileNames.MegaeraHome .. "_",
		Skelly_ = mod.VoiceoverFileNames.Skelly .. "_",
		Achilles_ = mod.VoiceoverFileNames.Achilles .. "_",
	}
	local function applyVoiceCueMappings(data)
		for key, value in pairs(data) do
			if type(value) == "string" then
				for cuePrefix, cueMapping in pairs(voiceCueMappings) do
					if value:find("^/VO/" .. cuePrefix) then
						data[key] = value:gsub("^/VO/" .. cuePrefix, "/VO/" .. cueMapping)
						if key == "Cue" and cuePrefix == "Charon_" then
							data.Portrait = "ModsNikkelMHadesBiomes_Portrait_Charon_Default_01"
						end
						break
					end
				end
			elseif type(value) == "table" then
				applyVoiceCueMappings(value)
			end
		end
	end

	for oldName, newName in pairs(mod.EnemyNameMappings) do
		mod.UpdatePropertyName(modifications, oldName, newName, {}, "EnemyDataHandler modifications")
		mod.UpdatePropertyName(replacements, oldName, newName, {}, "EnemyDataHandler replacements")
	end

	-- Apply replacements/additions
	for enemyName, enemyData in pairs(replacements) do
		if not base[enemyName] then
			base[enemyName] = {}
		end
		mod.ApplyModifications(base[enemyName], enemyData, true)
	end

	-- Apply modifications
	for enemyName, enemyData in pairs(modifications) do
		if not base[enemyName] then
			base[enemyName] = {}
		end
		mod.ApplyModifications(base[enemyName], enemyData)
	end

	-- Process data inheritance and add the new data to the game's global
	base = mod.AddTableKeysSkipDupes(game.EnemyData, base, nil)

	for enemyName, enemyData in pairs(base) do
		-- Replace keys that were renamed between the games
		-- Need to replace this property first, as others might change other properties to FireInterval
		if enemyData.DefaultAIData and enemyData.DefaultAIData.FireInterval then
			enemyData.DefaultAIData.DumbFireInterval = enemyData.DefaultAIData.FireInterval
			enemyData.DefaultAIData.FireInterval = nil
		end
		mod.RenameKeys(enemyData, enemyKeyReplacements, enemyName)

		enemyData.Name = enemyName

		-- All properties will be moved to the top level in the enemy data
		local sjsonToEnemyDataMappings = {
			Life = {
				DeathGraphic = "DeathAnimation",
				DeathFx = "DeathFx",
				DeathSound = "DeathSound",
				InvulnerableFx = "InvulnerableFx",
			},
			Thing = {
				ActivateFx = "ActivateFx",
				ActivateGraphic = "ActivateAnimation",
				HighlightTopAnimOnly = "HighlightTopAnimOnly",
			},
		}

		-- Move properties from SJSON to the enemy data
		local sjsonEnemyData = mod.HadesSjsonEnemiesTable[enemyName]
		if sjsonEnemyData ~= nil then
			for parentKey, replacementKeys in pairs(sjsonToEnemyDataMappings) do
				-- Process each property within the parent key (Life/Thing)
				for oldName, newName in pairs(replacementKeys) do
					local dataSource = sjsonEnemyData
					local sourceName = enemyName
					local foundData = false

					-- Check if current enemy has the specific property
					if dataSource[parentKey] and dataSource[parentKey][oldName] ~= nil then
						foundData = true
					else
						-- Look for the property in parent enemy
						local parentEnemyName = sjsonEnemyData.InheritFrom
						if parentEnemyName and mod.HadesSjsonEnemiesTable[parentEnemyName] then
							dataSource = mod.HadesSjsonEnemiesTable[parentEnemyName]
							sourceName = parentEnemyName
							if dataSource[parentKey] and dataSource[parentKey][oldName] ~= nil then
								foundData = true
							else
								-- Look for the property in grandparent enemy
								local grandParentEnemyName = dataSource.InheritFrom
								if grandParentEnemyName and mod.HadesSjsonEnemiesTable[grandParentEnemyName] then
									dataSource = mod.HadesSjsonEnemiesTable[grandParentEnemyName]
									sourceName = grandParentEnemyName
									if dataSource[parentKey] and dataSource[parentKey][oldName] ~= nil then
										foundData = true
									end
								end
							end
						end
					end

					-- Process the found data
					if foundData and enemyData[newName] == nil then
						enemyData[newName] = dataSource[parentKey][oldName]
						mod.DebugPrint("Moved " .. parentKey .. "." .. oldName .. " from sjson " .. sourceName ..
							" into " .. newName .. " for " .. enemyName .. " with value " .. tostring(dataSource[parentKey][oldName]),
							4)
					elseif not foundData then
						mod.DebugPrint("Could not find " .. parentKey .. "." .. oldName
							.. " in sjson for " .. enemyName .. " or its parents", 4)
					else
						mod.DebugPrint("Property " .. newName .. " already exists in " .. enemyName
							.. ", not overwriting it", 4)
					end
				end
			end
		end

		if enemyData.FireWeaponOnActivationFinished ~= nil then
			enemyData.CreateProjectileOnActivationFinished = enemyData.FireWeaponOnActivationFinished
			enemyData.FireWeaponOnActivationFinished = nil
		end
		if enemyData.HitSparkScale ~= nil then
			enemyData.HitSparkScale = nil
		end
		-- Renamed keys with inverted behaviour
		if enemyData.DefaultAIData then
			if enemyData.DefaultAIData.SkipMovement ~= nil then
				enemyData.DefaultAIData.MoveWithinRange = not enemyData.DefaultAIData.SkipMovement
				enemyData.DefaultAIData.SkipMovement = nil
			end
			if enemyData.DefaultAIData.SkipStopBeforeAttack ~= nil then
				enemyData.DefaultAIData.PreAttackStop = not enemyData.DefaultAIData.SkipStopBeforeAttack
				enemyData.DefaultAIData.SkipStopBeforeAttack = nil
			end
			if enemyData.DefaultAIData.SkipStopBeforePreAttackEnd ~= nil then
				enemyData.DefaultAIData.PreAttackEndStop = not enemyData.DefaultAIData.SkipStopBeforePreAttackEnd
				enemyData.DefaultAIData.SkipStopBeforePreAttackEnd = nil
			end
			if enemyData.DefaultAIData.SkipAngleTowardTarget ~= nil then
				enemyData.DefaultAIData.PreAttackAngleTowardTarget = not enemyData.DefaultAIData.SkipAngleTowardTarget
				enemyData.DefaultAIData.SkipAngleTowardTarget = nil
			end
			if enemyData.DefaultAIData.SkipAngleTowardTargetWait ~= nil then
				enemyData.DefaultAIData.WaitForAngleTowardTarget = not enemyData.DefaultAIData.SkipAngleTowardTargetWait
				enemyData.DefaultAIData.SkipAngleTowardTargetWait = nil
			end
			if enemyData.DefaultAIData.PreAttackFlash ~= nil then
				enemyData.DefaultAIData.PreAttackThreadedFunctionName = _PLUGIN.guid ..
						"." .. "ModsNikkelMHadesBiomesPreAttackFlash"
			end
		end

		-- Always use the Olympus dialogue elements for the bosses
		if enemyData.Portrait then
			enemyData.BoxAnimation = "DialogueSpeechBubbleLight"
			enemyData.BoxExitAnimation = "DialogueSpeechBubbleLightOut"
			enemyData.NarrativeTextColor = game.Color.DialogueTextLight
			enemyData.NameplateSpeakerNameColor = game.Color.DialogueSpeakerNameOlympian
			enemyData.NameplateDescriptionColor = { 145, 45, 90, 255 }
		end
		if enemyData.SubtitleColor and enemyData.NarrativeFadeInColor == nil then
			enemyData.NarrativeFadeInColor = enemyData.SubtitleColor
		end

		local function performTextLineModifications(entry)
			if entry.Text then
				entry.Text = string.gsub(entry.Text, "{#PreviousFormat}", "{#Prev}")
			end
			if entry.Speaker then
				if entry.Speaker == "CharProtag" then
					entry.Speaker = "NPC_Zagreus_Past_01"
					entry.LineHistoryName = "NPC_Zagreus_Past_01"
				elseif entry.Speaker == "NPC_FurySister_01" then
					entry.Source = "Harpy"
				elseif entry.Speaker == "NPC_FurySister_02" then
					entry.Source = "Harpy2"
				elseif entry.Speaker == "NPC_FurySister_03" then
					entry.Source = "Harpy3"
				elseif entry.Speaker == "Minotaur" then
					entry.Source = "Minotaur"
				elseif entry.Speaker == "Theseus" then
					entry.Source = "Theseus"
				elseif entry.Speaker == "Hades" then
					entry.Source = "Hades"
				elseif entry.Speaker == "NPC_Bouldy_01" then
					entry.Speaker = "ModsNikkelMHadesBiomes_NPC_Bouldy_01"
					entry.Source = "NPC_Bouldy_01" -- Use the Hades II NarrativeFadeInColor
				elseif entry.Speaker == "NPC_Patroclus_Unnamed_01" then
					entry.Source = "NPC_Patroclus_01"
				elseif entry.Speaker == "NPC_Persephone_Unnamed_01" then
					entry.Source = "ModsNikkelMHadesBiomes_NPC_Persephone_01"
				end
			end
			if entry.Portrait then
				if entry.Portrait:find("^Portrait_Zag_") then
					entry.Portrait = entry.Portrait:gsub("^Portrait_Zag_", "ModsNikkelMHadesBiomes_Portrait_Zag_")
				elseif entry.Portrait == "Portrait_Bouldy_Default_01" then
					entry.Portrait = "ModsNikkelMHadesBiomes_Portrait_Bouldy"
				end
			end
			if entry.PortraitExitAnimation then
				if entry.PortraitExitAnimation:find("^Portrait_Zag_") then
					entry.PortraitExitAnimation = entry.PortraitExitAnimation:gsub("^Portrait_Zag_",
						"ModsNikkelMHadesBiomes_Portrait_Zag_")
				end
			end
			if entry.PreLineFunctionName then
				if entry.PreLineFunctionName == "StartFinalBossRoomIntroMusic" then
					entry.PreLineFunctionName = _PLUGIN.guid .. "." .. "StartFinalBossRoomIntroMusic"
				end
			end
			if entry.PostLineFunctionName then
				if entry.PostLineFunctionName == "StartFinalBossRoomMusic" then
					entry.PostLineFunctionName = _PLUGIN.guid .. "." .. "StartFinalBossRoomMusic"
				end
			end
			if entry.PreLineFunctionName then
				if entry.PreLineFunctionName == "StartCharonBossRoomMusic" then
					entry.PreLineFunctionName = _PLUGIN.guid .. "." .. "StartCharonBossRoomMusic"
				end
			end
			if entry.PreLineThreadedFunctionName then
				if entry.PreLineThreadedFunctionName == "PlayPreLineTauntAnimFromSource" then
					entry.PreLineThreadedFunctionName = _PLUGIN.guid .. "." .. "PlayPreLineTauntAnimFromSource"
				end
			end
			if entry.SetFlagTrue then
				-- Move potentially existing args to PostLineThreadedFunctionArgs as the game will prefer these for PostLineThreadedFunctionName over PostLineFunctionArgs
				if entry.PostLineFunctionArgs and entry.PostLineThreadedFunctionName and not entry.PostLineThreadedFunctionArgs then
					entry.PostLineThreadedFunctionArgs = entry.PostLineFunctionArgs
				end
				entry.PostLineFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSetFlag"
				entry.PostLineFunctionArgs = { FlagName = entry.SetFlagTrue, Value = true }
			end
			if entry.SetFlagFalse then
				if entry.PostLineFunctionArgs and entry.PostLineThreadedFunctionName and not entry.PostLineThreadedFunctionArgs then
					entry.PostLineThreadedFunctionArgs = entry.PostLineFunctionArgs
				end
				entry.PostLineFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSetFlag"
				entry.PostLineFunctionArgs = { FlagName = entry.SetFlagFalse, Value = false }
			end
			applyVoiceCueMappings(entry)
		end

		-- Dialogues playing before boss fights or when meeting NPCs
		local bossPresentationProperties = {
			"BossPresentationUltraSuperPriorityIntroTextLineSets",
			"BossPresentationSuperPriorityIntroTextLineSets",
			"BossPresentationHighPriorityIntroTextLineSets",
			"BossPresentationPriorityIntroTextLineSets",
			"BossPresentationIntroTextLineSets",
			"BossPresentationTextLineSets",
			"BossPresentationRepeatableTextLineSets",
			"BossPresentationNextStageTextLineSets",
			"BossPresentationNextStageRepeatableTextLineSets",
			"BossPresentationOutroTextLineSets",
			"BossPresentationOutroRepeatableTextLineSets",
			"InteractTextLineSets",
			"RepeatableTextLineSets",
			"GiftTextLineSets",
			"InteractVoiceLines",
		}
		for _, property in ipairs(bossPresentationProperties) do
			if enemyData[property] then
				-- Deduplicate TextLineSet keys that exist in both games by prepending ModsNikkelMHadesBiomes_
				local duplicateKeyRenames = {}
				for key in pairs(enemyData[property]) do
					local mappedKey = mod.MapDuplicateTextLineName(key)
					if mappedKey ~= key then
						duplicateKeyRenames[key] = mappedKey
					end
				end
				for oldKey, newKey in pairs(duplicateKeyRenames) do
					enemyData[property][newKey] = enemyData[property][oldKey]
					enemyData[property][oldKey] = nil
				end

				for key, textLineSet in pairs(enemyData[property]) do
					textLineSet.Name = key
					for index, entry in ipairs(textLineSet) do
						if type(index) == "number" and type(entry) == "table" then
							performTextLineModifications(entry)
						end
					end
					-- EndVoiceLines is either a single table, or an array of sub-tables
					for _, endVoiceLineSet in ipairs(textLineSet.EndVoiceLines or {}) do
						if type(endVoiceLineSet[1]) == "table" then
							for _, endVoiceLine in ipairs(endVoiceLineSet) do
								performTextLineModifications(endVoiceLine)
							end
						else
							performTextLineModifications(endVoiceLineSet)
						end
					end
				end
			end
		end

		-- AIStage functionality has been changed, so we need to call a modded handler
		if enemyData.AIStages then
			for _, aiStage in ipairs(enemyData.AIStages) do
				aiStage.ThreadedEvents = { { FunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesBossAIStageHandler", } }
				-- Make sure to call the modded functions
				local moddedTransitionFunctions = {
					"HydraStageTransition",
					"MinotaurFinalStageTransition",
					"TheseusChariotDismount",
					"HadesPhaseTransition",
					"CharonFightEndPresentation",
				}
				if game.Contains(moddedTransitionFunctions, aiStage.TransitionFunction) then
					aiStage.TransitionFunction = _PLUGIN.guid .. "." .. aiStage.TransitionFunction
				end
				-- Perform the mapping of the SelectPactLevelAIStage to EMStageDataOverrides
				if aiStage.SelectPactLevelAIStage then
					-- These are applied if the shrineLevel is not high enough/default behaviour for this AIStage
					local defaultAIStageOverrides = enemyData[aiStage.SelectPactLevelAIStage].Default or {}
					game.OverwriteTableKeys(aiStage, defaultAIStageOverrides)
					-- These are applied if the shrineLevel is high enough, as defined by enemy.BossDifficultyShrineRequiredCount
					-- Checking level 4 as all enemies with this property implement 4, but not necessarily the lower levels
					local emStageDataOverrides = enemyData[aiStage.SelectPactLevelAIStage][4] or {}
					-- Only add the property if it would not be empty
					if game.TableLength(emStageDataOverrides) > 0 then
						aiStage.EMStageDataOverrides = emStageDataOverrides
					end
					aiStage.SelectPactLevelAIStage = nil
				end
			end
		end

		-- For Harpy Extreme Measures
		if enemyData.AdditionalEnemySetupFunctionName then
			enemyData.SpawnEvents = { { FunctionName = enemyData.AdditionalEnemySetupFunctionName, } }
			enemyData.AdditionalEnemySetupFunctionName = nil
		end
	end

	-- Modify all enemies completely before processing inheritance, as that can mess up not-yet-modified parent enemies
	for enemyName, enemyData in pairs(base) do
		local voicelineTables = {
			"OnHitVoiceLines",
			"KillingEnemyVoiceLines",
			"LastStandReactionVoiceLines",
			"WrathReactionVoiceLines",
			"AssistEndedVoiceLines",
			"RespawningVoiceLines",
			"RespawnedVoiceLines",
			"PlayerInjuredVoiceLines",
			"InvulnerableVoiceLines",
			"OnActivationFinishedVoiceLines",
			"OnDeathVoiceLines",
			"OnCharmedVoiceLines",
			"LowHealthVoiceLines",
			"CriticalHealthVoiceLines",
			"RageFullVoiceLines",
			"EarlyExitVoiceLines",
		}
		for _, tableName in ipairs(voicelineTables) do
			if enemyData[tableName] then
				applyVoiceCueMappings(enemyData[tableName])
				if enemyData[tableName].CooldownTime then
					enemyData[tableName].Cooldowns = enemyData[tableName].Cooldowns or {}
					table.insert(enemyData[tableName].Cooldowns, {
						Name = enemyData[tableName].CooldownName or (enemyName .. "." .. tableName),
						Time = enemyData[tableName].CooldownTime,
					})
					mod.DebugPrint("Added cooldown for voiceline table " .. tableName .. " on enemy " .. enemyName, 4)
					enemyData[tableName].CooldownName = nil
					enemyData[tableName].CooldownTime = nil
				end
				for _, voicelineEntry in ipairs(enemyData[tableName]) do
					if voicelineEntry.CooldownTime then
						voicelineEntry.Cooldowns = voicelineEntry.Cooldowns or {}
						table.insert(voicelineEntry.Cooldowns, {
							Name = voicelineEntry.CooldownName or (enemyName .. "." .. tableName),
							Time = voicelineEntry.CooldownTime,
						})
						mod.DebugPrint("Added cooldown for voiceline entry in table " .. tableName .. " on enemy " .. enemyName, 4)
						voicelineEntry.CooldownName = nil
						voicelineEntry.CooldownTime = nil
					end
				end
			end
			if enemyData.AIStages and enemyData.AIStages.StageTransitionVoiceLines then
				for _, aiStage in ipairs(enemyData.AIStages) do
					if aiStage.StageTransitionVoiceLines and aiStage.StageTransitionVoiceLines.CooldownTime then
						aiStage.StageTransitionVoiceLines.Cooldowns = aiStage.StageTransitionVoiceLines.Cooldowns or {}
						table.insert(aiStage.StageTransitionVoiceLines.Cooldowns, {
							Name = aiStage.StageTransitionVoiceLines.CooldownName or
									(enemyName .. ".AIStages.StageTransitionVoiceLines"),
							Time = aiStage.StageTransitionVoiceLines.CooldownTime,
						})
						mod.DebugPrint("Added cooldown for AIStages.StageTransitionVoiceLines on enemy " .. enemyName, 4)
						aiStage.StageTransitionVoiceLines.CooldownName = nil
						aiStage.StageTransitionVoiceLines.CooldownTime = nil
					end
				end
			end
		end

		game.ProcessDataInheritance(enemyData, game.EnemyData)

		-- H1 uses per-enemy minimum depths, while H2 adds a blanket depth-three requirement to the shared Elite parent
		if enemyData.IsElite then
			enemyData.GameStateRequirements = nil
		end

		-- Need to do this after inheritance, otherwise the Outline table doesn't get taken from the parent
		if enemyData.HighlightTopAnimOnly ~= nil and enemyData.Outline then
			enemyData.Outline.HighlightTopAnimOnly = enemyData.HighlightTopAnimOnly
		end
		enemyData.HighlightTopAnimOnly = nil

		base[enemyName] = enemyData

		if enemyData.RequiredKill then
			table.insert(mod.AllRequiredKillModdedEnemyNames, enemyName)
		end
	end

	-- Don't skip duplicates, since we have already added all the new data before
	-- AddTableKeysSkipDupes also removed duplicates from base, so overwriting here will only overwrite keys we added ourselves
	game.OverwriteTableKeys(game.EnemyData, base)
end

-- Modified BaseVulnerableEnemy for all Hades enemies
mod.EnemyData.BaseVulnerableEnemy = game.DeepCopyTable(game.EnemyData.BaseVulnerableEnemy)
-- Modified BaseVulnerableEnemy just for Hades bosses, which need some modifications
mod.EnemyData.HadesBossBaseVulnerableEnemy = game.DeepCopyTable(game.EnemyData.BaseVulnerableEnemy)
-- Re-implementing this as the name is reused but allegiance flipped between the games
mod.EnemyData.ModsNikkelMHadesBiomesHadesTombstone = game.DeepCopyTable(game.EnemyData.HadesTombstone)

-- Remove data from Hades that we don't want to use (e.g. enemies in Asphodel that are already implemented in Hades II)
for _, name in ipairs(mod.EnemyNameRemovals) do
	mod.EnemyData[name] = nil
end

-- Some enemies exist in both Hades and Hades II, so we need to rename the Hades enemies
for oldName, newName in pairs(mod.EnemyNameMappings) do
	mod.UpdatePropertyName(mod.EnemyData, oldName, newName, {}, "EnemyData.lua")
	-- Update the names in dependent fields
	-- Inherit properties from this name
	mod.UpdateField(mod.EnemyData, oldName, newName, { "InheritFrom" }, "EnemyData.lua")
	-- If an enemy is spawned, this enemy cannot spawn
	mod.UpdateField(mod.EnemyData, oldName, newName, { "GeneratorData", "BlockEnemyTypes" }, "EnemyData.lua")
	-- Other enemies can spawn this enemy
	mod.UpdateField(mod.EnemyData, oldName, newName, { "SpawnOptions" }, "EnemyData.lua")
	-- Used for the Codex
	mod.UpdateField(mod.EnemyData, oldName, newName, { "GenusName" }, "EnemyData.lua")
end
-- For renamed weapon names
for oldName, newName in pairs(mod.EnemyWeaponMappings) do
	mod.UpdateField(mod.EnemyData, oldName, newName, { "WeaponOptions" }, "EnemyData.lua")
end

-- Some enemies need to be modified so much, it's easier to redefine them
-- This is true for most traps
mod.ModifyEnemyTrapData(mod.EnemyData)

-- Required modifications to the Hydra boss AIStages, so we can DeepCopyTable them onto the different Hydra heads, so the SelectPactLevelAIStage modifications can be done later on
local hydraHeadAIStages = game.DeepCopyTable(mod.EnemyData.HydraHeadImmortal.AIStages) or {}
for _, stage in ipairs(hydraHeadAIStages) do
	-- Replace the animation with the one we can keep playing for longer than the default one
	if stage.TransitionAnimation ~= nil then
		stage.TransitionAnimation = "EnemyHydraRoarFire"
		stage.TransitionEndAnimation = "EnemyHydraRoarReturnToIdle"
	end
	if stage.StartDelay ~= nil then
		stage.StartDelay = 1.0
	end
end
hydraHeadAIStages[2].SelectRandomAIStage = mod.NilValue
hydraHeadAIStages[2].RandomSpawnEncounter = { "HydraHeads1", "HydraHeads3", "HydraHeads3" }
hydraHeadAIStages[4].SelectRandomAIStage = mod.NilValue
hydraHeadAIStages[4].RandomSpawnEncounter = { "HydraHeads5", "HydraHeads6" }

-- Ported/converted default AI data
local hadesDefaultAIData = {
	DeepInheritance = true,
	MoveWithinRange = true,
	StopMoveWithinRange = false,
	PreAttackStop = true,
	PreAttackEndStop = true,
	PostAttackStop = false,
	PreAttackAngleTowardTarget = true,
	WaitForAngleTowardTarget = true,
	DontRetreatIfCharmed = false,
	AttackDistanceBuffer = 0,
	MoveSuccessDistance = 32,
	SkipSelfVelocityIfImpactSlow = false,
}

-- Replaces the key with the new value instead of modifying
-- This is done AFTER data inheritance is processed
local enemyReplacements = {
	-- #region GENERAL
	BaseVulnerableEnemy = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		-- Minimum 0.15 to allow OnDeathWeapons to fire from this unit (e.g. ChaosDeathWeaponCurse)
		DestroyDelay = 0.15,
		-- We always create the death animation on a new blank obstacle, so we don't have to time the DestroyDelay
		ManualDeathAnimation = true,
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		ActivateFadeIn = false,
		ActivateTint = false,
		ActivateStartAlpha = 1.0,
		DefaultAIData = game.DeepCopyTable(hadesDefaultAIData),
	},
	HadesBossBaseVulnerableEnemy = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		-- Minimum 0.15 to allow OnDeathWeapons to fire from this unit (e.g. ChaosDeathWeaponCurse)
		DestroyDelay = 0.15,
		DefaultAIData = game.DeepCopyTable(hadesDefaultAIData),
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		-- Prevent bosses from being stunnable by the Coat Omega Attack block
		EffectBlocks = { "BlockStun" },
	},
	-- #endregion

	-- #region TARTARUS
	-- #region TARTARUS - Regular
	BaseSpawner = {
		-- SpawnerAI doesn't exist, spawn logic is in the weapon
		AIOptions = { "AttackerAI", },
	},
	LightRanged = {
		DefaultAIData = game.DeepCopyTable(game.EnemyData.LightRanged.DefaultAIData),
	},
	LightRangedSuperElite = {
		-- Since we need to modify another property separately
		DefaultAIData = game.DeepCopyTable(game.EnemyData.LightRanged.DefaultAIData),
	},
	-- #endregion
	-- #region TARTARUS - Megaera
	-- Setting this to an empty table in the enemy doesn't work, so resetting the keys that break the animations here
	Harpy = {
		InheritFrom = { "BaseBossEnemy", "HadesBossBaseVulnerableEnemy" },
		OnKillGlobalVoiceLines = mod.NilValue,
		BossKillVoiceLines = {
			Cooldowns = { { Name = "BossVanquishedSpeech", Time = 60 }, },
			{ GlobalVoiceLines = "CatFamiliarBossFightLastHitVoiceLines" },
			{ GlobalVoiceLines = "SeleneVictoryVoiceLines" },
			{ GlobalVoiceLines = "BarelySurvivedBossFightVoiceLines" },
			{
				BreakIfPlayed = true,
				RandomRemaining = true,
				PreLineWait = 7.1,
				SuccessiveChanceToPlay = 0.2,
				RequiredMinActiveMetaUpgradeLevel = { Name = "BossDifficultyShrineUpgrade", Count = 1 },
				RequiredMinSupportAINames = 2,
				{ Cue = "/VO/MelinoeField_1089", Text = "Where are the other two..." },
				{ Cue = "/VO/MelinoeField_4249", Text = "Where are the others...?" },
				{ Cue = "/VO/Melinoe_1758",      Text = "They're gone." },
			},
			{
				BreakIfPlayed = true,
				RandomRemaining = true,
				PreLineWait = 7.1,
				SuccessiveChanceToPlay = 0.2,
				RequiredMinActiveMetaUpgradeLevel = { Name = "BossDifficultyShrineUpgrade", Count = 1 },
				{
					Cue = "/VO/MelinoeField_2064",
					Text = "Got them, Frinos.",
					GameStateRequirements = {
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "FrogFamiliar" },
						}
					},
				},
				{
					Cue = "/VO/MelinoeField_2065",
					Text = "We showed them, Toula.",
					GameStateRequirements = {
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "CatFamiliar" },
						}
					},
				},
				{
					Cue = "/VO/MelinoeField_3072",
					Text = "Got them, Gale.",
					GameStateRequirements = {
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "PolecatFamiliar" },
						}
					},
				},
			},
			{
				BreakIfPlayed = true,
				RandomRemaining = true,
				PreLineWait = 7.1,
				SuccessiveChanceToPlay = 0.2,
				{ Cue = "/VO/Melinoe_1276", Text = "She's angry with me now..." },
				{ Cue = "/VO/Melinoe_1278", Text = "Now she's upset..." },
				{ Cue = "/VO/Melinoe_0278", Text = "You shouldn't have crossed me." },
				{ Cue = "/VO/Melinoe_0277", Text = "Enough of this." },
				{
					Cue = "/VO/MelinoeField_2063",
					Text = "We did it, Frinos.",
					GameStateRequirements =
					{
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "FrogFamiliar" },
						},
					},
				},
				{
					Cue = "/VO/MelinoeField_3066",
					Text = "We did it, Raki.",
					GameStateRequirements = {
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "RavenFamiliar" },
						}
					},
				},
				{
					Cue = "/VO/MelinoeField_3068",
					Text = "Good girl, Hecuba.",
					GameStateRequirements = {
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "HoundFamiliar" },
						}
					},
				},
				{
					Cue = "/VO/MelinoeField_3073",
					Text = "Good fight, Gale.",
					GameStateRequirements = {
						{
							Path = { "GameState", "EquippedFamiliar" },
							IsAny = { "PolecatFamiliar" },
						}
					},
				},
				{ Cue = "/VO/MelinoeField_4847", Text = "No escape.", },
			},
		},
	},
	-- #endregion
	-- #endregion

	-- #region ASPHODEL
	-- #region ASPHODEL - Regular
	-- Copy pasting the enemy from Hades II, but replacing some animations and effects in modifications
	-- The name here should be the name of the enemy we use in Hades, to make sure we don't accidentally change data for the Hades II enemy
	HadesBloodlessNaked = game.DeepCopyTable(game.EnemyData.BloodlessNaked),
	HadesBloodlessNakedElite = game.DeepCopyTable(game.EnemyData.BloodlessNaked_Elite),
	HadesBloodlessGrenadier = game.DeepCopyTable(game.EnemyData.BloodlessGrenadier),
	HadesBloodlessGrenadierElite = game.DeepCopyTable(game.EnemyData.BloodlessGrenadier_Elite),
	HadesBloodlessSelfDestruct = game.DeepCopyTable(game.EnemyData.BloodlessSelfDestruct),
	HadesBloodlessSelfDestructElite = game.DeepCopyTable(game.EnemyData.BloodlessSelfDestruct_Elite),
	HadesBloodlessPitcher = game.DeepCopyTable(game.EnemyData.BloodlessPitcher),
	HadesBloodlessPitcherElite = game.DeepCopyTable(game.EnemyData.BloodlessPitcher_Elite),
	HadesBloodlessWaveFist = game.DeepCopyTable(game.EnemyData.BloodlessWaveFist),
	HadesBloodlessWaveFistElite = game.DeepCopyTable(game.EnemyData.BloodlessWaveFist_Elite),
	BloodlessNakedBerserker = game.DeepCopyTable(game.EnemyData.BloodlessBerserker),
	BloodlessNakedBerserkerElite = game.DeepCopyTable(game.EnemyData.BloodlessBerserker_Elite),
	HadesSpreadShotUnit = game.DeepCopyTable(game.EnemyData.SpreadShotUnit),
	HadesSpreadShotUnitElite = game.DeepCopyTable(game.EnemyData.SpreadShotUnit_Elite),
	-- #endregion
	-- #region ASPHODEL - Hydra
	HydraHeadImmortal = {
		InheritFrom = { "BaseBossEnemy", "HadesBossBaseVulnerableEnemy" },
		AIStages = game.DeepCopyTable(hydraHeadAIStages),
		OnKillGlobalVoiceLines = mod.NilValue,
		BossKillVoiceLines = {
			Cooldowns = { { Name = "BossVanquishedSpeech", Time = 60 }, },
			{ GlobalVoiceLines = "CatFamiliarBossFightLastHitVoiceLines" },
			{ GlobalVoiceLines = "SeleneVictoryVoiceLines" },
			{ GlobalVoiceLines = "BarelySurvivedBossFightVoiceLines" },
			{
				BreakIfPlayed = true,
				RandomRemaining = true,
				PreLineWait = 6.75,
				SuccessiveChanceToPlay = 0.33,
				{ Cue = "/VO/MelinoeField_2624", Text = "A magnificent beast, but a threat..." },
				{ Cue = "/VO/MelinoeField_2479", Text = "You picked the wrong target." },
				{ Cue = "/VO/MelinoeField_2477", Text = "Another unfortunate misunderstanding." },
				{ Cue = "/VO/MelinoeField_0165", Text = "Took me for simple prey." },
				{ Cue = "/VO/MelinoeField_0169", Text = "Hideous thing..." },
				{ Cue = "/VO/MelinoeField_3023", Text = "These always grow back..." },
				{ Cue = "/VO/MelinoeField_1123", Text = "That's enough slithering about..." },
				{ Cue = "/VO/MelinoeField_1127", Text = "I usually like snakes..." },
				{ Cue = "/VO/MelinoeField_1125", Text = "I'll cast you out each time." },
				{ Cue = "/VO/MelinoeField_1137", Text = "They won't be gone for long..." },
				{ Cue = "/VO/MelinoeField_0695", Text = "Until we meet again." },
			},
		},
	},
	-- These are all the same, but the SelectPactLevelAIStages are different and will be set accordingly in the modification handler
	HydraHeadImmortalLavamaker = {
		AIStages = game.DeepCopyTable(hydraHeadAIStages),
	},
	HydraHeadImmortalSummoner = {
		AIStages = game.DeepCopyTable(hydraHeadAIStages),
	},
	HydraHeadImmortalSlammer = {
		AIStages = game.DeepCopyTable(hydraHeadAIStages),
	},
	HydraHeadImmortalWavemaker = {
		AIStages = game.DeepCopyTable(hydraHeadAIStages),
	},
	-- #endregion
	-- #endregion

	-- #region ELYSIUM
	-- #region ELYSIUM - Minotaur
	Minotaur = {
		InheritFrom = { "BaseBossEnemy", "HadesBossBaseVulnerableEnemy" },
		OnKillVoiceLines = mod.NilValue,
		BossKillVoiceLines = {
			Cooldowns = { { Name = "BossVanquishedSpeech", Time = 60 }, },
			{ GlobalVoiceLines = "CatFamiliarBossFightLastHitVoiceLines" },
			{ GlobalVoiceLines = "SeleneVictoryVoiceLines" },
			{ GlobalVoiceLines = "BarelySurvivedBossFightVoiceLines" },
			-- TODO: More custom voicelines like for Harpy and Hydra - same as for Theseus. Ensure PreLineWait works
		},
	},
	-- #endregion
	-- #region ELYSIUM - Theseus
	Theseus = {
		InheritFrom = { "BaseBossEnemy", "HadesBossBaseVulnerableEnemy" },
		OnKillVoiceLines = mod.NilValue,
		BossKillVoiceLines = {
			Cooldowns = { { Name = "BossVanquishedSpeech", Time = 60 }, },
			{ GlobalVoiceLines = "CatFamiliarBossFightLastHitVoiceLines" },
			{ GlobalVoiceLines = "SeleneVictoryVoiceLines" },
			{ GlobalVoiceLines = "BarelySurvivedBossFightVoiceLines" },
			-- TODO: More custom voicelines like for Harpy and Hydra - same as for Minotaur. Ensure PreLineWait works
		},
	},
	-- #endregion
	-- #endregion

	-- #region STYX
	-- #region STYX - Regular
	Crawler = {
		DefaultAIData = { DeepInheritance = true, },
		WeaponOptions = { "HadesCrawlerRush" },
	},
	-- #endregion
	-- #region STYX - Minibosses
	CrawlerMiniBoss = {
		DefaultAIData = {
			DeepInheritance = true,
			PreAttackFlash = 1.0,
		},
		OnKillVoiceLines = {
			Cooldowns = { { Name = "BossVanquishedSpeech", Time = 60 }, },
			{ GlobalVoiceLines = "CatFamiliarBossFightLastHitVoiceLines" },
			{ GlobalVoiceLines = "BarelySurvivedBossFightVoiceLines" },
			{
				BreakIfPlayed = true,
				RandomRemaining = true,
				PreLineWait = 5.2,
				SuccessiveChanceToPlayAll = 0.66,
				ThreadName = "RoomThread",
				GameStateRequirements = {},
				{ Cue = "/VO/MelinoeField_0179", Text = "...Terrifying...",       PlayFirst = true },
				{ Cue = "/VO/MelinoeField_0180", Text = "Gods, what a monster..." },
				{ Cue = "/VO/MelinoeField_0181", Text = "Positively vicious...",  PlayFirst = true },
				{
					Cue = "/VO/MelinoeField_0182",
					Text = "I win this time, O King.",
					GameStateRequirements = {
						{
							PathTrue = { "GameState", "TextLinesRecord", "OdysseusAboutVerminMiniboss01" },
						}
					},
				},
				{
					Cue = "/VO/MelinoeField_0183",
					Text = "Got you again, O King.",
					GameStateRequirements = {
						{
							PathTrue = { "GameState", "TextLinesRecord", "OdysseusAboutVerminMiniboss01" },
						}
					},
				},
				{ Cue = "/VO/MelinoeField_0184", Text = "Not really dead, are you." },
			},
		},
	},
	-- #endregion
	-- #region STYX - Hades
	Hades = {
		InheritFrom = { "BaseBossEnemy", "HadesBossBaseVulnerableEnemy" },
		AssistActivatedVoiceLines = {
			Queue = "Interrupt",
			{
				{
					{
						RandomRemaining = true,
						PreLineWait = 0.05,
						Source = { SubtitleColor = game.Color.HadesVoice },
						Cooldowns = {
							{ Name = "HadesAnyQuipSpeech", Time = 10 },
						},
						-- Cerberus!!
						{ Cue = "/VO/HadesField_0625", RequiredPlayed = { "/VO/HadesField_0628" } },
						-- Cerberus!!
						{ Cue = "/VO/HadesField_0626", RequiredPlayed = { "/VO/HadesField_0628" } },
						-- Cerberus?!
						{ Cue = "/VO/HadesField_0627", RequiredPlayed = { "/VO/HadesField_0628" } },
						-- Now, Cerberus!!
						{ Cue = "/VO/HadesField_0628" },
					},
					{
						SkipAnim = true,
						NoTarget = true,
						{ Cue = "/VO/CerberusBarks2" },
					}
				},
				{
					RandomRemaining = true,
					PreLineWait = 0.25,
					UsePlayerSource = true,
					RequiredFalseBossPhase = 3,
					Cooldowns = {
						{ Name = "MelinoeAnyQuipSpeech" },
					},
					{ Cue = "/VO/MelinoeField_0918", Text = "No! Heel! Stay!" },
					{ Cue = "/VO/MelinoeField_0535", Text = "Wha...?" },
					{ Cue = "/VO/MelinoeField_0536", Text = "What?!" },
					{ Cue = "/VO/MelinoeField_0539", Text = "Blast!" },
					{ Cue = "/VO/MelinoeField_0542", Text = "Oh good...!" },
					{ Cue = "/VO/MelinoeField_3000", Text = "{#Emph}<Gasp>" },
					{ Cue = "/VO/MelinoeField_0528", Text = "Uh-oh...!" },
					{ Cue = "/VO/MelinoeField_3115", Text = "Here he comes...!", },
					{ Cue = "/VO/MelinoeField_3116", Text = "Here he comes...", },
					{
						Cue = "/VO/MelinoeField_3033",
						Text = "Hecuba, meet Cerberus!",
						GameStateRequirements = {
							{
								PathTrue = { "GameState", "EnemyKills", "InfestedCerberus" }
							},
							{
								Path = { "GameState", "EquippedFamiliar" },
								IsAny = { "HoundFamiliar" },
							},
						},
					},
				},
			},
		},
	},
	ModsNikkelMHadesBiomesHadesTombstone = {
		InheritFrom = { "BaseTrap" },
		ActivateAnimation = "ModsNikkelMHadesBiomesHadesTombstoneSpawn",
		DeathAnimation = "ModsNikkelMHadesBiomesHadesTombstoneExplode",
		ActivateFx = "nil",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesOnDeathFireProjectile",
		OnDeathFunctionArgs = {
			FunctionName = _PLUGIN.guid .. "." .. "HitByGraveHandsPresentation",
			ProjectileName = "HadesGraspingHands",
		},
	},
	-- #endregion
	-- #endregion
}

-- #region Dream Run base enemy scaling
-- DreamBiomeData for base (non-boss) H1 enemies, mirroring vanilla's per-biome base template pattern.
-- Defined before enemyModifications so they can be referenced inside it and applied before inheritance processing.
local tartarusEnemyDreamBiomeData = {
	[1] = { DataOverrides = { HealthMultiplier = 0.92, MoneyMultiplier = 1.0 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.62 } },
	[2] = { DataOverrides = { HealthMultiplier = 1.6, MoneyMultiplier = 1.15 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.38 } },
	[3] = { DataOverrides = { HealthMultiplier = 3.36, SpeedMultiplier = 1.25, MoneyMultiplier = 1.8 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.33 } },
	[4] = { DataOverrides = { HealthMultiplier = 6.0, SpeedMultiplier = 1.45, MoneyMultiplier = 2.5 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.33 } },
	[5] = { AddOutgoingDamageModifier = { PlayerMultiplier = 4.39 }, DataOverrides = { HealthMultiplier = 7.8, MoneyMultiplier = 3.0, SpeedMultiplier = 1.45 } },
	[6] = { AddOutgoingDamageModifier = { PlayerMultiplier = 5.8 }, DataOverrides = { HealthMultiplier = 10.14, MoneyMultiplier = 3.6, SpeedMultiplier = 1.45 } },
	[7] = { AddOutgoingDamageModifier = { PlayerMultiplier = 7.65 }, DataOverrides = { HealthMultiplier = 13.18, MoneyMultiplier = 4.32, SpeedMultiplier = 1.45 } },
	[8] = { AddOutgoingDamageModifier = { PlayerMultiplier = 10.1 }, DataOverrides = { HealthMultiplier = 17.14, MoneyMultiplier = 5.18, SpeedMultiplier = 1.45 } },
	[9] = { AddOutgoingDamageModifier = { PlayerMultiplier = 14.58 }, DataOverrides = { HealthMultiplier = 21.38, MoneyMultiplier = 6.21, SpeedMultiplier = 1.45 } },
	[10] = { AddOutgoingDamageModifier = { PlayerMultiplier = 19.6 }, DataOverrides = { HealthMultiplier = 26.68, MoneyMultiplier = 7.45, SpeedMultiplier = 1.45 } },
	[11] = { AddOutgoingDamageModifier = { PlayerMultiplier = 26.33 }, DataOverrides = { HealthMultiplier = 33.3, MoneyMultiplier = 8.93, SpeedMultiplier = 1.45 } },
	[12] = { AddOutgoingDamageModifier = { PlayerMultiplier = 35.4 }, DataOverrides = { HealthMultiplier = 41.54, MoneyMultiplier = 10.7, SpeedMultiplier = 1.45 } },
}

local asphodelEnemyDreamBiomeData = {
	[1] = { DataOverrides = { HealthMultiplier = 0.53, MoneyMultiplier = 0.85 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.05 } },
	[2] = { DataOverrides = { HealthMultiplier = 0.93, MoneyMultiplier = 1.0 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.62 } },
	[3] = { DataOverrides = { HealthMultiplier = 2.03, SpeedMultiplier = 1.15, MoneyMultiplier = 1.6 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.23 } },
	[4] = { DataOverrides = { HealthMultiplier = 3.66, SpeedMultiplier = 1.25, MoneyMultiplier = 2.15 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.23 } },
	[5] = { AddOutgoingDamageModifier = { PlayerMultiplier = 2.95 }, DataOverrides = { HealthMultiplier = 4.76, MoneyMultiplier = 2.58, SpeedMultiplier = 1.25 } },
	[6] = { AddOutgoingDamageModifier = { PlayerMultiplier = 3.89 }, DataOverrides = { HealthMultiplier = 6.19, MoneyMultiplier = 3.1, SpeedMultiplier = 1.25 } },
	[7] = { AddOutgoingDamageModifier = { PlayerMultiplier = 5.13 }, DataOverrides = { HealthMultiplier = 8.04, MoneyMultiplier = 3.72, SpeedMultiplier = 1.25 } },
	[8] = { AddOutgoingDamageModifier = { PlayerMultiplier = 6.77 }, DataOverrides = { HealthMultiplier = 10.45, MoneyMultiplier = 4.46, SpeedMultiplier = 1.25 } },
	[9] = { AddOutgoingDamageModifier = { PlayerMultiplier = 9.78 }, DataOverrides = { HealthMultiplier = 13.05, MoneyMultiplier = 5.35, SpeedMultiplier = 1.25 } },
	[10] = { AddOutgoingDamageModifier = { PlayerMultiplier = 13.15 }, DataOverrides = { HealthMultiplier = 16.28, MoneyMultiplier = 6.41, SpeedMultiplier = 1.25 } },
	[11] = { AddOutgoingDamageModifier = { PlayerMultiplier = 17.66 }, DataOverrides = { HealthMultiplier = 20.31, MoneyMultiplier = 7.69, SpeedMultiplier = 1.25 } },
	[12] = { AddOutgoingDamageModifier = { PlayerMultiplier = 23.73 }, DataOverrides = { HealthMultiplier = 25.34, MoneyMultiplier = 9.23, SpeedMultiplier = 1.25 } },
}

local elysiumEnemyDreamBiomeData = {
	[1] = { DataOverrides = { HealthMultiplier = 0.24, MoneyMultiplier = 0.55 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.77 } },
	[2] = { DataOverrides = { HealthMultiplier = 0.44, MoneyMultiplier = 0.65 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.22 } },
	[3] = { DataOverrides = { HealthMultiplier = 0.88, MoneyMultiplier = 1.0 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.58 } },
	[4] = { DataOverrides = { HealthMultiplier = 1.62, MoneyMultiplier = 1.35 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.58 } },
	[5] = { AddOutgoingDamageModifier = { PlayerMultiplier = 2.08 }, DataOverrides = { HealthMultiplier = 2.11, MoneyMultiplier = 1.62 } },
	[6] = { AddOutgoingDamageModifier = { PlayerMultiplier = 2.75 }, DataOverrides = { HealthMultiplier = 2.75, MoneyMultiplier = 1.94 } },
	[7] = { AddOutgoingDamageModifier = { PlayerMultiplier = 3.62 }, DataOverrides = { HealthMultiplier = 3.57, MoneyMultiplier = 2.33 } },
	[8] = { AddOutgoingDamageModifier = { PlayerMultiplier = 4.77 }, DataOverrides = { HealthMultiplier = 4.64, MoneyMultiplier = 2.8 } },
	[9] = { AddOutgoingDamageModifier = { PlayerMultiplier = 6.89 }, DataOverrides = { HealthMultiplier = 5.79, MoneyMultiplier = 3.36 } },
	[10] = { AddOutgoingDamageModifier = { PlayerMultiplier = 9.23 }, DataOverrides = { HealthMultiplier = 7.22, MoneyMultiplier = 4.04 } },
	[11] = { AddOutgoingDamageModifier = { PlayerMultiplier = 12.39 }, DataOverrides = { HealthMultiplier = 9.01, MoneyMultiplier = 4.85 } },
	[12] = { AddOutgoingDamageModifier = { PlayerMultiplier = 16.62 }, DataOverrides = { HealthMultiplier = 11.24, MoneyMultiplier = 5.82 } },
}

local styxEnemyDreamBiomeData = {
	[1] = { DataOverrides = { HealthMultiplier = 0.14, MoneyMultiplier = 0.7 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.71 } },
	[2] = { DataOverrides = { HealthMultiplier = 0.25, MoneyMultiplier = 0.7 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.14 } },
	[3] = { DataOverrides = { HealthMultiplier = 0.58, MoneyMultiplier = 0.7 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.47 } },
	[4] = { DataOverrides = { HealthMultiplier = 0.98, MoneyMultiplier = 0.7 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.47 } },
	[5] = { AddOutgoingDamageModifier = { PlayerMultiplier = 1.62 }, DataOverrides = { HealthMultiplier = 1.28, MoneyMultiplier = 1 } },
	[6] = { AddOutgoingDamageModifier = { PlayerMultiplier = 1.95 }, DataOverrides = { HealthMultiplier = 1.66, MoneyMultiplier = 1 } },
	[7] = { AddOutgoingDamageModifier = { PlayerMultiplier = 2.57 }, DataOverrides = { HealthMultiplier = 2.16, MoneyMultiplier = 1.2 } },
	[8] = { AddOutgoingDamageModifier = { PlayerMultiplier = 3.39 }, DataOverrides = { HealthMultiplier = 2.8, MoneyMultiplier = 1.2 } },
	[9] = { AddOutgoingDamageModifier = { PlayerMultiplier = 4.47 }, DataOverrides = { HealthMultiplier = 3.5, MoneyMultiplier = 1.2 } },
	[10] = { AddOutgoingDamageModifier = { PlayerMultiplier = 6.48 }, DataOverrides = { HealthMultiplier = 4.36, MoneyMultiplier = 1.5 } },
	[11] = { AddOutgoingDamageModifier = { PlayerMultiplier = 8.72 }, DataOverrides = { HealthMultiplier = 5.43, MoneyMultiplier = 1.5 } },
	[12] = { AddOutgoingDamageModifier = { PlayerMultiplier = 11.74 }, DataOverrides = { HealthMultiplier = 6.78, MoneyMultiplier = 1.5 } },
}
-- #endregion

-- Note: Modifications to Base enemy types (which are inherited from by other new enemy types) don't seem to work - need to apply the modifications to the resulting enemy directly
local enemyModifications = {
	-- #region TARTARUS
	-- #region TARTARUS - Regular
	BaseGlutton = {
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 130,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
	},
	TrainingMeleeSummon = {
		ActivateRequirements = mod.NilValue,
		DefaultAIData = {},
		AIOptions = { "IdleAI" },
		LineHistoryName = "NPC_Skelly_01",
		SubtitleColor = game.Color.SkellyVoice,
		StunAnimations = { Default = "EnemySkeletonOnHit" },
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "SkellyAssistDeath",
		ModsNikkelMHadesBiomesForceManualDeathAnimation = true,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		OnActivationFinishedVoiceLines = {
			[1] = {
				[7] = {
					RequiredTrait = mod.NilValue,
					RequiresInRun = mod.NilValue,
					GameStateRequirements = {
						{
							Path = { "CurrentRun", "Hero", "TraitDictionary" },
							HasAny = { "SkellyAssistTrait" },
						},
						{
							PathFalse = { "CurrentRun", "Hero", "IsDead" },
						},
					},
					[13] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Asphodel" },
							},
						},
					},
					[14] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Asphodel" },
							},
						},
					},
					[15] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Elysium" },
							},
						},
					},
					[16] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Elysium" },
							},
						},
					},
					[17] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Elysium" },
							},
						},
					},
					[18] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Styx" },
							},
						},
					},
					[19] = {
						RequiredBiome = mod.NilValue,
						GameStateRequirements = {
							{
								Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
								IsAny = { "Styx" },
							},
						},
					},
				},
			},
		},
		OnDeathVoiceLines = {
			[1] = {
				RequiresInRun = mod.NilValue,
				GameStateRequirements = {
					{
						PathFalse = { "CurrentRun", "Hero", "IsDead" },
					},
				},
				[6] = {
					RequiredKillEnemiesFound = mod.NilValue,
					GameStateRequirements = {
						{ PathNotEmpty = { "RequiredKillEnemies" } },
					},
				},
				[12] = {
					RequiredKillEnemiesFound = mod.NilValue,
					GameStateRequirements = {
						{ PathNotEmpty = { "RequiredKillEnemies" } },
					},
				},
				[13] = {
					RequiredMinKillEnemies = mod.NilValue,
					GameStateRequirements = {
						{
							Path = { "RequiredKillEnemies" },
							UseLength = true,
							Comparison = ">=",
							Value = 2,
						},
					},
				},
				[14] = {
					RequiredKillEnemiesFound = mod.NilValue,
					GameStateRequirements = {
						{ PathNotEmpty = { "RequiredKillEnemies" } },
					},
				},
				[15] = {
					RequiredKillEnemiesFound = mod.NilValue,
					GameStateRequirements = {
						{ PathNotEmpty = { "RequiredKillEnemies" } },
					},
				},
				[16] = {
					RequiredKillEnemiesFound = mod.NilValue,
					GameStateRequirements = {
						{ PathNotEmpty = { "RequiredKillEnemies" } },
					},
				},
				[20] = {
					RequiredTextLines = mod.NilValue,
					GameStateRequirements = {
						{
							Path = { "GameState", "TextLinesRecord" },
							HasAll = { "SkellyTrueDeathQuestComplete" },
						},
					},
				},
				[21] = {
					RequiredTextLines = mod.NilValue,
					GameStateRequirements = {
						{
							Path = { "GameState", "TextLinesRecord" },
							HasAll = { "SkellyTrueDeathQuestComplete" },
						},
					},
				},
			},
		},
	},
	PunchingBagUnit = {
		StunAnimations = { Default = "EnemyWretchGluttonOnHit" },
	},
	PunchingBagUnitElite = {
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Rifts", "Metallic", }),
	},
	PunchingBagUnitSuperElite = {
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Rifts", "Metallic", }),
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	BaseThug = {
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 130,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
	},
	HeavyMelee = {
		StunAnimations = { Default = "EnemyWretchThugOnHit" },
	},
	HeavyMeleeElite = {
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Rifts", "Metallic", }),
	},
	DisembodiedHand = {
		GenusName = "DisembodiedHand",
		StunAnimations = { Default = "EnemyWringerOnHit" },
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 130,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
		GeneratorData = {
			BlockSolo = true,
		},
	},
	DisembodiedHandElite = {
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Hex", "Metallic", }),
		GeneratorData = {
			BlockSolo = true,
		},
	},
	DisembodiedHandSuperElite = {
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Hex", "Metallic", }),
		DreamBiomeData = styxEnemyDreamBiomeData,
		GeneratorData = {
			BlockSolo = true,
		},
	},
	BaseCaster = {
		AIAggroRange = 1250,
	},
	LightRanged = {
		StunAnimations = { Default = "EnemyWretchCasterOnHit" },
		DreamBiomeData = tartarusEnemyDreamBiomeData,
		GeneratorData = {
			DifficultyRating = 7,
		},
	},
	LightRangedElite = {
		GeneratorData = {
			DifficultyRating = 18,
		},
	},
	LightRangedSuperElite = {
		DefaultAIData = {
			TakeCoverDuration = 3.0,
			AIFireTicksMin = 1,
			AIFireTicksMax = 1,
			AIFireTicksCooldown = 0.07,
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ThiefMineLayer = {
		StunAnimations = { Default = "EnemyWretchThiefOnHit" },
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 50,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
		DefaultAIData = {
			BlendTimeoutMin = 2.0,
			BlendTimeoutMax = 3.5,
			AttackWhileBlendingIntervalMin = 2.0,
			AttackWhileBlendingIntervalMax = 3.0,
			PostAttackDuration = 0.3,
			MoveWithinRange = false,
			AttackDistance = 450,
		},
	},
	ThiefMineLayerElite = {
		DefaultAIData = {
			AttackWhileBlendingIntervalMin = 1.5,
			AttackWhileBlendingIntervalMax = 2.0,
			PostAttackDuration = 0.5,
		},
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Hex", }),
		BlockAttributes = { "Blink", "HeavyArmor" },
	},
	HeavyRanged = {
		StunAnimations = { Default = "HeavyRangedCrystal4" },
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSurroundAI",
		ActivatePresentationFunctionName = _PLUGIN.guid .. "." .. "HeavyRangedActivatePresentation",
		ModsNikkelMHadesBiomesActivationFadeAnimation = "HeavyRangedCrystal4",
		ModsNikkelMHadesBiomesActivationShineAnimation = "HeavyRangedCrystal4Shine",
		ActivateDuration = 1.9,
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		Tethers = {
			[1] = { ParentDeathAnimation = "HeavyRangedCrystal1Shatter" },
			[2] = { ParentDeathAnimation = "HeavyRangedCrystal2Shatter" },
			[3] = { ParentDeathAnimation = "HeavyRangedCrystal3Shatter" },
		},
		OnDeathTetherUpwardForce = 2200,
		OnDeathTetherRandomForceMin = 800,
		OnDeathTetherRandomForceMax = 1000,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 110,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
	},
	HeavyRangedElite = {
		-- The tethers don't teleport and instead float over to the new location
		BlockAttributes = { "Blink", "ExtraDamage" },
	},
	Swarmer = {
		StunAnimations = { Default = "EnemyWretchSwarmerAlert", },
		WeaponOptions = { "HadesSwarmerMelee" },
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 80,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
	},
	SwarmerElite = {
		BlockAttributes = { "HeavyArmor", "Orbit", "SpreadHitShields" },
	},
	SwarmerSuperElite = {
		BlockAttributes = { "HeavyArmor", "Orbit", "SpreadHitShields" },
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	LightSpawner = {
		StunAnimations = { Default = "SpawnerAttackAnim", },
		WeaponOptions = { "HadesLightSpawnerSpawnerWeapon", },
		DreamBiomeData = tartarusEnemyDreamBiomeData,
		DefaultAIData = { DeepInheritance = true, },
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		OnDamagedFunctionName = "AggroSpawns",
		BlockRaiseDead = true,
		BlockCharm = true,
		BlockRespawnShrineUpgrade = true,
		PolymorphScaleOverride = 4.0,
		EliteAttributeOptions = { "Fog", "HeavyArmor", "Orbit", "Radial", },
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 90,
	},
	-- #endregion
	-- #region TARTARUS - Minibosses
	HeavyRangedSplitterMiniboss = {
		GenusName = "HeavyRangedSplitterMiniboss",
		StunAnimations = { Default = "HeavyRangedSplitterCrystalHit", },
		DreamBiomeData = tartarusEnemyDreamBiomeData,
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		OnDeathTetherUpwardForce = 2200,
		OnDeathTetherRandomForceMin = 800,
		OnDeathTetherRandomForceMax = 1000,
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesMiniBossHeavyRangedSplitterDeath",
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		ImmuneToPolymorph = true,
		IgnoreSprintPhasingStasisStun = true,
		DefaultAIData = {
			FireDuration = 4.35,
		},
		OnDamagedFireProjectiles = {
			{
				ProjectileName = "SpawnSplitterFragment",
				Requirements = { MaxUnitsByType = { HeavyRangedSplitterFragment = 12 } },
			},
		},
		OnDamagedFireProjectilesCooldown = 0.3,
		OnDamagedWeapons = mod.NilValue,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 320,
	},
	HeavyRangedSplitterMinibossSuperElite = {
		-- Overwriting auto-scaled health, slightly reducing health and armour compared to what auto-scaling would do
		MaxHealth = 1500,
		HealthBuffer = 3300,
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		StunAnimations = { Default = "HeavyRangedSplitterCrystalHit", },
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesMiniBossHeavyRangedSplitterDeath",
		-- Explicitly allow raising with Night Bloom
		BlockRaiseDead = false,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		ImmuneToPolymorph = true,
		IgnoreSprintPhasingStasisStun = true,
		DefaultAIData = {
			FireDuration = 4.35,
		},
		OnDamagedFireProjectiles = {
			{
				ProjectileName = "SpawnSplitterFragmentSuperElite",
				Requirements = { MaxUnitsByType = { HeavyRangedSplitterFragmentSuperElite = 12 } },
			},
		},
		OnDamagedFireProjectilesCooldown = 0.2,
		OnDamagedWeapons = mod.NilValue,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 320,
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	HeavyRangedSplitterFragment = {
		MaxHealth = 40,
		HealthBuffer = 50,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
		StunAnimations = { Default = "HeavyRangedSplitterFragment", },
		UseActivatePresentation = false,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		RunHistoryKilledByName = "HeavyRangedSplitterMiniboss",
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
	},
	HeavyRangedSplitterFragmentSuperElite = {
		HealthBuffer = 70,
		StunAnimations = { Default = "HeavyRangedSplitterFragment", },
		UseActivatePresentation = false,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		RunHistoryKilledByName = "HeavyRangedSplitterMinibossSuperElite",
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	WretchAssassin = {
		MaxHealth = 400,
		HealthBuffer = 950,
		StunAnimations = { Default = "EnemyWretchAssassinOnHit" },
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
		SpellSummonDataOverrides = {
			DeepInheritance = true,
			-- So it doesn't start invisibly walking when no target exists
			NoTargetWanderDistance = 0,
		},
		DefaultAIData = {
			PreAttackEndFunctionName = _PLUGIN.guid .. "." .. "EnemyHandleInvisibleAttack",
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 145,
		DreamBiomeData = tartarusEnemyDreamBiomeData,
	},
	WretchAssassinMiniboss = {
		GenusName = "WretchAssassinMiniboss",
	},
	WretchAssassinMinibossSuperElite = {
		GenusName = "WretchAssassinMiniboss",
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	-- #endregion
	-- #region TARTARUS - Bosses
	HarpySupportUnit = {
		AIOptions = { _PLUGIN.guid .. "." .. "HarpySupportAI" },
		-- Otherwise, doesn't get cleaned up after boss kill as of the Unseen Update
		RequiredKill = true,
		DreamBiomeData = {
			[1] = { AddOutgoingDamageModifier = { PlayerMultiplier = 1.5 } },
			[2] = { AddOutgoingDamageModifier = { PlayerMultiplier = 2.3 } },
			[3] = { AddOutgoingDamageModifier = { PlayerMultiplier = 3.5 } },
			[4] = { AddOutgoingDamageModifier = { PlayerMultiplier = 4.7 } },
		},
	},
	Harpy = {
		-- Base Health: 4400
		-- EM Health: 4800
		-- Hecate Health: 6050
		-- Hecate EM Health: 7250
		-- Polyphemus Health: 8400
		-- Polyphemus EM Health: 10200
		-- Note that this is NOT multiplied by the ModdedUnitMaxHealthMultiplierBonus
		MaxHealth = 11000,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 8000,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Harpy" } },
			[2] = { Source = { LineHistoryName = "Harpy" } },
			[3] = { Source = { LineHistoryName = "Harpy" } },
			[4] = { Source = { LineHistoryName = "Harpy" } },
			[5] = { Source = { LineHistoryName = "Harpy" } },
		},
		ShrineDataOverwrites = {
			MaxHealth = 12000,
			ModsNikkelMHadesBiomesGoddessModeMaxHealth = 8500,
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_Harpy_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		AltDeathMessageTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_DreamBossesDefeatedMessage",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
					NamedRequirements = { "BossDifficultyActive" },
				},
			},
			{
				TextId = "DreamBossDefeatedMessage",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
					NamedRequirementsFalse = { "BossDifficultyActive" },
				},
			},
		},
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.95 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.5 } },
			[2] = { DataOverrides = { HealthMultiplier = 1.63 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.3 } },
			[3] = { DataOverrides = { HealthMultiplier = 3.36, SpeedMultiplier = 1.1 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.5 } },
			[4] = { DataOverrides = { HealthMultiplier = 5.8, SpeedMultiplier = 1.25 }, AddOutgoingDamageModifier = { PlayerMultiplier = 4.7 } },
		},
		SubtitleColor = game.Color.MegVoice,
		RunHistoryKilledByName = "NPC_FurySister_01",
		ImmuneToPolymorph = true,
		AdditionalEnemySetupFunctionName = _PLUGIN.guid .. "." .. "SelectHarpySupportAIs",
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "HarpyKillPresentation",
		OnDeathFunctionArgs = {
			IsBiomeBoss = true,
		},
		KillEnemyEvents = {
			{
				FunctionName = "RecordBossKillerName",
			},
		},
		BossPresentationUltraSuperPriorityIntroTextLineSets = {
			-- Moved from BossPresentationIntroTextLineSets
			FuryFirstAppearance = {
				PlayOnce = true,
				RequiredFalseTextLines = { "FuryFirstAppearanceFirstRun" },
				{
					Cue = "/VO/MegaeraField_0002",
					Speaker = "NPC_FurySister_01",
					Text = "Halt, Zagreus. Not one step further."
				},
				{
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					Cue = "/VO/ZagreusField_0461",
					PreLineAnim = "ZagreusTalkEmpathyStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkEmpathy_Return",
					PostLineAnimTarget = "Hero",
					Text =
					"Come on, Meg. Haven't we had more than enough of each other by now? Besides, don't you have someplace else to be?"
				},
				{
					Cue = "/VO/MegaeraField_0004",
					Speaker = "NPC_FurySister_01",
					Text =
					"Your father sent me. All in all, I'd rather be on your bad side than his. Now you can turn back like a good little man, or I can send you home the painful way. What'll it be?"
				},
				{
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					Cue = "/VO/ZagreusField_0137",
					PreLineWait = 0.35,
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text = "...I'll have to go with the painful way."
				},
				{
					Cue = "/VO/MegaeraField_0005",
					Speaker = "NPC_FurySister_01",
					PreLineAnim = "FuryTaunt",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text = "A man after my own heart."
				},
			},
		},
		BossPresentationIntroTextLineSets = {
			FuryFirstAppearance = mod.NilValue,
			FuryDarknessReaction01 = {
				RequiredActiveMetaPointsMin = 30,
			},
		},
		BossPresentationTextLineSets = {
			FuryWinStreak02 = {
				RequiredActiveMetaPointsMin = 18,
			},
		},
	},
	Harpy2 = {
		-- Base Health: 4600
		-- EM Health: 4900
		MaxHealth = 11200,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 8200,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Harpy2" } },
			[2] = { Source = { LineHistoryName = "Harpy2" } },
			[3] = { Source = { LineHistoryName = "Harpy2" } },
			[4] = { Source = { LineHistoryName = "Harpy2" } },
		},
		ShrineDataOverwrites = {
			MaxHealth = 12200,
			ModsNikkelMHadesBiomesGoddessModeMaxHealth = 8700,
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_Harpy2_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.95 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.5 } },
			[2] = { DataOverrides = { HealthMultiplier = 1.63 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.3 } },
			[3] = { DataOverrides = { HealthMultiplier = 3.36, SpeedMultiplier = 1.1 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.5 } },
			[4] = { DataOverrides = { HealthMultiplier = 5.8, SpeedMultiplier = 1.25 }, AddOutgoingDamageModifier = { PlayerMultiplier = 4.7 } },
		},
		SubtitleColor = game.Color.AlectoVoice,
		-- Gets overwritten by the Harpy value if not set
		RunHistoryKilledByName = "Harpy2",
		AdditionalEnemySetupFunctionName = _PLUGIN.guid .. "." .. "SelectHarpySupportAIs",
		EnragedPresentation = _PLUGIN.guid .. "." .. "HarpyEnragedPresentation",
		AIStages = {
			[1] = { ThreadedFunctions = { _PLUGIN.guid .. "." .. "HandleHarpyRage", }, },
			[4] = { ThreadedFunctions = { _PLUGIN.guid .. "." .. "EnrageHarpyPermanent", }, },
		},
		-- Using OnKillVoiceLines from Harpy
		OnKillGlobalVoiceLines = mod.NilValue,
		BossPresentationHighPriorityIntroTextLineSets = {
			-- Moved from BossPresentationIntroTextLineSets to ensure it plays before EM dialogues
			Fury2FirstAppearance = {
				PlayOnce = true,
				PreEventWait = 0.4,
				PreLineFunctionName = "EmoteShockPresentation",
				PreLineThreadedFunctionArgs = { WaitTime = 0.1 },
				{
					Cue = "/VO/Alecto_0002",
					Speaker = "NPC_FurySister_Unnamed_02",
					SpeakerLabelOffsetY = 18,
					Emote = "PortraitEmoteCheerful",
					Text =
					"{#DialogueItalicFormat}Ah, hah hah, hohohohohhh. {#PreviousFormat}Finally. I've been waiting for this! Really."
				},
				{
					Cue = "/VO/ZagreusField_1408",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkEmpathyStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkEmpathy_Return",
					PostLineAnimTarget = "Hero",
					Text =
					"You must be one of Megaera's lovely sisters, I don't believe we've had the pleasure. Waiting for what, exactly?"
				},
				{
					Cue = "/VO/Alecto_0003",
					PreLineWait = 0.35,
					Text = "...So sick of, you know, doing my regular job, uninterrupted. Not having to clean up Meg's messes!"
				},
				{
					Cue = "/VO/ZagreusField_1409",
					Portrait = "Portrait_Zag_Defiant_01",
					Speaker = "CharProtag",
					Text = "I get the feeling we're starting off on the wrong foot."
				},
				{
					Cue = "/VO/Alecto_0004",
					PreLineAnim = "AlectoTaunt",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text = "Anyway. I always wanted to kill a god. You'll have to do."
				},
			},
		},
		BossPresentationIntroTextLineSets = {
			Fury2FirstAppearance = mod.NilValue,
		},
	},
	Harpy3 = {
		MapTransitionReactionVoiceLines = {
			-- Removing the Zagreus voicelines that are still in the VO file
			[2] = mod.NilValue,
		},
		-- Base Health: 5200
		-- EM Health: 5600
		MaxHealth = 11400,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 9000,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Harpy3" } },
		},
		ShrineDataOverwrites = {
			MaxHealth = 12400,
			ModsNikkelMHadesBiomesGoddessModeMaxHealth = 9800,
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_Harpy3_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.95 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.5 } },
			[2] = { DataOverrides = { HealthMultiplier = 1.63 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.3 } },
			[3] = { DataOverrides = { HealthMultiplier = 3.36, SpeedMultiplier = 1.1 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.5 } },
			[4] = { DataOverrides = { HealthMultiplier = 5.8, SpeedMultiplier = 1.2 }, AddOutgoingDamageModifier = { PlayerMultiplier = 4.7 } },
		},
		SubtitleColor = game.Color.TisiphoneVoice,
		RunHistoryKilledByName = "Harpy3",
		AdditionalEnemySetupFunctionName = _PLUGIN.guid .. "." .. "SelectHarpySupportAIs",
		BossPresentationTextLineSets = {
			Fury3Encounter10 = {
				EndVoiceLines = {
					[1] = {
						[1] = { Cue = "/VO/Modsnikkelmhadesbiomesmegaerahome_0289" }
					},
				},
			},
		},
		AIStages = {
			[2] = { ThreadedFunctions = { _PLUGIN.guid .. "." .. "Harpy3MapTransition", }, },
			[3] = {
				ThreadedFunctions = { _PLUGIN.guid .. "." .. "Harpy3MapTransition", },
				UnequipWeapons = { "HarpyLightningLine", },
			},
		},
		-- Using OnKillVoiceLines from Harpy
		OnKillGlobalVoiceLines = mod.NilValue,
		BossPresentationHighPriorityIntroTextLineSets = {
			-- Moved from BossPresentationIntroTextLineSets
			Fury3FirstAppearance = {
				PlayOnce = true,
				PreEventWait = 0.4,
				{
					Cue = "/VO/Tisiphone_0002",
					Speaker = "NPC_FurySister_Unnamed_03",
					SpeakerLabelOffsetY = 18,
					Text = "{#DialogueItalicFormat}Mmmm... mmmurderer..."
				},
				{
					Cue = "/VO/ZagreusField_1424",
					PreLineWait = 0.3,
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text =
					"Hey, you must be one of Meg's sisters! Nice to finally meet you. My name's Zagreus. Not {#DialogueItalicFormat}Murderer{#PreviousFormat}. Definitely not."
				},
				{
					Cue = "/VO/Tisiphone_0003",
					Text = "Murderer... {#DialogueItalicFormat}mmmmurderrrerrrrrrrr...!"
				},
				{
					Cue = "/VO/ZagreusField_1425",
					PreLineWait = 0.3,
					Portrait = "Portrait_Zag_Defiant_01",
					Speaker = "CharProtag",
					Text =
					"{#DialogueItalicFormat}Erm{#PreviousFormat}... look, I've done some things that maybe aren't great, but I am very, very sure I haven't murdered anyone."
				},
				{
					Cue = "/VO/Tisiphone_0004",
					Emote = "PortraitEmoteAnger",
					PreLineAnim = "TisiphoneTaunt_2",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text = "{#DialogueItalicFormat}Mmmmmurderrrerrrrrrrr{#PreviousFormat}...!"
				},
			},
		},
		BossPresentationIntroTextLineSets = {
			Fury3FirstAppearance = mod.NilValue,
		},
	},
	-- #endregion
	-- #endregion

	-- #region ASPHODEL
	-- #region ASPHODEL - Regular
	LightSpawnerElite = {
		StunAnimations = { Default = "SpawnerAttackAnim", },
		WeaponOptions = { "HadesLightSpawnerEliteSpawnerWeapon", },
		DefaultAIData = { DeepInheritance = true, },
		OnDamagedFunctionName = "AggroSpawns",
		-- Same as ZombieSpawner_Elite
		EliteAttributeOptions = { "Fog", "HeavyArmor", "Orbit", "Radial", },
		DreamBiomeData = asphodelEnemyDreamBiomeData,
	},
	-- Need to manually modify these fields, as the enemies are DeepCopyTable'd from Hades II above
	HadesBloodlessNaked = {
		-- Flag that indicates the enemy is originally from Hades II, and we are just overwriting some properties
		-- Used e.g. for the Zeus Blitz effect location
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 5,
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRuneMedium",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessNakedElite" },
		},
	},
	HadesBloodlessNakedElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockNextBiomeEnemyShrineUpgrade = true,
		LargeUnitCap = 5,
		GenusName = "BloodlessNaked_Elite",
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRuneMedium",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessNaked" },
		},
		BlockAttributes = { "Blink", "Fog", },
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Rifts", }),
	},
	BloodlessNakedSuperElite = {
		GenusName = "BloodlessNaked_Elite",
		RunHistoryKilledByName = "BloodlessNaked",
		BlockAttributes = { "Blink", "Fog", },
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Rifts", }),
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	BloodlessNakedBerserker = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 5,
		GenusName = "BloodlessBerserker",
		LoadPackages = { "BiomeB", },
		RequiredIntroEncounter = "BerserkerIntro",
		ActivateFx = "EnemySummonRuneMedium",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "BloodlessNakedBerserkerElite" },
		},
	},
	BloodlessNakedBerserkerElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockNextBiomeEnemyShrineUpgrade = true,
		LargeUnitCap = 5,
		GenusName = "BloodlessBerserker_Elite",
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRuneMedium",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "BloodlessNakedBerserker" },
		},
		BlockAttributes = { "Blink", "Fog", },
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Metallic", }),
	},
	HadesBloodlessWaveFist = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 5,
		LoadPackages = { "BiomeB", },
		RequiredIntroEncounter = "WaveFistIntro",
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessWaveFistElite" },
		},
	},
	HadesBloodlessWaveFistElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockNextBiomeEnemyShrineUpgrade = true,
		LargeUnitCap = 5,
		GenusName = "BloodlessWaveFist_Elite",
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessWaveFist" },
		},
		BlockAttributes = { "Blink", "Fog", },
	},
	HadesBloodlessGrenadier = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 5,
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessGrenadierElite" },
		},
	},
	HadesBloodlessGrenadierElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockNextBiomeEnemyShrineUpgrade = true,
		LargeUnitCap = 5,
		GenusName = "BloodlessGrenadier_Elite",
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessGrenadier" },
		},
		BlockAttributes = { "Blink", "Fog", },
	},
	HadesBloodlessSelfDestruct = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 5,
		LoadPackages = { "BiomeB", },
		RequiredIntroEncounter = "SelfDestructIntro",
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessSelfDestructElite" },
		},
	},
	HadesBloodlessSelfDestructElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockNextBiomeEnemyShrineUpgrade = true,
		LargeUnitCap = 5,
		GenusName = "BloodlessSelfDestruct_Elite",
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessSelfDestruct" },
		},
		BlockAttributes = { "Blink", "Fog", },
	},
	HadesBloodlessPitcher = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 5,
		LoadPackages = { "BiomeB", },
		RequiredIntroEncounter = "PitcherIntro",
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessPitcherElite" },
		},
	},
	HadesBloodlessPitcherElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockNextBiomeEnemyShrineUpgrade = true,
		LargeUnitCap = 5,
		GenusName = "BloodlessPitcher_Elite",
		LoadPackages = { "BiomeB", },
		ActivateFx = "EnemySummonRune",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			BlockEnemyTypes = { "HadesBloodlessPitcher" },
		},
		BlockAttributes = { "Blink", "Fog", },
		EliteAttributeOptions = game.CombineTables(
			game.CombineTables(
				game.EnemySets.GenericEliteAttributes,
				game.EnemySets.RangedOnlyEliteAttributes
			),
			{ "Hex", "Metallic", }
		),
	},
	BloodlessPitcherSuperElite = {
		GenusName = "BloodlessPitcher_Elite",
		RunHistoryKilledByName = "BloodlessPitcher",
		BlockAttributes = { "Blink", "Fog", },
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Hex", "Metallic", }),
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	HadesSpreadShotUnit = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSurroundAI",
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 6,
		LoadPackages = { "BiomeB", },
		WeaponOptions = { "HadesSpreadShotBolt" },
		ActivateFx = "EnemySummonRuneMedium",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			DifficultyRating = 25,
			BlockEnemyTypes = { "HadesSpreadShotUnitElite" },
		},
	},
	HadesSpreadShotUnitElite = {
		ModsNikkelMHadesBiomesOriginalHadesTwoEnemy = true,
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSurroundAI",
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		LargeUnitCap = 6,
		GenusName = "SpreadShotUnit_Elite",
		LoadPackages = { "BiomeB", },
		WeaponOptions = { "HadesSpreadShotBoltElite" },
		ActivateFx = "EnemySummonRuneMedium",
		ActivateFx2 = "nil",
		ActivateFxPreSpawn = "nil",
		GeneratorData = {
			DifficultyRating = 38,
			BlockEnemyTypes = { "HadesSpreadShotUnit" },
		},
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.RangedOnlyEliteAttributes
		),
	},
	-- Normal/new Hades enemies for Asphodel
	FreezeShotUnit = {
		StunAnimations = { Default = "EnemyMedusaOnHit" },
		BlockNextBiomeEnemyShrineUpgrade = true,
		ManualDeathAnimation = false,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		DestroyDelay = 3.0,
		PolymorphScaleOverride = 2.0,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 90,
	},
	FreezeShotUnitElite = {
		BlockAttributes = { "Massive" },
		EliteAttributeOptions = game.CombineTables(
			game.CombineTables(
				game.EnemySets.GenericEliteAttributes,
				game.EnemySets.RangedOnlyEliteAttributes
			),
			{ "Hex", }
		),
	},
	DusaSummon = {
		HideHealthBar = true,
		ManualDeathAnimation = false,
		DestroyDelay = 3.0,
		ActivateFx = "EnemySummonRuneMedium",
		DefaultAIData = {
			DeepInheritance = true,
			TargetRequiredKillEnemy = true,
			TargetClosest = true,
			IgnoreInvulnerable = true,
		},
	},
	RangedBurrower = {
		StunAnimations = { Default = "EnemyBoneDraconOnHit" },
		UseActivatePresentation = false,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
	},
	RangedBurrowerElite = {
		BlockNextBiomeEnemyShrineUpgrade = true,
		BlockAttributes = { "Blink", "Orbit", "Beams", "Frenzy" },
		EliteAttributeOptions = game.CombineTables(
			game.CombineTables(
				game.EnemySets.GenericEliteAttributes,
				game.EnemySets.RangedOnlyEliteAttributes
			),
			{ "Hex", }
		),
	},
	RangedBurrowerSuperElite = {
		RunHistoryKilledByName = "RangedBurrower",
		-- Give it the elite weapon instead of the normal one
		WeaponOptions = { "RangedBurrowerBurrow", "RangedBurrowerWeaponElite" },
		BlockAttributes = { "Blink", "Orbit", },
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	CrusherUnit = {
		StunAnimations = { Default = "CrusherUnitOnHit" },
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		-- Don't create a new blank obstacle for this enemy, as the flipping logic would be hard to get right
		ManualDeathAnimation = false,
		DestroyDelay = 1.2,
		BlockRaiseDead = true,
		BlockCharm = true,
		IgnoreSpeedShrine = true,
		ImmuneToPolymorph = true,
		IgnoreSprintPhasingStasisStun = true,
		FreezeBreakDuration = mod.NilValue,
		FreezeTimeReductionPerInput = mod.NilValue,
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "CrusherUnitTouchdown",
			PostTouchdownMakeVulnerable = true,
		},
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSkyAttackerAI",
		DefaultAIData = {
			AIMoveWithinRangeTimeoutMin = 2,
			AIMoveWithinRangeTimeoutMax = 3,
			PostTouchdownMinDuration = 1.5,
		},
	},
	CrusherUnitSuperElite = {
		MaxHealth = 1100,
		HealthBuffer = 2800,
		StunAnimations = { Default = "CrusherUnitOnHit" },
		-- Don't create a new blank obstacle for this enemy, as the flipping logic would be hard to get right
		ManualDeathAnimation = false,
		DestroyDelay = 1.2,
		-- Don't allow Night Bloom, the SkyAttackerAI doesn't work with it
		BlockRaiseDead = true,
		BlockCharm = true,
		IgnoreSpeedShrine = true,
		ImmuneToPolymorph = true,
		IgnoreSprintPhasingStasisStun = true,
		FreezeBreakDuration = mod.NilValue,
		FreezeTimeReductionPerInput = mod.NilValue,
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "CrusherUnitTouchdown",
			PostTouchdownMakeVulnerable = true,
		},
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSkyAttackerAI",
		DefaultAIData = {
			AIMoveWithinRangeTimeoutMin = 2,
			AIMoveWithinRangeTimeoutMax = 3,
			PostTouchdownMinDuration = 1.5,
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ShieldRanged = {
		MaxHealth = 480,
		StunAnimations = { Default = "HealRangedCrystal4" },
		ActivatePresentationFunctionName = _PLUGIN.guid .. "." .. "HeavyRangedActivatePresentation",
		ModsNikkelMHadesBiomesActivationFadeAnimation = "HealRangedCrystal4",
		ModsNikkelMHadesBiomesActivationShineAnimation = "HealRangedCrystal4",
		ActivateDuration = 1.9,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockRaiseDead = true,
		BlockCharm = true,
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		Tethers = {
			[1] = { ParentDeathAnimation = "HealRangedCrystal1Shatter" },
			[2] = { ParentDeathAnimation = "HealRangedCrystal2Shatter" },
			[3] = { ParentDeathAnimation = "HealRangedCrystal3Shatter" },
		},
		OnDeathTetherUpwardForce = 2200,
		OnDeathTetherRandomForceMin = 800,
		OnDeathTetherRandomForceMax = 1000,
	},
	ShieldRangedSuperElite = {
		HealthBuffer = 900,
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		Tethers = {
			[1] = { ParentDeathAnimation = "HealRangedCrystal1Shatter" },
			[2] = { ParentDeathAnimation = "HealRangedCrystal2Shatter" },
			[3] = { ParentDeathAnimation = "HealRangedCrystal3Shatter" },
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	-- #endregion
	-- #region ASPHODEL - Minibosses
	ShieldRangedMiniBoss = {
		MaxHealth = 1900,
		HealthBuffer = 4000,
		StunAnimations = { Default = "HealRangedCrystal4" },
		ModsNikkelMHadesBiomesActivationFadeOffsetZ = 75,
		ModsNikkelMHadesBiomesActivationFadeScale = 1.4,
		DeathAnimation = "HealRangedDeathMiniBoss",
		DeathFx = "null",
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		BlockRaiseDead = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		Tethers = {
			[1] = { ParentDeathAnimation = "HealRangedCrystal1Shatter" },
			[2] = { ParentDeathAnimation = "HealRangedCrystal2Shatter" },
			[3] = { ParentDeathAnimation = "HealRangedCrystal3Shatter" },
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 145,
	},
	SpreadShotUnitMiniboss = {
		-- In Hades II, projectiles can't be destroyed by attacks by default
		-- So we change the difficulty introduced by the shrine to have all four enemies attack at once, as the invulnerable projectiles are actually easier to dodge than the normal attacks
		-- We also remove the ShrineWeaponOptionsOverwrite, so we don't use the invulnerable projectiles at all
		-- As the default difficulty increases, the cooldowns for the attacks are increased slightly in the WeaponData
		DefaultAIData = {
			AttackDistance = 1200,
		},
		-- The typo is intentional
		ShrineDefualtAIDataOverwrites = {
			MaxAttackers = 4,
		},
		ShrineWeaponOptionsOverwrite = mod.NilValue,
		BlockRaiseDead = true,
	},
	HitAndRunUnit = {
		StunAnimations = { Default = "EnemyMedusaOnHit" },
		MaxHealth = 1650,
		ManualDeathAnimation = false,
		DestroyDelay = 3.0,
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		BlockRaiseDead = true,
		BlockCharm = true,
		BlockRespawnShrineUpgrade = true,
		IgnoreSprintPhasingStasisStun = true,
	},
	HitAndRunUnitSuperElite = {
		RunHistoryKilledByName = "HitAndRunUnit",
		BlockRaiseDead = false,
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	CrusherUnitElite = {
		MaxHealth = 800,
		HealthBuffer = 1550,
		BlockAttributes = { "Blink", "Orbit", "Fog", "Frenzy", "ManaDrain", "Molten", "Unflinching", "Vacuuming", "Beams", "Smoked" },
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		ImmuneToPolymorph = true,
		IgnoreSpeedShrine = true,
		IgnoreSprintPhasingStasisStun = true,
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "CrusherUnitTouchdown",
			PostTouchdownMakeVulnerable = true,
			-- Also fire this projectile if the Vow of Shadows is active
			ShrineProjectileName = "CrusherUnitSlamUpgraded",
			ShrineMetaUpgradeName = "MinibossCountShrineUpgrade",
			ShrineMetaUpgradeRequiredLevel = 1,
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 140,
	},
	-- #endregion
	-- #region ASPHODEL - Bosses
	HydraHeadImmortal = {
		-- Base Health: 6000
		-- Eris Health: 16000
		-- Note that this is NOT multiplied by the ModdedUnitMaxHealthMultiplierBonus
		MaxHealth = 18000,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 12000,
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.37 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.1 } },
			[2] = { DataOverrides = { HealthMultiplier = 0.68 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.5 } },
			[3] = { DataOverrides = { HealthMultiplier = 1.44, SpeedMultiplier = 1.15 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.4 } },
			[4] = { DataOverrides = { HealthMultiplier = 2.7, SpeedMultiplier = 1.25 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.5 } },
		},
		AltHealthBarTextIds = {
			-- Lernie rename (non-Dream Run only)
			{
				Requirements = mod.NilValue,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_ChangeHydraNameToLernieIncantation", },
					},
					{
						PathFalse = { "CurrentRun", "IsDreamRun" },
					},
				},
			},
			-- Dream Run: Visage of Lernie (if incantation performed)
			{
				TextId = "ModsNikkelMHadesBiomes_HydraHeadImmortal_DreamRun02",
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_ChangeHydraNameToLernieIncantation", },
					},
					{
						PathTrue = { "CurrentRun", "IsDreamRun" },
					},
				},
			},
			-- Dream Run: Visage of the Bone Hydra (if incantation not performed)
			{
				TextId = "ModsNikkelMHadesBiomes_HydraHeadImmortal_DreamRun01",
				GameStateRequirements = {
					{
						PathFalse = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_ChangeHydraNameToLernieIncantation", },
					},
					{
						PathTrue = { "CurrentRun", "IsDreamRun" },
					},
				},
			},
		},
		AltDeathMessageTextIds = {
			{
				TextId = "DreamBossDefeatedMessage",
				GameStateRequirements = {
					{ PathTrue = { "CurrentRun", "IsDreamRun" } },
				},
			},
		},
		BossDifficultyShrineRequiredCount = 2,
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "HydraTouchdown",
			-- Lining up with when the head actually touches the ground
			Delay = 0.16,
		},
		ImmuneToPolymorph = true,
		DefaultAIData = {
			MoveWithinRange = true,
			MoveWithinRangeTimeout = 2.0,
		},
		SpawnEvents = { { FunctionName = _PLUGIN.guid .. "." .. "CreateTethers", Threaded = true, }, },
		Tethers = {
			[1] = { Distance = 83, FirstDrawBehind = true, ParentDeathAnimation = "HydraNeckDeath" },
			[2] = { ParentDeathAnimation = "HydraBaseDeath" },
		},
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "HydraKillPresentation",
		OnDeathFunctionArgs = {
			IsBiomeBoss = true,
		},
		KillEnemyEvents = {
			{
				FunctionName = "RecordBossKillerName",
			},
		},
		PactDataStage2 = {
			[2] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[3] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[4] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 240,
	},
	HydraHeadImmortalLavamaker = {
		PactDataStage2 = {
			[2] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[3] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[4] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
		},
	},
	HydraHeadImmortalSummoner = {
		PactDataStage2 = {
			[2] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[3] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[4] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
		},
	},
	HydraHeadImmortalSlammer = {
		PactDataStage2 = {
			[2] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[3] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[4] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
		},
	},
	HydraHeadImmortalWavemaker = {
		PactDataStage2 = {
			[2] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[3] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
			[4] = { TransitionFunction = _PLUGIN.guid .. "." .. "HydraFinalStageTransition", },
		},
	},
	-- Spawned heads
	BaseHydraHead = {
		-- Note that this is NOT multiplied by the ModdedUnitMaxHealthMultiplierBonus
		MaxHealth = 1000,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 700,
		HealthBuffer = 1000,
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.6 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.1 } },
			[2] = { DataOverrides = { HealthMultiplier = 1.0 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.5 } },
			[3] = { DataOverrides = { HealthMultiplier = 1.8, SpeedMultiplier = 1.15 }, AddOutgoingDamageModifier = { PlayerMultiplier = 2.4 } },
			[4] = { DataOverrides = { HealthMultiplier = 2.7, SpeedMultiplier = 1.25 }, AddOutgoingDamageModifier = { PlayerMultiplier = 3.5 } },
		},
		-- To unify all Hydra heads under the same "Damage Taken" entry
		GenusName = "HydraHeadImmortal",
		RunHistoryKilledByName = "HydraHeadImmortal",
		StunAnimations = { Default = "EnemyHydraOnHit" },
		ManualDeathAnimation = false,
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "HydraTouchdown",
			-- Lining up with when the head actually touches the ground
			Delay = 0.23,
		},
		DefaultAIData = {
			MoveWithinRange = true,
			MoveWithinRangeTimeout = 1.5,
		},
		SpawnEvents = {
			{ FunctionName = _PLUGIN.guid .. "." .. "CreateTethers",       Threaded = true, },
			{ FunctionName = _PLUGIN.guid .. "." .. "MarkSpawnKillRecord", },
			{ FunctionName = _PLUGIN.guid .. "." .. "HydraHeadSpawn", },
		},
		-- Remembers the spawn point, so we can respawn it there when resurrected by e.g. Night Bloom
		KillEnemyEvents = {
			{ FunctionName = _PLUGIN.guid .. "." .. "HydraHeadDeath" },
		},
		Tethers = {
			[1] = { Distance = 83, FirstDrawBehind = true, ParentDeathAnimation = "HydraNeckDeath" },
			[2] = { ParentDeathAnimation = "HydraBaseDeath" },
		},
		-- Stops the armour outline from being added, which doesn't look correctly (whole enemy is coloured instead of just the outline)
		HasOutline = true,
		BlockCharm = true,
		BlockRaiseDead = false,
		ImmobileRaise = true,
		-- The tethers aren't scaled along with the head, so keep the raised head at its original size
		AlliedScaleMultiplier = 1.0,
		BlockRespawnShrineUpgrade = true,
		IgnoreSprintPhasingStasisStun = true,
		-- Neck tethers would not be removed
		ImmuneToPolymorph = true,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 170,
	},
	HydraHeadSummoner = {
		SpellSummonDataOverrides = {
			WeaponOptions = { "HydraBite", "HydraSlam" },
		},
	},
	HydraTooth = {
		StunAnimations = { Default = "HydraToothLanded" },
		DreamBiomeData = asphodelEnemyDreamBiomeData,
		ActivateFx = "nil",
		ActivateAnimation = "nil",
		WeaponOptions = mod.NilValue,
		-- Adapted from TyphonHeadEgg
		Groups = { "EnemyTeam", "GroundEnemies" },
		UseActivatePresentation = false,
		HealthBarType = "Small",
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		ImmuneToPolymorph = true,
		OnHitShake = { Distance = 3, Speed = 300, Duration = 0.15 },
		DefaultAIData = {
			DeepInheritance = true,
			SpawnOptions = { "HadesBloodlessNaked" },
			HatchDuration = 5,
		},
		TriggerGroups = { "HeroTeam" },
		StartCharmedDataOverrides = { TriggerGroups = { "EnemyTeam" }, },
		IncomingDamageModifiers = { { NonPlayerMultiplier = 0.0, }, },
		AIOptions = { _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesHydraToothAI", },
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 50,
	},
	HydraTooth2 = {
		MaxHealth = 150,
		WeaponOptions = mod.NilValue,
		DefaultAIData = {
			DeepInheritance = true,
			SpawnOptions = { "BloodlessNakedBerserkerElite" },
			HatchDuration = 5,
		},
	},
	-- #endregion
	-- #endregion

	-- #region ELYSIUM
	-- #region ELYSIUM - Regular
	BaseShade = {
		ModsNikkelMHadesBiomesBlockOnDeathWeaponIfThanatosCursed = true,
		DreamBiomeData = elysiumEnemyDreamBiomeData,
	},
	ShadeNaked = {
		StunAnimations = { Default = "ShadeNaked_Idle" },
		SkipActiveCount = true,
		ActiveCapWeight = 0,
		PostActivateEvents = {
			{
				FunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesShadeNakedPostActivate",
			},
		},
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DeathAnimation = "ShadeNakedDeathVFX",
		DeathFx = "null",
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesShadeNakedDeath",
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		NeverLeavesShadeMerc = true,
		AIOptions = { _PLUGIN.guid .. "." .. "PickupAI", },
		AIPickupRange = 45,
		RespawningVoiceLines = mod.NilValue,
		RespawnedVoiceLines = mod.NilValue,
	},
	ShadeNakedElite = {
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DeathAnimation = "ShadeNakedDeathVFX",
		DeathFx = "null",
		EliteAttributeOptions = {},
	},
	ShadeNakedSuperElite = {
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DeathAnimation = "ShadeNakedDeathVFX",
		DeathFx = "null",
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ShadeNakedEliteTrap = {
		UseActivatePresentation = false,
		SkipActiveCount = true,
		ActiveCapWeight = 0,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DeathAnimation = "ShadeNakedDeathVFX",
		DeathFx = "null",
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		AIOptions = { _PLUGIN.guid .. "." .. "RetreatThenDieAI", },
		OnDeathFireWeapons = { "ShadeNakedEliteTrapDeath" },
	},
	ShadeSpearUnit = {
		StunAnimations = { Default = "ShadeSpear_OnHit" },
		BlockNextBiomeEnemyShrineUpgrade = true,
		OnDeathFireWeapons = { "ShadeDeathSpawn" },
		DefaultAIData = {
			LeapSpeed = 1800,
			LeapPrepareTime = 0.5,
			LeapRecoveryTime = 0.75,
			LeapOffsetRange = 450,
		},
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "ShadeSpearTouchdown",
		},
		SpellSummonDataOverrides = {
			-- If charmed/resurrected on the player's team, don't spawn a ShadeNaked on death
			OnDeathFireWeapons = {},
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 85,
	},
	ShadeSpearUnitElite = {
		OnDeathFireWeapons = { "ShadeDeathSpawnElite" },
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.ShadeOnlyEliteAttributes
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		BlockAttributes = { "Fog", "Blink" },
	},
	ShadeSpearUnitSuperElite = {
		RunHistoryKilledByName = "ShadeSpearUnit",
		OnDeathFireWeapons = { "ShadeDeathSpawnSuperElite" },
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.ShadeOnlyEliteAttributes
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		BlockAttributes = { "Fog", },
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ShadeBowUnit = {
		StunAnimations = { Default = "ShadeBow_OnHit" },
		OnDeathFireWeapons = { "ShadeDeathSpawn" },
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 85,
	},
	ShadeBowUnitElite = {
		OnDeathFireWeapons = { "ShadeDeathSpawnElite" },
		EliteAttributeOptions = game.CombineTables(
			game.CombineTables(
				game.CombineTables(
					game.EnemySets.GenericEliteAttributes,
					game.EnemySets.RangedOnlyEliteAttributes
				),
				game.EnemySets.ShadeOnlyEliteAttributes),
			{ "Hex" }
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
	},
	ShadeBowUnitSuperElite = {
		RunHistoryKilledByName = "ShadeBowUnit",
		OnDeathFireWeapons = { "ShadeDeathSpawnSuperElite" },
		EliteAttributeOptions = game.CombineTables(
			game.CombineTables(
				game.CombineTables(
					game.EnemySets.GenericEliteAttributes,
					game.EnemySets.RangedOnlyEliteAttributes
				),
				game.EnemySets.ShadeOnlyEliteAttributes),
			{ "Hex" }
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ShadeShieldUnit = {
		StunAnimations = { Default = "ShadeShield_OnHit" },
		BlockNextBiomeEnemyShrineUpgrade = true,
		OnDeathFireWeapons = { "ShadeDeathSpawn" },
		ProjectileBlockPresentationFunctionName = "UnitInvulnerableHitPresentation",
		InvulnerableHitFx = "ShadeShieldBlock",
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 100,
	},
	ShadeShieldUnitElite = {
		OnDeathFireWeapons = { "ShadeDeathSpawnElite" },
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.ShadeOnlyEliteAttributes
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
	},
	ShadeShieldUnitSuperElite = {
		RunHistoryKilledByName = "ShadeShieldUnit",
		OnDeathFireWeapons = { "ShadeDeathSpawnSuperElite" },
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.ShadeOnlyEliteAttributes
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ShadeSwordUnit = {
		StunAnimations = { Default = "ShadeSword_OnHit" },
		OnDeathFireWeapons = { "ShadeDeathSpawn" },
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 85,
	},
	ShadeSwordUnitElite = {
		OnDeathFireWeapons = { "ShadeDeathSpawnElite" },
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.ShadeOnlyEliteAttributes
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
	},
	ShadeSwordUnitSuperElite = {
		RunHistoryKilledByName = "ShadeSwordUnit",
		OnDeathFireWeapons = { "ShadeDeathSpawnSuperElite" },
		EliteAttributeOptions = game.CombineTables(
			game.EnemySets.GenericEliteAttributes,
			game.EnemySets.ShadeOnlyEliteAttributes
		),
		SpellSummonDataOverrides = {
			OnDeathFireWeapons = {},
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ShieldRangedElite = {
		BlockAttributes = { "ExtraDamage", "Vacuuming", "Unflinching", "Blink" },
		DreamBiomeData = elysiumEnemyDreamBiomeData,
	},
	SplitShotUnit = {
		StunAnimations = { Default = "EnemyWretchCasterOnHit_SplitShot" },
		DeathAnimation = "EnemyWretchCasterDeath_SplitShot",
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSurroundAI",
		DreamBiomeData = elysiumEnemyDreamBiomeData,
		GeneratorData = {
			DifficultyRating = 38,
		},
	},
	SplitShotUnitElite = {
		GeneratorData = {
			DifficultyRating = 135,
		},
	},
	Chariot = {
		StunAnimations = { Default = "ChariotOnHit" },
		DreamBiomeData = elysiumEnemyDreamBiomeData,
		DefaultAIData = {
			PreAttackAngleTowardTarget = false,
			PreMoveAngleTowardTarget = true,
			PreMoveWaitForAngleTowardTarget = true,
			PreMoveStop = true,
			AttackDistanceBuffer = 0,
			StopMoveWithinRange = false,
			RamEffectName = mod.NilValue,
			RamEffectProperties = {
				{
					Property = "Speed",
					Value = 900,
				},
			},
			RamEffectResetProperties = {
				{
					Property = "Speed",
					Value = 300,
				},
			},
			-- SetupDistance is when it can start ramming instead of moving
			SetupDistance = 500,
			SetupTimeout = 7.0,
			-- Longer time ramming before timing out and stopping
			RamTimeout = 3.0,
			RamDistance = 120,
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 100,
	},
	ChariotElite = {
		DefaultAIData = {
			RamEffectProperties = {
				{
					Property = "Speed",
					Value = 950,
				},
			},
			RamEffectResetProperties = {
				{
					Property = "Speed",
					Value = 400,
				},
			},
		},
	},
	ChariotSuperElite = {
		RunHistoryKilledByName = "Chariot",
		DefaultAIData = {
			RamEffectProperties = {
				{
					Property = "Speed",
					Value = 950,
				},
			},
			RamEffectResetProperties = {
				{
					Property = "Speed",
					Value = 500,
				},
			},
		},
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	ChariotSuicide = {
		StunAnimations = { Default = "ChariotSuicideOnHit" },
		BlockNextBiomeEnemyShrineUpgrade = true,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		DefaultAIData = {
			PreAttackAngleTowardTarget = false,
			PreMoveAngleTowardTarget = true,
			PreMoveWaitForAngleTowardTarget = true,
			PreMoveStop = true,
			AttackDistanceBuffer = 0,
			StopMoveWithinRange = false,
			RamEffectName = mod.NilValue,
			RamEffectProperties = {
				{
					Property = "Speed",
					Value = 830,
				},
			},
			RamEffectResetProperties = {
				{
					Property = "Speed",
					Value = 200,
				},
			},
			SetupDistance = 900,
			SetupTimeout = 7.0,
			RamDistance = 120,
			OnFiredFunctionName = "SelfDestruct",
		},
		WeaponOptions = { "ChariotRamDeathWeapon" },
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 50,
	},
	ChariotSuicideElite = {
		BlockAttributes = { "ExtraDamage", "HeavyArmor", "SpreadHitShields", "Massive" },
	},
	FlurrySpawner = {
		StunAnimations = { Default = "SoulSpawnerIdle" },
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DreamBiomeData = elysiumEnemyDreamBiomeData,
		-- Minimum 0.15 to allow OnDeathWeapons to fire from this unit (e.g. ChaosDeathWeaponCurse)
		DestroyDelay = 0.15,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 140,
	},
	FlurrySpawnerSuperElite = {
		-- For some reason EnemyPointRanged doesn't exist in D_Boss01, and setting this to nil doesn't work
		RequiredSpawnPoint = "EnemyPointMelee",
		BlockAttributes = { "Rifts", "Homing", "Tracking", "Unflinching", "Frenzy" },
		-- Explicitly allow raising with Night Bloom
		BlockRaiseDead = false,
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = styxEnemyDreamBiomeData,
	},
	-- #endregion
	-- #region ELYSIUM - Minibosses
	FlurrySpawnerElite = {
		MaxHealth = 2200,
		HealthBuffer = 2800,
		DeathAnimation = "SoulSpawnerDeathMiniboss",
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
		-- To not block the Dash/Blink
		IgnoreCastSlow = true,
	},
	-- #endregion
	-- #region ELYSIUM - Bosses
	Minotaur = {
		-- Base Health: 14000
		-- Prometheus Health: 33000
		-- Heracles Health: 34000
		-- Note that this is NOT multiplied by the ModdedUnitMaxHealthMultiplierBonus
		MaxHealth = 24500,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 18500,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Minotaur" } },
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		AltHealthBarTextIds = {
			-- Miniboss fight: use full name (unless Dream Run)
			{
				TextId = "Minotaur_Full",
				GameStateRequirements = {
					{
						Path = { "CurrentRun", "CurrentRoom", "Name" },
						IsAny = { "Y_MiniBoss01" },
					},
					{
						PathFalse = { "CurrentRun", "IsDreamRun" },
					},
				},
			},
			-- Dream Run Miniboss: Visage of full name
			{
				TextId = "ModsNikkelMHadesBiomes_Minotaur_Full_DreamRun01",
				GameStateRequirements = {
					{
						Path = { "CurrentRun", "CurrentRoom", "Name" },
						IsAny = { "Y_MiniBoss01" },
					},
					{
						PathTrue = { "CurrentRun", "IsDreamRun" },
					},
				},
			},
			-- Dream Run boss fight: Visage of nickname
			{
				TextId = "ModsNikkelMHadesBiomes_Minotaur_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" },
					},
				},
			},
		},
		AltDeathMessageTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_DreamBossesDefeatedMessage",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.26 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.55 } },
			[2] = { DataOverrides = { HealthMultiplier = 0.46 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.8 } },
			[3] = { DataOverrides = { HealthMultiplier = 1.0 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.3 } },
			[4] = { DataOverrides = { HealthMultiplier = 1.8 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.8 } },
		},
		SubtitleColor = game.Color.MinotaurVoice,
		AIStages = {
			[2] = {
				AIData = {
					ThresholdOverrideIfInRoom = { Room = "Y_Boss01", Value = 0.0 },
				},
			},
		},
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "MinotaurOverheadTouchdown",
			-- Moves the damage cone in front of the Minotaur to line up with the Axe and not the character
			SpawnDistance = 90,
			CalcOffset = true,
			CalcAngle = true,
		},
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "TheseusMinotaurKillPresentation",
		KillEnemyEvents = {
			{
				FunctionName = "RecordBossKillerName",
			},
		},
		ManualDeathAnimation = false,
		PreBossAISetupFunctionName = "SetupComboPartners",
		ImmuneToPolymorph = true,
		SkipDisableAllyUnitsOnDeath = true,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 160,
		EnragedPresentation = _PLUGIN.guid .. "." .. "TheseusEnragedPresentation",
		PostActivateEvents = {
			{
				FunctionName = "GenericPresentation",
				Args = {
					OverwriteSourceKeys = {
						PortraitSwapMap = {
							Portrait_Minotaur_Default_01 = "Portrait_Minotaur_Armored_01",
						},
					},
				},
				GameStateRequirements = {
					NamedRequirements = { "BossDifficultyActive" },
				},
			},
		},
		BossPresentationHighPriorityIntroTextLineSets = {
			-- Both moved from BossPresentationIntroTextLineSets
			MinotaurFirstAppearance_NotMetTheseus = {
				PlayOnce = true,
				RequiredFalseTextLines = { "TheseusFirstAppearance_MetBeatMinotaur", "TheseusFirstAppearance_MetNotBeatMinotaur", "TheseusFirstAppearance_NotMetMinotaur", "MinotaurFirstAppearance_MetTheseus" },
				{
					Cue = "/VO/Minotaur_0002",
					Text = "You come from the bowels of hell. This is not your place."
				},
				{
					Cue = "/VO/ZagreusField_1746",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text = "Agreed on both counts! Just passing through, so if you'll excuse me..."
				},
				{
					Cue = "/VO/Minotaur_0003",
					Text =
					"I will not. {#DialogueItalicFormat}<Snort> {#PreviousFormat}The Champion of Elysium would never back down from such a contest. Neither will I."
				},
				{
					Cue = "/VO/ZagreusField_1747",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkEmpathyStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkEmpathy_Return",
					PostLineAnimTarget = "Hero",
					Text =
					"Wait, {#DialogueItalicFormat}you're {#PreviousFormat}not the Champion of Elysium...? You're the Bull of Minos! I can't imagine who's even stronger than you. Is it Heracles? Tell me it's Heracles."
				},
				{
					Cue = "/VO/Minotaur_0004",
					PreLineThreadedFunctionName = "PlayPreLineTauntAnimFromSource",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text =
					"I will not. {#DialogueItalicFormat}<Snort> {#PreviousFormat}You talk too much, short one. Come get destroyed."
				},
			},
			MinotaurFirstAppearance_MetTheseus = {
				PlayOnce = true,
				RequiredAnyTextLines = { "TheseusFirstAppearance_MetBeatMinotaur", "TheseusFirstAppearance_MetNotBeatMinotaur", "TheseusFirstAppearance_NotMetMinotaur" },
				RequiredFalseTextLines = { "MinotaurFirstAppearance_NotMetTheseus" },
				{
					Cue = "/VO/Minotaur_0002",
					Text = "You come from the bowels of hell. This is not your place."
				},
				{
					Cue = "/VO/ZagreusField_1746",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text = "Agreed on both counts! Just passing through, so if you'll excuse me..."
				},
				{
					Cue = "/VO/Minotaur_0003",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					PreLineThreadedFunctionName = "PlayPreLineTauntAnimFromSource",
					Text =
					"I will not. {#DialogueItalicFormat}<Snort> {#PreviousFormat}The Champion of Elysium would never back down from such a contest. Neither will I."
				},
			},
		},
		BossPresentationIntroTextLineSets = {
			MinotaurFirstAppearance_NotMetTheseus = mod.NilValue,
			MinotaurFirstAppearance_MetTheseus = mod.NilValue,
		},
	},
	Minotaur2 = {
		-- Base Health: 16000
		MaxHealth = 25500,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 18000,
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		OnTouchdownFunctionArgs = {
			ProjectileName = "MinotaurArmoredOverheadTouchdown",
			SpawnDistance = 90,
			CalcOffset = true,
			CalcAngle = true,
		},
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "TheseusMinotaurKillPresentation",
		EnragedPresentation = _PLUGIN.guid .. "." .. "TheseusEnragedPresentation",
		AIStages = {
			[2] = {
				AIData = {
					ThresholdOverrideIfInRoom = { Room = "Y_Boss01", Value = 0.0 },
				},
			},
		},
	},
	Theseus = {
		-- Base Health: 9000
		MaxHealth = 18000,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 14500,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Theseus" } },
			[2] = { Source = { LineHistoryName = "Theseus" } },
			[3] = { Source = { LineHistoryName = "Theseus" } },
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_Theseus_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		AltDeathMessageTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_DreamBossesDefeatedMessage",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.26 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.55 } },
			[2] = { DataOverrides = { HealthMultiplier = 0.46 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.8 } },
			[3] = { DataOverrides = { HealthMultiplier = 1.0 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.3 } },
			[4] = { DataOverrides = { HealthMultiplier = 1.8 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.8 } },
		},
		SubtitleColor = game.Color.TheseusVoice,
		LowHealthVoiceLines = {
			[14] = { GameStateRequirements = { { PathFromSource = true, Path = { "AIStageActive" }, IsNone = { 2 } } } },
			[15] = { GameStateRequirements = { { PathFromSource = true, Path = { "AIStageActive" }, IsNone = { 2 } } } },
			[16] = { RequiredAnyUnitAlive = { "Minotaur", "Minotaur2" } },
			[17] = { GameStateRequirements = { { PathFromSource = true, Path = { "AIStageActive" }, IsNone = { 2 } } } },
		},
		-- Doesn't seem to be used
		OnTouchdownFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesUnitTouchdown",
		OnTouchdownFunctionArgs = {
			ProjectileName = "TheseusSpearTouchdown",
		},
		ProjectileBlockPresentationFunctionName = "UnitInvulnerableHitPresentation",
		InvulnerableHitFx = "ShadeShieldBlock",
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "TheseusMinotaurKillPresentation",
		KillEnemyEvents = {
			{
				FunctionName = "RecordBossKillerName",
			},
		},
		ManualDeathAnimation = false,
		PreBossAISetupFunctionName = "SetupComboPartners",
		ImmuneToPolymorph = true,
		SkipDisableAllyUnitsOnDeath = true,
		AdditionalEnemySetupFunctionName = _PLUGIN.guid .. "." .. "SelectTheseusGod",
		EnragedPresentation = _PLUGIN.guid .. "." .. "TheseusEnragedPresentation",
		OnDamagedFunctionName = _PLUGIN.guid .. "." .. "TheseusDamaged",
		PostActivateEvents = {
			{
				FunctionName = "GenericPresentation",
				Args = {
					OverwriteSourceKeys = {
						PortraitSwapMap = {
							Portrait_Theseus_Default_01 = "Portrait_Theseus_Armored_01",
						},
					},
				},
				GameStateRequirements = {
					NamedRequirements = { "BossDifficultyActive" },
				},
			},
		},
		AIStages = {
			[2] = { RandomAIFunctionNames = { _PLUGIN.guid .. "." .. "TheseusGodAI" }, },
		},
		BossPresentationUltraSuperPriorityIntroTextLineSets = {
			-- All three moved from BossPresentationIntroTextLineSets
			TheseusFirstAppearance_NotMetMinotaur = {
				PlayOnce = true,
				RequiredFalseTextLines = { "MinotaurFirstAppearance_NotMetTheseus", "MinotaurFirstAppearance_MetTheseus", "TheseusFirstAppearance_MetBeatMinotaur", "TheseusFirstAppearance_MetNotBeatMinotaur" },
				{
					Cue = "/VO/Theseus_0002",
					Emote = "PortraitEmoteSparkly",
					Text = "Hold, fiend! You'll walk not one more step toward the light of day, so long as I am here."
				},
				{
					Cue = "/VO/Minotaur_0069",
					Speaker = "Minotaur",
					Portrait = "Portrait_Minotaur_Default_01",
					Text =
					"Two against one. Seems hardly fair.... Ah, well! {#DialogueItalicFormat}<Snort> {#PreviousFormat}Let's kill him and be done, king."
				},
				{
					Cue = "/VO/ZagreusField_1763",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text = "Theseus?! The Bull of Minos?! You two are legends! I'd be honored if we had a sporting contest here!"
				},
				{
					Cue = "/VO/Theseus_0003",
					PreLineThreadedFunctionName = "PlayPreLineTauntAnimFromSource",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text =
					"{#DialogueItalicFormat}Ahh{#PreviousFormat}, a naked attempt to sway me from my convictions. Defend yourself, you blackguard! And may the gods show you some mercy, for I shall not!"
				},
			},
			TheseusFirstAppearance_MetBeatMinotaur = {
				PlayOnce = true,
				Priority = true,
				RequiredTextLines = { "MinotaurFirstAppearance_NotMetTheseus" },
				RequiredFalseTextLines = { "TheseusFirstAppearance_NotMetMinotaur", "TheseusFirstAppearance_MetNotBeatMinotaur" },
				RequiredKills = { Minotaur = 1 },
				{
					Cue = "/VO/Minotaur_0070",
					Speaker = "Minotaur",
					Portrait = "Portrait_Minotaur_Default_01",
					Text =
					"I warned you, short one. Now you face a foe more terrible even than I. The only other foe whom I have ever faced, who bested me."
				},
				{
					Cue = "/VO/Theseus_0002",
					Emote = "PortraitEmoteSparkly",
					Text = "Hold, fiend! You'll walk not one more step toward the light of day, so long as I am here."
				},
				{
					Cue = "/VO/ZagreusField_1764",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text = "Theseus?! No way! You two are legends! I'd be honored if we had a sporting contest here!"
				},
				{
					Cue = "/VO/Theseus_0003",
					PreLineThreadedFunctionName = "PlayPreLineTauntAnimFromSource",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text =
					"{#DialogueItalicFormat}Ahh{#PreviousFormat}, a naked attempt to sway me from my convictions. Defend yourself, you blackguard! And may the gods show you some mercy, for I shall not!"
				},
			},
			TheseusFirstAppearance_MetNotBeatMinotaur = {
				PlayOnce = true,
				RequiredTextLines = { "MinotaurFirstAppearance_NotMetTheseus" },
				RequiredFalseTextLines = { "TheseusFirstAppearance_NotMetMinotaur", "TheseusFirstAppearance_MetBeatMinotaur" },
				RequiredFalseKills = { "Minotaur" },
				{
					Cue = "/VO/Minotaur_0071",
					Speaker = "Minotaur",
					Portrait = "Portrait_Minotaur_Default_01",
					Text =
					"Beware, short one. Now you face a foe more terrible even than I. The only foe whom I have ever faced, who bested me."
				},
				{
					Cue = "/VO/Theseus_0002",
					Emote = "PortraitEmoteSparkly",
					Text = "Hold, fiend! You'll walk not one more step toward the light of day, so long as I am here."
				},
				{
					Cue = "/VO/ZagreusField_1764",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkDenialStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkDenialReturnToIdle",
					PostLineAnimTarget = "Hero",
					Text = "Theseus?! No way! You two are legends! I'd be honored if we had a sporting contest here!"
				},
				{
					Cue = "/VO/Theseus_0003",
					PreLineThreadedFunctionName = "PlayPreLineTauntAnimFromSource",
					PreLineWait = 0.35,
					PreLineFunctionName = "StartBossRoomMusic",
					Text =
					"{#DialogueItalicFormat}Ahh{#PreviousFormat}, a naked attempt to sway me from my convictions. Defend yourself, you blackguard! And may the gods show you some mercy, for I shall not!"
				},
			},
		},
		BossPresentationIntroTextLineSets = {
			TheseusFirstAppearance_NotMetMinotaur = mod.NilValue,
			TheseusFirstAppearance_MetBeatMinotaur = mod.NilValue,
			TheseusFirstAppearance_MetNotBeatMinotaur = mod.NilValue,
		}
	},
	Theseus2 = {
		-- Base Health: 12000
		MaxHealth = 20500,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 16500,
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		CollisionReactions = {
			DeepInheritance = true,
			Append = true,
			{
				MinVelocity = 280,
				FunctionName = _PLUGIN.guid .. "." .. "TheseusChariotRamCollision",
			},
		},
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "TheseusMinotaurKillPresentation",
		OnDamagedFunctionName = _PLUGIN.guid .. "." .. "Theseus2Damaged",
		AIStages = {
			[1] = { RandomAIFunctionNames = { _PLUGIN.guid .. "." .. "TheseusChariotAI" }, },
			[2] = { RandomAIFunctionNames = { _PLUGIN.guid .. "." .. "TheseusGodAI" }, },
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 160,
	},
	ModsNikkelMHadesBiomes_HestiaDevotionTracker = {
		InheritFrom = { "HestiaUpgradeRoomWeapon" },
		WakeUpDelay = 0.25,
		WeaponOptions = { "ModsNikkelMHadesBiomes_DevotionHestia" },
	},
	ModsNikkelMHadesBiomes_HestiaDevotionWanderer = {
		InheritFrom = { "HestiaUpgradeRoomWeapon" },
		WakeUpDelay = "nil",
		WakeUpDelayMin = 0.4,
		WakeUpDelayMax = 1.3,
		WeaponOptions = { "ModsNikkelMHadesBiomes_DevotionHestia" },
		DefaultAIData = {
			-- Don't track/target the player directly, move more randomly
			RandomTargetAngle = true,
			TargetOffsetDistanceMin = 150,
			TargetOffsetDistanceMax = 400,
		},
	},
	-- #endregion
	-- #endregion

	-- #region STYX
	-- #region STYX - Regular
	SatyrRanged = {
		StunAnimations = { Default = "SatyrOnHit" },
		DreamBiomeData = styxEnemyDreamBiomeData,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		ActivateDuration = 0.4,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 80,
	},
	SatyrRangedElite = {
		EliteAttributeOptions = game.CombineTables(
			game.CombineTables(
				game.EnemySets.GenericEliteAttributes,
				game.EnemySets.RangedOnlyEliteAttributes
			),
			{ "Hex", "Metallic", }
		),
	},
	RatThug = {
		StunAnimations = { Default = "EnemyRatThugOnHit" },
		DreamBiomeData = styxEnemyDreamBiomeData,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		OnDeathThreadedFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesOnDeathFireProjectile",
		OnDeathFunctionArgs = {
			ProjectileName = "HadesPoisonPuddle",
			ModsNikkelMHadesBiomesSkipIfCharmed = true,
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 40,
	},
	Crawler = {
		StunAnimations = { Default = "EnemyCrawlerIdle" },
		IgnoreSpeedShrine = true,
		DreamBiomeData = styxEnemyDreamBiomeData,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 20,
		SpellSummonDataOverrides = {
			DeepInheritance = true,
			OutgoingDamageModifiers = { { NonPlayerMultiplier = 25, }, },
			MaxHealth = 150,
			HealthBarOffsetY = -200,
		},
	},
	HeavyRangedForked = {
		StunAnimations = { Default = "HeavyRangedForkedCrystal4" },
		DeathAnimation = "HeavyRangedForkedDeath",
		PostAggroAI = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesSurroundAI",
		DreamBiomeData = styxEnemyDreamBiomeData,
		-- This plops a large model of the enemy on the ground which doesn't disappear
		SpawnObstaclesOnDeath = mod.NilValue,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
	},
	HeavyRangedForkedElite = {
		DeathAnimation = "HeavyRangedForkedDeath",
		BlockAttributes = { "ExtraDamage" },
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Metallic", }),
	},
	ThiefImpulseMineLayer = {
		StunAnimations = { Default = "EnemyStyxThiefOnHit" },
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		DreamBiomeData = styxEnemyDreamBiomeData,
		ActivateDuration = 0.5,
		DefaultAIData = {
			BlendTimeoutMin = 0.5,
			BlendTimeoutMax = 1.0,
			AttackWhileBlendingIntervalMin = 0.5,
			AttackWhileBlendingIntervalMax = 1.0,
			AttackWhileMovingIntervalMin = 0.5,
			AttackWhileMovingIntervalMax = 1.0,
			MoveWithinRange = false,
			AttackDistance = 450,
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 50,
	},
	ThiefImpulseMineLayerElite = {
		ActivateDuration = 0.5,
		DefaultAIData = {
			AttackWhileBlendingIntervalMin = 0,
			AttackWhileBlendingIntervalMax = 0.5,
			AttackWhileMovingIntervalMin = 0,
			AttackWhileMovingIntervalMax = 0.5,
		},
		EliteAttributeOptions = game.CombineTables(game.EnemySets.GenericEliteAttributes, { "Metallic", }),
	},
	-- #endregion
	-- #region STYX - Minibosses
	SatyrRangedMiniboss = {
		Health = 1800,
		HealthBuffer = 3100,
		ActivateDuration = 0.4,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 140,
	},
	RatThugMiniboss = {
		Health = 1800,
		HealthBuffer = 6200,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
	},
	HeavyRangedForkedMiniboss = {
		Health = 1200,
		HealthBuffer = 5100,
		DeathAnimation = "HeavyRangedForkedMinibossDeath",
		SpawnObstaclesOnDeath = mod.NilValue,
		ModsNikkelMHadesBiomesIgnoreDeathAngle = true,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
	},
	ThiefImpulseMineLayerMiniboss = {
		Health = 1450,
		HealthBuffer = 3000,
		ActivateDuration = 0.7,
		DefaultAIData = {
			BlendTimeoutMin = 0.5,
			BlendTimeoutMax = 1.0,
			AttackWhileBlendingIntervalMin = 0.5,
			AttackWhileBlendingIntervalMax = 1.0,
			AttackWhileMovingIntervalMin = 0.5,
			AttackWhileMovingIntervalMax = 1.0,
		},
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		IgnoreSprintPhasingStasisStun = true,
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 100,
	},
	CrawlerMiniBoss = {
		MaxHealth = 14000,
		RunHistoryKilledByName = "HadesCrawlerMiniBoss",
		GenusName = "CrawlerMiniBoss_Full",
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_CrawlerMiniBoss_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		AltDeathMessageTextIds = {
			{
				TextId = "DreamBossDefeatedMessage",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		-- This enemy is pre-spawned, and shouldn't be damaged by the Medea curse
		IgnoreCurseDamage = true,
		-- Prevent the elite outline from being added by pretending it already is
		HasOutline = true,
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesCrawlerMiniBossKillPresentation",
		OnDeathFunctionArgs = { Message = "ModsNikkelMHadesBiomes_CrawlerDefeatedMessage", },
		KillEnemyEvents = {
			{
				FunctionName = "RecordBossKillerName",
			},
		},
		BlockRaiseDead = true,
		BlockCharm = true,
		BlockRespawnShrineUpgrade = true,
		IgnoreSpeedShrine = true,
		IsBoss = false,
		IgnoreSprintPhasingStasisStun = true,
	},
	-- #endregion
	-- #region STYX - Bosses
	Hades = {
		ActivateRequirements = {
			RequiredFalseFlags = mod.NilValue,
			OrRequirements = {
				{
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
				{
					{
						PathFalse = { "GameState", "Flags", "HadesEndingFlag" }
					},
				},
			},
		},
		-- Base Health: 17000
		-- Base EM Health: 22000
		-- Chronos Health: 20000
		-- Chronos EM Health: 22000
		-- Typhon Health: 65000
		-- Note that this is NOT multiplied by the ModdedUnitMaxHealthMultiplierBonus
		MaxHealth = 30000,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 26000,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Hades" } },
			[2] = { Source = { LineHistoryName = "Hades" } },
			[3] = {
				Source = { LineHistoryName = "Hades" },
				[21] = { RequiredOneOfTraits = game.GameData.AllDuoBoons },
			},
			[4] = { Source = { LineHistoryName = "Hades" } },
			[5] = { Source = { LineHistoryName = "Hades" } },
		},
		ShrineDataOverwrites = {
			MaxHealth = 36000,
			ModsNikkelMHadesBiomesGoddessModeMaxHealth = 31500,
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { HealthMultiplier = 0.24, HealingMultiplier = 0.24 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.35 } },
			[2] = { DataOverrides = { HealthMultiplier = 0.36, HealingMultiplier = 0.36 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.6 } },
			[3] = { DataOverrides = { HealthMultiplier = 0.82, HealingMultiplier = 0.82 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.95 } },
			[4] = { DataOverrides = { HealthMultiplier = 1.35 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.4 } },
		},
		SetupEvents = {
			{
				FunctionName = "OverwriteSelf",
				Args = {
					-- Reduced DreamBiomeData multipliers to compensate for EM's increased MaxHealth (36000 vs 30000)
					DreamBiomeData = {
						[1] = { DataOverrides = { HealthMultiplier = 0.2, HealingMultiplier = 0.2 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.35 } },
						[2] = { DataOverrides = { HealthMultiplier = 0.3, HealingMultiplier = 0.3 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.6 } },
						[3] = { DataOverrides = { HealthMultiplier = 0.68, HealingMultiplier = 0.68 }, AddOutgoingDamageModifier = { PlayerMultiplier = 0.95 } },
						[4] = { DataOverrides = { HealthMultiplier = 1.13 }, AddOutgoingDamageModifier = { PlayerMultiplier = 1.4 } },
					},
				},
				GameStateRequirements = {
					NamedRequirements = { "BossDifficultyActive" },
				},
			},
		},
		BossPresentationOutroRepeatableTextLineSets = {
			LordHadesMiscDefeat16 = { RequiredOneOfTraits = game.GameData.AllDuoBoons },
			LordHadesMiscDefeat17 = { RequiredOneOfTraits = game.GameData.AllDuoBoons },
			LordHadesMiscPostEndingDefeat07 = { RequiredOneOfTraits = game.GameData.AllDuoBoons },
			LordHadesMiscPostEndingDefeat08 = { RequiredOneOfTraits = game.GameData.AllDuoBoons },
		},
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_Hades_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		AltDeathMessageTextIds = {
			{
				TextId = "DreamBossDefeatedMessage",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		SubtitleColor = game.Color.HadesVoice,
		DestroyDelay = 0,
		-- It's misaligned/not tracking correctly
		Phase2VFX = mod.NilValue,
		BossDifficultyShrineRequiredCount = 4,
		SelectCustomSpawnOptions = _PLUGIN.guid .. "." .. "SetupHadesSpawnOptions",
		OnDeathFunctionName = _PLUGIN.guid .. "." .. "HadesKillPresentation",
		OnDeathFunctionArgs = {
			IsBiomeBoss = true,
			AddInterBiomeTimerBlock = true,
		},
		KillEnemyEvents = {
			{
				FunctionName = "RecordBossKillerName",
			},
		},
		DefaultAIData = {
			PreAttackEndFunctionName = _PLUGIN.guid .. "." .. "EnemyHandleInvisibleAttack",
			PostInvisibilityFunction = _PLUGIN.guid .. "." .. "HadesTeleport",
			-- A little quicker to line up with the smoke better
			InvisibilityFadeOutDuration = 0.85,
			DashRequireLoS = true,
			SpawnCountDampenTraits = { HadesChronosDebuffBoon = true, },
			-- If VoR is active at the current biome depth, Deep Dissent's effect is converted into spawning normal Super Elite enemies, instead of fewer enemies
			SpawnCountDampenShrineUpgrade = "BossDifficultyShrineUpgrade",
		},
		-- Handled by the Cast projectile itself
		OutgoingDamageModifiers = mod.NilValue,
		ImmuneToPolymorph = true,
		NeverLeavesShadeMerc = true,
		RunHistoryKilledByName = "NPC_Hades_01",
		BossKillVoiceLines = {
			-- Replacing the GlobalVoiceLines.FinalBossDefeatedVoiceLines which don't exist anyways
			[2] = { GlobalVoiceLines = "CatFamiliarBossFightLastHitVoiceLines" },
			-- [3] is a potential Skelly summon commenting
			[4] = { GlobalVoiceLines = "SeleneVictoryVoiceLines" },
		},
		ModsNikkelMHadesBiomesEffectVfxOffsetZ = 200,

		-- Moving EM voiceline to a custom lower priority to prevent it playing instead of a story event
		BossPresentationSuperPriorityIntroTextLineSets = {
			LordHadesExtremeMeasures01 = mod.NilValue,
		},
		BossPresentationHighPriorityIntroTextLineSets = {
			LordHadesExtremeMeasures01 = {
				PlayOnce = true,
				PreEventWait = 1.0,
				RequiredMinActiveMetaUpgradeLevel = { Name = "BossDifficultyShrineUpgrade", Count = 4 },
				EndVoiceLines = {
					UsePlayerSource = true,
					PreLineWait = 1.25,
					-- Let's go!
					{ Cue = "/VO/ZagreusField_4330" },
				},
				{
					Cue = "/VO/HadesField_0611",
					PreLineWait = 0.35,
					Text =
					"I was reviewing the terms of the Pact of Punishment to which you are bound. Even when my servants resort to extreme measures, they were still unable to surpass you, then. So now, it is my turn."
				},
				{
					Cue = "/VO/ZagreusField_4329",
					Portrait = "Portrait_Zag_Default_01",
					Speaker = "CharProtag",
					PreLineAnim = "ZagreusTalkEmpathyStart",
					PreLineAnimTarget = "Hero",
					PostLineAnim = "ZagreusTalkEmpathy_Return",
					PostLineAnimTarget = "Hero",
					Text =
					"Caught you unprepared, did I? After Theseus and his Macedonian, I half-expected to see you thundering around on some golden chariot of your own, drawn by sable steeds, that sort of thing. But it's just you."
				},
				{
					Cue = "/VO/HadesField_0612",
					PostLineAnim = "HadesBattleIntro",
					Portrait = "Portrait_Hades_HelmCape_01",
					AngleTowardTargetId = 40000,
					PreLineFunctionName = "StartFinalBossRoomIntroMusic",
					PostLineFunctionName = "StartFinalBossRoomMusic",
					PreContentSound = "/Leftovers/Menu Sounds/TextReveal3",
					PreLineWait = 0.35,
					Text =
					"It is just me, indeed. However... that should be more than necessary, here. No holding back this time, Zagreus. Are you ready?"
				},
			},
		},
		BossPresentationIntroTextLineSets = {
			-- The alt version fits better, and this one is missing PostLineAnim = "HadesBattleIntro"
			LordHadesAboutEternalWinter01 = mod.NilValue,
		},
		BossPresentationOutroTextLineSets = {
			LordHadesDefeated01 = {
				-- Just in case
				SuperPriority = true,
			},
			LordHadesExtremeMeasuresDefeat01 = {
				-- To not be able to play this as the first conversation, we need LordHadesDefeated01 to be played first
				RequiredTextLines = { "PersephoneFirstMeeting" },
			},
			LordHadesChaosSurfaceQuestDefeat01 = {
				GameStateRequirements = {
					{
						Path = { "GameState", "TextLinesRecord" },
						HasAll = { "ChaosSurfaceQuest01", "LordHadesDefeated02" },
					},
					{
						Path = { "CurrentRun", "KeepsakeCache" },
						UseLength = true,
						Comparison = "==",
						Value = 1,
					},
					{
						PathTrue = { "CurrentRun", "Hero", "TraitDictionary", "RandomBlessingKeepsake" },
					},
				},
				RequiredTextLines = mod.NilValue,
				RequiredTrait = mod.NilValue,
				EndVoiceLines = { [1] = { PreLineWait = 4.6, Cue = "/VO/Chaos_0151", Text = "{#Emph}<Laughter>" }, },
			},
		},
	},
	HadesAmmo = {
		MaxHealth = 350,
		DreamBiomeData = styxEnemyDreamBiomeData,
		AIOptions = { _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesAttackAndDie", },
		AttackTimerOffsetY = -170,
		UseActivatePresentation = false,
		IgnoreCastSlow = true,
		BlockRaiseDead = true,
		BlockRespawnShrineUpgrade = true,
		BlockCharm = true,
		ImmuneToPolymorph = true,
		RunHistoryKilledByName = "NPC_Hades_01",
		DefaultAIData = {
			-- Otherwise the blast is delayed if the player moves out of range, as the static cast tries to "move" towards the player
			MoveWithinRange = false,
			WaitForAngleTowardTarget = false,
		},
	},
	NPC_Hades_Story_02 = {
		ActivateRequirements = {
			RequiredTextLines = mod.NilValue,
			RequiredFalseTextLines = mod.NilValue,
			-- Same as BossHadesPeaceful
			{
				PathTrue = { "GameState", "TextLinesRecord", "PersephoneMeeting09" }
			},
			{
				PathFalse = { "GameState", "TextLinesRecord", "PersephoneReturnsHome01" }
			},
			{
				PathFalse = { "CurrentRun", "IsDreamRun" }
			},
		},
		SelectCustomSpawnOptions = "nil",
		IsBoss = false,
	},
	-- #endregion
	-- #endregion

	-- #region CHARON
	Charon = {
		-- Note that this is NOT multiplied by the ModdedUnitMaxHealthMultiplierBonus
		MaxHealth = 21000,
		ModsNikkelMHadesBiomesGoddessModeMaxHealth = 18000,
		CauseOfDeathVoiceLines = {
			Queue = "Interrupt",
			[1] = { Source = { LineHistoryName = "Charon" } },
		},
		ModsNikkelMHadesBiomesIgnoreModdedHealthModifiers = true,
		AltHealthBarTextIds = {
			{
				TextId = "ModsNikkelMHadesBiomes_Charon_DreamRun01",
				GameStateRequirements = {
					{
						PathTrue = { "CurrentRun", "IsDreamRun" }
					},
				},
			},
		},
		SubtitleColor = game.Color.CharonVoice,
		RunHistoryKilledByName = "NPC_Charon_01",
		AIStages = {
			[2] = { TransitionUnthreadedFunctionNames = { _PLUGIN.guid .. "." .. "RandomizeCover" }, },
			[3] = { TransitionUnthreadedFunctionNames = { _PLUGIN.guid .. "." .. "RandomizeCover" }, },
		},
		IgnoreSprintPhasingStasisStun = true,
		EffectBlocks = { "BlockStun" },
	},
	CharonGhostChargeSource = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		RunHistoryKilledByName = "NPC_Charon_01",
		DefaultAIData = {
			DeepInheritance = true,
			WeaponName = "CharonGhostCharge",
			-- Moved in here from the normal Enemy data
			ProjectileName = "CharonGhostCharge",
			PreAttackDuration = 0.0,
			FireDuration = 0.0,
			PostAttackDuration = 0.0,
			SkipMovement = true,
			SkipAngleTowardTarget = true,
			TargetSelf = true,
			ProjectileDestinationOffsetFromTarget = true,
			ProjectileOffsetDistance = 100,
		},
	},
	-- #endregion

	-- #region ENVIRONMENT
	BaseBreakable = {
		CollisionReaction = mod.NilValue,
		CollisionReactions = {
			{
				MinVelocity = 780,
				KillSelf = true,
			}
		},
		-- So that they also break when sprinted into when The Swift Runner/SprintShieldMetaUpgrade is active
		ModsNikkelMHadesBiomesForceCollisionOnSprintPhase = true,
	},
	Breakable = {
		CannotDieFromDamage = true,
		OnDamagedFunctionName = _PLUGIN.guid .. "." .. "BreakableOnHitModsNikkelMHadesBiomes",
		DeathAnimation = "BreakableDeathAnim",
		DeathSound = "/SFX/CeramicPotSmash",
		SetupEvents = {
			{
				FunctionName = "RandomizeObject",
				Args = {
					RandomizeSets = {
						{ Animation = { "ModsNikkelMHadesBiomesBreakableIdle1" }, },
						{ Animation = { "ModsNikkelMHadesBiomesBreakableIdle2" }, },
						{ Animation = { "ModsNikkelMHadesBiomesBreakableIdle3" }, },
					},
				},
			},
		},
		ValueOptions = {
			[1] = {
				Chance = 0.04,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue3Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[2] = {
				Chance = 0.04,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue2Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[3] = {
				Chance = 0.05,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue1Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
		},
	},
	BreakableAsphodel = {
		CannotDieFromDamage = true,
		OnDamagedFunctionName = _PLUGIN.guid .. "." .. "BreakableOnHitModsNikkelMHadesBiomes",
		DeathAnimation = "BreakableDeathAnim",
		DeathSound = "/SFX/CeramicPotSmash",
		SetupEvents = {
			{
				FunctionName = "RandomizeObject",
				Args = {
					RandomizeSets = {
						{ Animation = { "BreakableAsphodelIdle" }, },
						{ Animation = { "BreakableAsphodelIdle2" }, },
						{ Animation = { "BreakableAsphodelIdle3" }, },
					},
				},
			},
		},
		ValueOptions = {
			[1] = {
				Chance = 0.04,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue3Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[2] = {
				Chance = 0.04,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue2Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[3] = {
				Chance = 0.05,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue1Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
		},
	},
	BreakableElysium = {
		CannotDieFromDamage = true,
		OnDamagedFunctionName = _PLUGIN.guid .. "." .. "BreakableOnHitModsNikkelMHadesBiomes",
		DeathAnimation = "BreakableDeathElysium",
		DeathSound = "/SFX/CeramicPotSmash",
		SetupEvents = {
			{
				FunctionName = "RandomizeObject",
				Args = {
					RandomizeSets = {
						{ Animation = { "BreakableElysiumIdle1" }, },
						{ Animation = { "BreakableElysiumIdle2" }, },
						{ Animation = { "BreakableElysiumIdle3" }, },
					},
				},
			},
		},
		ValueOptions = {
			[1] = {
				Chance = 0.04,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue3Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[2] = {
				Chance = 0.05,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue2Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[3] = {
				Chance = 0.05,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue1Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
		},
	},
	BreakableStyx = {
		CannotDieFromDamage = true,
		OnDamagedFunctionName = _PLUGIN.guid .. "." .. "BreakableOnHitModsNikkelMHadesBiomes",
		DeathAnimation = "BreakableDeathStyx",
		DeathSound = "/SFX/CeramicPotSmash",
		SetupEvents = {
			{
				FunctionName = "RandomizeObject",
				Args = {
					RandomizeSets = {
						{ Animation = { "BreakableStyxIdle1" }, },
						{ Animation = { "BreakableStyxIdle2" }, },
						{ Animation = { "BreakableStyxIdle3" }, },
					},
				},
			},
		},
		ValueOptions = {
			[1] = {
				Chance = 0.15,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue3Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[2] = {
				Chance = 0.18,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue2Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
			[3] = {
				Chance = 0.20,
				GameStateRequirements = {
					{
						PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_BreakableValue1Incantation" }
					},
					RequiredCosmetics = mod.NilValue,
					RequiredFalseCosmetics = mod.NilValue,
				},
			},
		},
	},
	DartTrapEmitter = {
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.0 }, { NonPlayerMultiplier = 30 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.6 }, { NonPlayerMultiplier = 35 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 3.0 }, { NonPlayerMultiplier = 40 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 3.0 }, { NonPlayerMultiplier = 40 } } } },
		},
	},
	BlastCubeFusedRegenerating = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		OnDeathFireWeapons = { "BlastCubeExplosionElysium" },
		FuseWarningProjectileName = "ModsNikkelMHadesBiomesBlastWarningDecalElysium",
		IgnoreSprintPhasingStasisStun = true,
		SkipRecordDestroyedState = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.0 }, { NonPlayerMultiplier = 30 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.5 }, { NonPlayerMultiplier = 35 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 2.0 }, { NonPlayerMultiplier = 45 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 2.0 }, { NonPlayerMultiplier = 45 } } } },
		},
	},
	PhalanxTrap = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		-- Swapping to the actual DisabledAnimation doesn't work correctly, so to stop the snapping animation, we just use the Idle animation
		DisabledAnimation = "PhalanxTrapIdle",
		ProjectileName = "PhalanxTrapWeapon",
		AIAttackDistance = 150,
		OutgoingDamageModifiers = { { NonPlayerMultiplier = 10.0, }, },
		AIOptions = { _PLUGIN.guid .. "." .. "AttackOnlyGroups", },
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.75 }, { NonPlayerMultiplier = 10 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.0 }, { NonPlayerMultiplier = 15 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.25 }, { NonPlayerMultiplier = 20 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.25 }, { NonPlayerMultiplier = 20 } } } },
		},
	},
	PhalanxTrapPassive = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "PhalanxTrapWeapon",
			-- Moved in here from the normal Enemy data
			PreAttackFx = "ShieldCharge",
			PreAttackEndShake = true,
			PreAttackFlashSound = "/Leftovers/SFX/AuraOnLoud",
			PreAttackAnimation = "PhalanxTrapPreAttack",
			FireAnimation = "PhalanxTrapFire",
			PreAttackSound = "/SFX/TrapSet",
			ReloadedSound = "/Leftovers/Menu Sounds/TalismanMetalClankDown",
			SkipMovement = true,
			SkipAngleTowardTarget = true,
			PreAttackDuration = 0.6,
			PostAttackCooldown = 2.0,
			TargetSelf = true,
			TargetOffsetForward = 100,
		},
		AIOptions = { _PLUGIN.guid .. "." .. "PassiveAttack", },
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.75 }, { NonPlayerMultiplier = 10 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.0 }, { NonPlayerMultiplier = 15 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.25 }, { NonPlayerMultiplier = 20 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.25 }, { NonPlayerMultiplier = 20 } } } },
		},
	},
	ArcherTrap = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "ArcherTrapWeapon",
			-- Moved in here from the normal Enemy data
			DisabledAnimation = "ArcherTrapDeactivated",
			PreAttackDuration = 2.0,
			FireDuration = 0.3,
			PostAttackDuration = 0.5,
			PostAttackCooldown = 3.0,
			PreAttackAnimation = "ArcherTrapPreAttack",
			FireAnimation = "ArcherTrapIdle",
			PostAttackAnimation = "ArcherTrapIdle",
			ReloadingLoopSound = "/SFX/TrapSettingLoop",
			ReloadedSound = "/SFX/ArcherTrapReloaded",
			PreAttackEndShake = true,
			SkipMovement = true,
			SkipAngleTowardTarget = true,
			TargetSelf = true,
			TargetOffsetForward = 100,
			IdleAnimation = "ArcherTrapIdle",
		},
		AIOptions = { _PLUGIN.guid .. "." .. "PassiveAttack", },
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.5 }, { NonPlayerMultiplier = 20 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.8 }, { NonPlayerMultiplier = 30 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 35 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 35 } } } },
		},
	},
	GasTrapPassive = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "GasTrapWeaponPassive",
			-- Moved in here from the normal Enemy data
			AIAttackDistance = 100,
			AIResetDistance = 110,
			IdleAnimation = "GasTrapActivated",
			PreAttackAnimation = "GasTrapActivated",
			DisabledAnimation = "TrapFissureDisabled",
			PreAttackDuration = 3.0,
			PostAttackCooldownMin = 15.0,
			PostAttackCooldownMax = 20.0,
			PreAttackColor = game.Color.White,
			WakeUpDelayMin = 5.0,
			WakeUpDelayMax = 15.0,
			PostAttackFlash = false,
		},
		AIOptions = { _PLUGIN.guid .. "." .. "PassiveAttack", },
		IgnoreSprintPhasingStasisStun = true,
	},
	PoisonTrap = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "PoisonTrapWeapon",
			-- Moved in here from the normal Enemy data
			IdleAnimation = "GasTrapPoisonIdle",
			PreAttackAnimation = "GasTrapPoisonActivated",
			DisabledAnimation = "GasTrapPoisonDisabled",
			PreAttackDuration = 1.5,
			PostAttackCooldown = 15.0,
			PreAttackColor = game.Color.White,
			WakeUpDelayMin = 5.0,
			WakeUpDelayMax = 15.0,
			PostAttackFlash = false,
		},
		AIOptions = { _PLUGIN.guid .. "." .. "PassiveAttack", },
	},
	SawTrap = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "SawTrapWeapon",
			-- Moved in here from the normal Enemy data
			IdleAnimation = "SawTrapIdle",
			DisabledAnimation = "SawTrapDeactivated",
			PreAttackDuration = 0.5,
			FireDuration = 0.3,
			PostAttackDuration = 0.5,
			PostAttackCooldown = 2.5,
			PreAttackAnimation = "SawTrapPreAttack",
			FireAnimation = "SawTrapFire",
			ReloadingLoopSound = "/SFX/TrapSettingLoop",
			ReloadedSound = "/SFX/ArcherTrapReloaded",
			SkipMovement = true,
			SkipAngleTowardTarget = true,
			TargetSelf = true,
			TargetOffsetForward = 100,
		},
		AIOptions = { _PLUGIN.guid .. "." .. "PassiveAttack", },
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.5 }, { NonPlayerMultiplier = 20 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.8 }, { NonPlayerMultiplier = 30 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 35 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 35 } } } },
		},
	},
	AxeTrap = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "AxeTrapWeapon",
			UseResetAnimationIfActive = true,
			ResetAnimation = "AxeTrapReset",
			PreAttackFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesToggleTrapState",
			PostAttackEndFunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesToggleTrapState",
		},
		WeaponName = "AxeTrapWeapon",
		ModsNikkelMHadesBiomesFlipIfRoomFlipped = true,
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.3 }, { NonPlayerMultiplier = 5 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.7 }, { NonPlayerMultiplier = 12 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 25 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 25 } } } },
		},
	},
	AxeTrapTrigger = {
		ModsNikkelMHadesBiomesIsModdedEnemy = true,
		DefaultAIData = {
			ProjectileName = "AxeTrapWeapon",
			-- Moved in here from the normal Enemy data
			AIAttackDistance = 100,
			AIResetDistance = 110,
			PreAttackDuration = 0.2,
			PostAttackCooldown = 2.0,
			LinkedEnemy = "DartTrapEmitter",
			IdleAnimation = "DartTrapIdle",
			PreAttackAnimation = "DartTrapPreFire",
			PreAttackSound = "/SFX/TrapSet",
			PostAttackAnimation = "DartTrapPressed",
			ReloadingLoopSound = "/SFX/TrapSettingLoop",
			ReloadedSound = "/Leftovers/Menu Sounds/TalismanMetalClankDown",
			SkipAngleTowardTarget = true,
			DisabledAnimation = "DartTrapDeactivated",
		},
		AIOptions = { _PLUGIN.guid .. "." .. "RemoteAttackModsNikkelMHadesBiomes" },
		WeaponName = "AxeTrapWeapon",
		IgnoreSprintPhasingStasisStun = true,
		DreamBiomeData = {
			[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.3 }, { NonPlayerMultiplier = 5 } } } },
			[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 0.7 }, { NonPlayerMultiplier = 10 } } } },
			[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 25 } } } },
			[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.2 }, { NonPlayerMultiplier = 25 } } } },
		},
	},
	-- #endregion

	-- #region DEVOTION
	-- Compatibility: Droppable Gods
	ZeusUpgradeRoomWeapon = mod.NilValue,
	DionysusUpgradeRoomWeapon = mod.NilValue,
	DemeterUpgradeRoomWeapon = mod.NilValue,
	AresUpgradeRoomWeapon = mod.NilValue,
	ArtemisUpgradeRoomWeapon = mod.NilValue,
	AphroditeUpgradeRoomWeapon = mod.NilValue,
	AthenaUpgradeRoomWeapon = mod.NilValue,
	PoseidonUpgradeRoomWeapon = mod.NilValue,
	-- #endregion
}

-- Some keys were renamed in the DefaultAIData property
local enemyKeyReplacements = {
	RequiredIntroEncounter = "IntroEncounterName",
	-- Key is only used for the four breakables
	ValueOptions = "BreakableValueOptions",
	-- For the ShadeNaked
	AIPickupType = "AIPickupTypes",
	-- Should be the same as for AIData in in WeaponData.lua
	DefaultAIData = {
		AttackSlots = { TeleportToId = "InstantTeleportToId", },
		AIAttackDistance = "AttackDistance",
		AIBufferDistance = "RetreatBufferDistance",
		AITrackTargetDuringCharge = "TrackTargetDuringCharge",
		AILineOfSightBuffer = "LoSBuffer",
		AILineOfSighEndBuffer = "LoSEndBuffer",
		AIMoveWithinRangeTimeout = "MoveWithinRangeTimeout",
		TargetFriends = "TargetRequiredKillEnemy",
		AIMoveWithinRangeTimeoutMin = "MoveWithinRangeTimeoutMin",
		AIMoveWithinRangeTimeoutMax = "MoveWithinRangeTimeoutMax",
		AIRequireUnitLineOfSight = "RequireUnitLoS",
		AIRequireProjectileLineOfSight = "RequireProjectileLoS",
		AIAngleTowardsPlayerWhileFiring = "AngleTowardsTargetWhileFiring",
		AIFireTicksMin = "FireTicksMin",
		AIFireTicksMax = "FireTicksMax",
		-- Done manually, to make sure it's done before others
		-- FireInterval = "DumbFireInterval",
		AIFireTicksCooldown = "FireInterval",
		StandOffTime = "SurroundRefreshInterval",
		FireCooldown = "FireInterval",
		TeleportToSpawnPoints = "PreMoveTeleport",
		PostAttackTeleportToSpawnPoints = "PostAttackEndTeleport",
		PostAttackAIDumbFireWeapons = "PostAttackDumbFireWeapons",
		SkipAttackAfterMoveTimeout = "SkipAttackIfMoveTimeout",
	},
	AttackSlots = { TeleportToId = "InstantTeleportToId", },
	-- Same as above, but on the root level
	AIAttackDistance = "AttackDistance",
	AIBufferDistance = "RetreatBufferDistance",
	AITrackTargetDuringCharge = "TrackTargetDuringCharge",
	AILineOfSightBuffer = "LoSBuffer",
	AILineOfSighEndBuffer = "LoSEndBuffer",
	AIMoveWithinRangeTimeout = "MoveWithinRangeTimeout",
	TargetFriends = "TargetRequiredKillEnemy",
	AIMoveWithinRangeTimeoutMin = "MoveWithinRangeTimeoutMin",
	AIMoveWithinRangeTimeoutMax = "MoveWithinRangeTimeoutMax",
	AIRequireUnitLineOfSight = "RequireUnitLoS",
	AIRequireProjectileLineOfSight = "RequireProjectileLoS",
	AIAngleTowardsPlayerWhileFiring = "AngleTowardsTargetWhileFiring",
	AIFireTicksMin = "FireTicksMin",
	AIFireTicksMax = "FireTicksMax",
	-- Done manually, to make sure it's done before others
	-- FireInterval = "DumbFireInterval",
	AIFireTicksCooldown = "FireInterval",
	StandOffTime = "SurroundRefreshInterval",
	FireCooldown = "FireInterval",
	TeleportToSpawnPoints = "PreMoveTeleport",
	PostAttackTeleportToSpawnPoints = "PostAttackEndTeleport",
	PostAttackAIDumbFireWeapons = "PostAttackDumbFireWeapons",
	SkipAttackAfterMoveTimeout = "SkipAttackIfMoveTimeout",
}

-- Modifications to Hades II enemies
-- Only modify enemies that are not being used in Hades II in this way!
-- Needs to be done before the enemy data is added to the game
game.EnemyData.SpikeTrap.DefaultAIData.TargetGroups = { "GroundEnemies", "HeroTeam", }
game.EnemyData.SpikeTrap.AIOptions = { "GuardAI", }
game.EnemyData.SpikeTrap.DreamBiomeData = {
	[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.0 }, { NonPlayerMultiplier = 20 } } } },
	[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 2.0 }, { NonPlayerMultiplier = 25 } } } },
	[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 4.0 }, { NonPlayerMultiplier = 30 } } } },
	[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 4.0 }, { NonPlayerMultiplier = 30 } } } },
}
game.EnemyData.BlastCubeFused.DreamBiomeData = {
	[1] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.0 }, { NonPlayerMultiplier = 50 } } } },
	[2] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 1.5 }, { NonPlayerMultiplier = 60 } } } },
	[3] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 2.0 }, { NonPlayerMultiplier = 70 } } } },
	[4] = { DataOverrides = { OutgoingDamageModifiers = { { PlayerMultiplier = 2.0 }, { NonPlayerMultiplier = 70 } } } },
}

mod.AddTableKeysSkipDupes(game.EnemyData.Elite.EliteAttributeData, {
	Smoked = {
		GameStateRequirements = {
			{
				PathTrue = { "CurrentRun", "ModsNikkelMHadesBiomesIsModdedRun" },
			},
			{
				PathTrue = { "GameState", "EncountersCompletedCache", "BossHarpy1" },
			},
		},
		AddDumbFireWeaponsOnSpawn = { "EliteSmoke" },
	},
	Disguise = {
		GameStateRequirements = {
			{
				PathTrue = { "CurrentRun", "ModsNikkelMHadesBiomesIsModdedRun" },
			},
			{
				Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
				IsAny = { "Tartarus", },
			},
		},
		SkipApplyOnClones = true,
		DifficultyRatingMultiplier = 5.0,
		AddDumbFireWeaponsOnSpawn = { "EliteClones" },
		DataOverrides = {
			KillSpawnsOnDeath = true,
		},
		BlockAttributes = { "SpreadHitShields", "Metallic" },
	},
	Beams = {
		GameStateRequirements = {
			{
				PathTrue = { "CurrentRun", "ModsNikkelMHadesBiomesIsModdedRun" },
			},
		},
		AddDumbFireWeaponsOnSpawn = { "EliteBeams" },
		BlockAttributes = { "Blink" },
	},
	MultiEgg = {
		GameStateRequirements = {
			{
				PathTrue = { "CurrentRun", "ModsNikkelMHadesBiomesIsModdedRun" },
			},
		},
		AddDeathWeapons = { "EliteDeathMultiEgg" },
	},
})
-- Disguise and SpreadHitShields cannot be used together
game.EnemyData.Elite.EliteAttributeData.SpreadHitShields.BlockAttributes = game.EnemyData.Elite.EliteAttributeData
		.SpreadHitShields.BlockAttributes or {}
table.insert(game.EnemyData.Elite.EliteAttributeData.SpreadHitShields.BlockAttributes, "Disguise")
-- Beams and Blink cannot be used together
game.EnemyData.Elite.EliteAttributeData.Blink.BlockAttributes = game.EnemyData.Elite.EliteAttributeData
		.Blink.BlockAttributes or {}
table.insert(game.EnemyData.Elite.EliteAttributeData.Blink.BlockAttributes, "Beams")
-- Metallic and Disguise cannot be used together
game.EnemyData.Elite.EliteAttributeData.Metallic.BlockAttributes = game.EnemyData.Elite.EliteAttributeData
		.Metallic.BlockAttributes or {}
table.insert(game.EnemyData.Elite.EliteAttributeData.Metallic.BlockAttributes, "Disguise")

mod.ApplyModificationsAndInheritEnemyData(mod.EnemyData, enemyModifications, enemyReplacements, enemyKeyReplacements)
