modutil.mod.Path.Wrap("DoPatches", function(base)
	if game.GameState ~= nil then
		-- #region Config automatic unlocks
		if config.cheats.z_UnlockGameplayIncantations then
			for incantationName, incantationData in pairs(game.WorldUpgradeData) do
				if incantationData.ModsNikkelMHadesBiomesCanAutoUnlock and not game.GameState.WorldUpgradesAdded[incantationName] then
					game.UnlockWorldUpgrade(incantationName)
				end
			end
			mod.DebugPrint("Permanently unlocked all gameplay incantations!", 3)
		end

		if config.cheats.z_UnlockAllCosmetics then
			-- Also unlock the cosmetics incantation to be consistent
			if not game.GameState.WorldUpgradesAdded[mod.UnlockCosmeticsIncantationName] then
				game.UnlockWorldUpgrade(mod.UnlockCosmeticsIncantationName)
			end

			for _, cosmeticName in ipairs(mod.ModdedCosmeticIds) do
				if game.WorldUpgradeData[cosmeticName] ~= nil then
					-- Mark ownership without changing WorldUpgrades, which tracks currently equipped cosmetics
					game.GameState.WorldUpgradesAdded[cosmeticName] = true
					game.GameState.WorldUpgradesViewed[cosmeticName] = true
					game.GameState.WorldUpgradesRevealed[cosmeticName] = true
				end
			end

			local moddedSnakeFamiliarCostumeIds = {
				"ModsNikkelMHadesBiomes_FamiliarCostume_SnakeDefault",
				"ModsNikkelMHadesBiomes_FamiliarCostume_SnakeDelphic",
				"ModsNikkelMHadesBiomes_FamiliarCostume_SnakePuppet",
				"ModsNikkelMHadesBiomes_FamiliarCostume_SnakeRegal",
				"ModsNikkelMHadesBiomes_FamiliarCostume_SnakeLernaean",
				"ModsNikkelMHadesBiomes_FamiliarCostume_SnakeNightmare",
			}
			for _, costumeName in ipairs(moddedSnakeFamiliarCostumeIds) do
				game.UnlockWorldUpgrade(costumeName)
			end
			mod.DebugPrint("Permanently unlocked all cosmetics!", 3)
		end

		if config.cheats.z_UnlockAllKeepsakesAndCompanions then
			game.GameState.AssistUnlocks = game.GameState.AssistUnlocks or {}
			for _, traitName in ipairs(game.ConcatTableValuesIPairs(game.ShallowCopyTable(mod.SharedKeepsakePortKeepsakeTraitNames), mod.AssistTraitNames)) do
				local keepsakeData = game.GetKeepsakeData(traitName)
				keepsakeData.GiftLevelData.GameStateRequirements = {}
				if game.TraitData[traitName].Slot == "Assist" then
					game.GameState.AssistUnlocks[traitName] = 4
				end
			end
			mod.DebugPrint("Unlocked all keepsakes and companions and upgraded companions to rank 5!", 3)
		end
		--#endregion

		-- IMPORTANT: Whenever the revision-gated patches below are changed, increase the PatchRevision number at the end of this function
		-- All required checks will run once with the previous GameState's PatchRevision number, and then the PatchRevision number will be updated to the latest one
		game.GameState.ModsNikkelMHadesBiomesPatchRevision = game.GameState.ModsNikkelMHadesBiomesPatchRevision or 0
		mod.DebugPrint(
			"Applying patches to GameState, current patch revision: " .. game.GameState.ModsNikkelMHadesBiomesPatchRevision, 4)

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 1 then
			-- #region RunHistory
			if not game.IsEmpty(game.GameState.RunHistory) then
				for _, runData in pairs(game.GameState.RunHistory) do
					if mod.WasModdedRun(runData) then
						-- #region Fix any older runs from before the uninstall-error was fixed
						if runData.EndingRoomName ~= nil and runData.EndingRoomName ~= "BaseRoom" then
							runData.VictoryMessage = (runData.VictoryMessage or "") .. "#" .. (runData.EndingRoomName or "")
							runData.EndingRoomName = nil
						elseif runData.EndingRoomName == "BaseRoom" and runData.VictoryMessage ~= nil and string.find(runData.VictoryMessage, "#") then
							runData.EndingRoomName = nil
						end
						-- #endregion
						if runData.EndingRoomName == nil and runData.VictoryMessage ~= nil then
							local endingRoomName = string.match(runData.VictoryMessage, "#(.-)$")
							if endingRoomName ~= nil and endingRoomName ~= "" then
								-- #region Fix BackupCauseOfDeath not being set for boss and miniboss room deaths in older runs
								if game.RoomData[endingRoomName] ~= nil and game.RoomData[endingRoomName].BackupCauseOfDeath then
									runData.KilledByName = game.RoomData[endingRoomName].BackupCauseOfDeath
								end
								-- #endregion
								-- #region Fix double-encoding (e.g. #D_Boss01#) after some bad patching in earlier versions
								if string.find(endingRoomName, "#") then
									endingRoomName = string.match(endingRoomName, "^(.-)#$")
									local originalVictoryMessage = string.sub(runData.VictoryMessage, 1,
										string.find(runData.VictoryMessage, "#") - 1)
									runData.VictoryMessage = originalVictoryMessage .. "#" .. endingRoomName
								end
								-- #endregion
							end
						end
					end
				end
			end
			-- #endregion

			-- #region Misc GameState
			-- #region Initialize GameState variables
			game.GameState.ModsNikkelMHadesBiomesCompletedRunsCache = game.GameState.ModsNikkelMHadesBiomesCompletedRunsCache or
					0
			game.GameState.ModsNikkelMHadesBiomesClearedRunsCache = game.GameState.ModsNikkelMHadesBiomesClearedRunsCache or 0
			game.GameState.ModsNikkelMHadesBiomesHighestShrinePointClearModdedRunCache = game.GameState
					.ModsNikkelMHadesBiomesHighestShrinePointClearModdedRunCache or 0
			game.GameState.ModsNikkelMHadesBiomesFastestModdedRunClearTimeCache = game.GameState
					.ModsNikkelMHadesBiomesFastestModdedRunClearTimeCache or 999999
			game.GameState.ModsNikkelMHadesBiomesCodexEntriesUnlockedCache = game.GameState
					.ModsNikkelMHadesBiomesCodexEntriesUnlockedCache or 0
			-- #endregion

			-- #region Patch GiftTextLineSets
			-- If ThanatosGift04 has already been completed, move it to ThanatosGift04_B, since that is now the only one still available
			if game.GameState.TextLinesRecord["ThanatosGift04"] ~= nil then
				game.GameState.TextLinesRecord["ThanatosGift04"] = nil
				game.GameState.TextLinesRecord["ThanatosGift04_B"] = true
			end
			-- #endregion
			-- #endregion

			-- #region Retroactively award additional Nightmare for modded testaments that were completed before the rewards were increased
			if not game.GameState.ModsNikkelMHadesBiomesPatchedTestamentsIncreasedRewards then
				-- Not setting the GameState variable anymore as this won't be called after revision 1 anymore
				mod.PatchTestamentIncreasedRewards()
			end
			-- In case it was set before the revision system was introduced
			game.GameState.ModsNikkelMHadesBiomesPatchedTestamentsIncreasedRewards = nil
			-- #endregion

			-- #region Patch missing Codex unlocks in CodexStatus
			for entryName, _ in pairs(game.CodexData[mod.CodexChapterName].Entries) do
				game.CheckCodexUnlock(mod.CodexChapterName, entryName)
			end
			-- #endregion

			-- #region CurrentRun
			if game.CurrentRun ~= nil then
				-- #region If in the Hub and the current run is modded
				if game.CurrentHubRoom ~= nil and game.Contains(mod.ModdedRoomNamesWithOldElysium, game.CurrentRun.CurrentRoom.Name) then
					-- Save the actual ending room for when we call EndRun() when starting the next run, so we can still access it there
					game.CurrentRun.ModsNikkelMHadesBiomesActualCurrentRoomName = game.CurrentRun.CurrentRoom.Name
					-- To prevent an error after uninstalling the mod, due to the room name being unknown
					game.CurrentRun.CurrentRoom.Name = "BaseRoom"
				end
				-- #endregion
			end
			-- #endregion
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 3 then
			game.GameState.ModsNikkelMHadesBiomes_ClearedWithShrineUpgrades = game.GameState
					.ModsNikkelMHadesBiomes_ClearedWithShrineUpgrades or {}
			game.GameState.ModsNikkelMHadesBiomes_ClearedFullRunWithKeepsakes = game.GameState
					.ModsNikkelMHadesBiomes_ClearedFullRunWithKeepsakes or {}
			-- To track some custom misc flag, e.g. for certain Quest progress
			game.GameState.ModsNikkelMHadesBiomesCustomFlags = game.GameState.ModsNikkelMHadesBiomesCustomFlags or {}
			-- Ensure LordHadesDefeated01 is true in case it was skipped before due to the Extreme Measure conversation having played instead
			if game.GameState.TextLinesRecord["LordHadesExtremeMeasuresDefeat01"] == true and game.GameState.TextLinesRecord["PersephoneFirstMeeting"] == true and game.GameState.TextLinesRecord["LordHadesDefeated01"] == nil then
				game.GameState.TextLinesRecord["LordHadesDefeated01"] = true
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 4 then
			-- Patch GiftPresentation to rename SharedKeepsakePort keepsake entries after they were renamed
			game.GameState.GiftPresentation = game.GameState.GiftPresentation or {}
			if game.GameState.GiftPresentation.SisyphusVanillaKeepsake then
				game.GameState.GiftPresentation[mod.SharedKeepsakePortSisyphusKeepsakeTrait] = true
				game.GameState.GiftPresentation.SisyphusVanillaKeepsake = nil
			end
			if game.GameState.GiftPresentation.ShieldBossKeepsake then
				game.GameState.GiftPresentation[mod.SharedKeepsakePortEurydiceKeepsakeTrait] = true
				game.GameState.GiftPresentation.ShieldBossKeepsake = nil
			end
			if game.GameState.GiftPresentation.ShieldAfterHitKeepsake then
				game.GameState.GiftPresentation[mod.SharedKeepsakePortPatroclusKeepsakeTrait] = true
				game.GameState.GiftPresentation.ShieldAfterHitKeepsake = nil
			end
			if game.GameState.GiftPresentation.PerfectClearDamageBonusKeepsake then
				game.GameState.GiftPresentation[mod.SharedKeepsakePortThanatosKeepsakeTrait] = true
				game.GameState.GiftPresentation.PerfectClearDamageBonusKeepsake = nil
			end

			-- New GameState variables for randomized bounty streaks
			game.GameState.ModsNikkelMHadesBiomes_RandomBountyClearStreak = game.GameState
					.ModsNikkelMHadesBiomes_RandomBountyClearStreak or 0
			game.GameState.ModsNikkelMHadesBiomes_RandomBountyHighestClearStreak = game.GameState
					.ModsNikkelMHadesBiomes_RandomBountyHighestClearStreak or 0
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 5 then
			-- Before, CompletedRunsCache was only increased when EndRun() was called, which is only after leaving the crossroads to the next run
			-- Using this here to make sure we don't get the count out of sync in case the player is in the Crossroads now after completing a modded run after this was moved
			if game.CurrentHubRoom ~= nil and game.CurrentRun.ModsNikkelMHadesBiomesIsModdedRun then
				game.GameState.ModsNikkelMHadesBiomesCompletedRunsCache = game.GameState
						.ModsNikkelMHadesBiomesCompletedRunsCache + 1
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 6 then
			game.GameState.ModsNikkelMHadesBiomesLastPlayedOrpheusTrack = game.GameState
					.ModsNikkelMHadesBiomesLastPlayedOrpheusTrack or nil
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 7 then
			-- The alternate textline has been reintroduced, but if the original was seen before, we need to add it to the TextLineRecord to not break Gift track logic
			if game.GameState.TextLinesRecord["ThanatosGift04_B"] ~= nil then
				game.GameState.TextLinesRecord["ThanatosGift04"] = true
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 8 then
			-- Additional fix for the Thanatos gift alternates above
			if game.GameState.TextLinesRecord["ThanatosGift04_B"] ~= nil and not game.Contains(game.GameState.GiftTextLinesOrderRecord["NPC_Thanatos_01"] or {}, "ThanatosGift04_B") then
				for index, entry in ipairs(game.GameState.GiftTextLinesOrderRecord["NPC_Thanatos_01"]) do
					if entry == "ThanatosGift04" then
						table.insert(game.GameState.GiftTextLinesOrderRecord["NPC_Thanatos_01"], index, "ThanatosGift04_B")
						break
					end
				end
			elseif game.GameState.TextLinesRecord["ThanatosGift04"] ~= nil and not game.Contains(game.GameState.GiftTextLinesOrderRecord["NPC_Thanatos_01"] or {}, "ThanatosGift04") then
				for index, entry in ipairs(game.GameState.GiftTextLinesOrderRecord["NPC_Thanatos_01"]) do
					if entry == "ThanatosGift04_B" then
						table.insert(game.GameState.GiftTextLinesOrderRecord["NPC_Thanatos_01"], index, "ThanatosGift04")
						break
					end
				end
			end

			if game.GameState.TextLinesRecord["OrpheusGift04_B"] ~= nil and not game.Contains(game.GameState.GiftTextLinesOrderRecord["NPC_Orpheus_01"] or {}, "OrpheusGift04_B") then
				for index, entry in ipairs(game.GameState.GiftTextLinesOrderRecord["NPC_Orpheus_01"]) do
					if entry == "OrpheusGift04" then
						table.insert(game.GameState.GiftTextLinesOrderRecord["NPC_Orpheus_01"], index, "OrpheusGift04_B")
						break
					end
				end
			elseif game.GameState.TextLinesRecord["OrpheusGift04"] ~= nil and not game.Contains(game.GameState.GiftTextLinesOrderRecord["NPC_Orpheus_01"] or {}, "OrpheusGift04") then
				for index, entry in ipairs(game.GameState.GiftTextLinesOrderRecord["NPC_Orpheus_01"]) do
					if entry == "OrpheusGift04_B" then
						table.insert(game.GameState.GiftTextLinesOrderRecord["NPC_Orpheus_01"], index, "OrpheusGift04")
						break
					end
				end
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 9 then
			-- Decode VictoryMessage encoding - base game ShowRunHistory now nil-checks RoomData[EndingRoomName], so we no longer need to hide EndingRoomName inside VictoryMessage for uninstall safety
			if not game.IsEmpty(game.GameState.RunHistory) then
				for _, runData in pairs(game.GameState.RunHistory) do
					if mod.WasModdedRun(runData) and runData.EndingRoomName == nil and runData.VictoryMessage ~= nil then
						local separatorIndex = string.find(runData.VictoryMessage, "#")
						if separatorIndex ~= nil then
							runData.EndingRoomName = string.sub(runData.VictoryMessage, separatorIndex + 1)
							local originalVictoryMessage = string.sub(runData.VictoryMessage, 1, separatorIndex - 1)
							if originalVictoryMessage == "" then
								runData.VictoryMessage = nil
							else
								runData.VictoryMessage = originalVictoryMessage
							end
						end
					end
				end
			end
			-- Also decode CurrentRun if it was encoded by a previous version while in the hub
			if game.CurrentRun ~= nil and game.CurrentRun.ModsNikkelMHadesBiomesIsModdedRun
					and game.CurrentRun.EndingRoomName == nil and game.CurrentRun.VictoryMessage ~= nil then
				local separatorIndex = string.find(game.CurrentRun.VictoryMessage, "#")
				if separatorIndex ~= nil then
					game.CurrentRun.EndingRoomName = string.sub(game.CurrentRun.VictoryMessage, separatorIndex + 1)
					local originalVictoryMessage = string.sub(game.CurrentRun.VictoryMessage, 1, separatorIndex - 1)
					if originalVictoryMessage == "" then
						game.CurrentRun.VictoryMessage = nil
					else
						game.CurrentRun.VictoryMessage = originalVictoryMessage
					end
				end
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 10 then
			-- Port over the fix for the game crashing if the GameStats were last sorted to a modded category, then the mod was uninstalled
			-- Already fixed for everyone using the screen, but still broken for those that used it a while ago and never re-opened it before uninstalling
			if game.GameState.RunHistoryGameStatsSortMode ~= nil and game.GameState.RunHistoryGameStatsSortMode > 6 then
				game.GameState.RunHistoryGameStatsSortMode = 1
			end
		end

		-- Migrate Quest flags to CustomFlags table
		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 11 then
			game.GameState.ModsNikkelMHadesBiomesCustomFlags.ModsNikkelMHadesBiomes_DreamDiveDefeatedCharonAndZagreus = game
					.GameState.ModsNikkelMHadesBiomes_DreamDiveDefeatedCharonAndZagreus
			game.GameState.ModsNikkelMHadesBiomes_DreamDiveDefeatedCharonAndZagreus = nil

			game.GameState.ModsNikkelMHadesBiomesCustomFlags.ModsNikkelMHadesBiomes_DreamDiveDefeatedEMChronosTyphonHades =
					game.GameState.ModsNikkelMHadesBiomes_DreamDiveDefeatedEMChronosTyphonHades
			game.GameState.ModsNikkelMHadesBiomes_DreamDiveDefeatedEMChronosTyphonHades = nil
		end

		-- Add flashback dialogues from H1 to the TextLinesRecord to easily unblock dialogues
		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 12 then
			game.GameState.TextLinesRecord["Flashback_Mother_01"] = true
			game.GameState.TextLinesRecord["Flashback_DayNightJob_01"] = true
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 13 then
			-- Player got the alternate Meg dialogue, but the mod incorrectly recorded the normal choice variants
			if game.GameState.TextLinesRecord["BecameCloseWithMegaera01_B"] then
				if game.GameState.TextLinesRecord["BecameCloseWithMegaera01Meg_BackOff"] then
					game.GameState.TextLinesRecord["BecameCloseWithMegaera01_BMeg_BackOff"] = true
					game.GameState.TextLinesRecord["BecameCloseWithMegaera01Meg_BackOff"] = nil
				end
				if game.GameState.TextLinesRecord["BecameCloseWithMegaera01Meg_GoToHer"] then
					game.GameState.TextLinesRecord["BecameCloseWithMegaera01_BMeg_GoToHer"] = true
					game.GameState.TextLinesRecord["BecameCloseWithMegaera01Meg_GoToHer"] = nil
				end
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 14 then
			game.GameState.ModsNikkelMHadesBiomesCustomCounters = game.GameState.ModsNikkelMHadesBiomesCustomCounters or {}
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 15 then
			game.GameState.AssistUnlocks = game.GameState.AssistUnlocks or {}
			for assistTraitName, giftTextLine in pairs({
				FuryAssistTrait = "MegaeraGift07",
				ThanatosAssistTrait = "ThanatosGift07_A",
				SisyphusAssistTrait = "SisyphusGift07_A",
				SkellyAssistTrait = "SkellyGift07",
				DusaAssistTrait = "DusaGift07",
				AchillesPatroclusAssistTrait = "AchillesGift07_A",
			}) do
				if game.GameState.TextLinesRecord[giftTextLine] and not game.GameState.GiftPresentation[assistTraitName] then
					game.GameState.GiftPresentation[assistTraitName] = true
					game.GameState.NewKeepsakeItem[assistTraitName] = true
				end
			end
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 16 then
			-- The peaceful tenth clear was recorded as a failure because it skipped the run-clear screen
			-- This emulates RecordRunCleared() which we can't directly call as it uses CurrentRun directly
			local patchedClears = 0
			local function patchPeacefulEndingRun(runData)
				if runData == nil or runData.Cleared then
					return
				end

				runData.Cleared = true
				runData.RunResult = game.RunResultData.ModsNikkelMHadesBiomesUnderworldSuccess
				runData.EndingRoomName = "D_Boss01"
				runData.KilledByName = nil
				patchedClears = patchedClears + 1

				local biomeName = "Styx"
				game.GameState.ClearedWithWeapons[biomeName] = game.GameState.ClearedWithWeapons[biomeName] or {}
				for weaponName in pairs(runData.WeaponsCache or {}) do
					game.GameState.ClearedWithWeapons[weaponName] = true
					game.GameState.ClearedWithWeapons[biomeName][weaponName] = true
				end

				for traitName in pairs(runData.TraitCache or {}) do
					local traitData = game.TraitData[traitName]
					if traitData ~= nil and traitData.Slot == "Aspect" then
						local actualTraitName = game.GetKey(game.ScreenData.GameStats.WeaponBaseAspectMapping, traitName) or
								traitName
						game.GameState.ClearedWithAspects[actualTraitName] = true
					end

					game.GameState.LifetimeTraitStats[traitName] = game.GameState.LifetimeTraitStats[traitName] or {}
					local traitStats = game.GameState.LifetimeTraitStats[traitName]
					traitStats.ModsNikkelMHadesBiomesClearCount = (traitStats.ModsNikkelMHadesBiomesClearCount or 0) + 1
					traitStats.ClearCount = (traitStats.ClearCount or 0) + 1
					traitStats.ModsNikkelMHadesBiomesFastestTime = math.min(traitStats.ModsNikkelMHadesBiomesFastestTime or 999999,
						runData.GameplayTime or 999999)
					traitStats.ModsNikkelMHadesBiomesHighestShrinePoints = math.max(
						traitStats.ModsNikkelMHadesBiomesHighestShrinePoints or 0, runData.ShrinePointsCache or 0)
				end

				for familiarName, familiarData in pairs(game.FamiliarData) do
					for _, traitName in ipairs(familiarData.TraitNames or {}) do
						if runData.TraitCache ~= nil and runData.TraitCache[traitName] then
							game.GameState.ClearedWithFamiliars[familiarName] = true
							break
						end
					end
				end

				if runData.ActiveBounty == nil and #(runData.KeepsakeCache or {}) == 1 then
					local keepsakeName = runData.KeepsakeCache[1]
					game.GameState.ClearedFullRunWithKeepsakes[keepsakeName] = true
					game.GameState.ModsNikkelMHadesBiomes_ClearedFullRunWithKeepsakes[keepsakeName] = true
				end

				game.GameState.ModsNikkelMHadesBiomes_ClearedWithShrineUpgrades[biomeName] = game.GameState
						.ModsNikkelMHadesBiomes_ClearedWithShrineUpgrades[biomeName] or {}
				for shrineUpgradeName, shrineUpgradeLevel in pairs(runData.ShrineUpgradesCache or {}) do
					local recordedLevel = game.GameState.ModsNikkelMHadesBiomes_ClearedWithShrineUpgrades[biomeName]
							[shrineUpgradeName] or 0
					if shrineUpgradeLevel > recordedLevel then
						game.GameState.ModsNikkelMHadesBiomes_ClearedWithShrineUpgrades[biomeName][shrineUpgradeName] =
								shrineUpgradeLevel
					end
				end

				if (runData.ShrinePointsCache or 0) > game.GameState.ModsNikkelMHadesBiomesHighestShrinePointClearModdedRunCache then
					game.GameState.ModsNikkelMHadesBiomesHighestShrinePointClearModdedRunCache = runData.ShrinePointsCache
				end
				if (runData.GameplayTime or 999999) < game.GameState.ModsNikkelMHadesBiomesFastestModdedRunClearTimeCache then
					game.GameState.ModsNikkelMHadesBiomesFastestModdedRunClearTimeCache = runData.GameplayTime
					runData.NewRecordClearTime = true
				end
			end

			local peacefulEndingRun = nil
			for runIndex = #game.GameState.RunHistory, 1, -1 do
				local runData = game.GameState.RunHistory[runIndex]
				if runData.TextLinesRecord ~= nil and runData.TextLinesRecord.Ending01 then
					peacefulEndingRun = runData
					break
				end
			end
			if peacefulEndingRun == nil and game.CurrentRun ~= nil and game.CurrentRun.TextLinesRecord ~= nil and game.CurrentRun.TextLinesRecord.Ending01 then
				peacefulEndingRun = game.CurrentRun
			end
			patchPeacefulEndingRun(peacefulEndingRun)

			game.GameState.ClearedRunsCache = game.GameState.ClearedRunsCache + patchedClears
			game.GameState.ModsNikkelMHadesBiomesClearedRunsCache = game.GameState.ModsNikkelMHadesBiomesClearedRunsCache +
					patchedClears
		end

		-- Must run before revision 17 backfills AthenaFirstPickUp for dialogue requirements
		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 18 and game.GameState.TextLinesRecord["AthenaFirstPickUp"] then
			game.GameState.TextLinesRecord["ModsNikkelMHadesBiomes_AthenaFirstMeeting01"] = true
		end

		if game.GameState.ModsNikkelMHadesBiomesPatchRevision < 17 then
			-- Record the H1 version of the dialogue to unblock other God dialogues since Athena is in-person only and may not always show
			-- The actual dialogue is renamed and still plays when first meeting her
			game.GameState.TextLinesRecord["AthenaFirstPickUp"] = true
		end

		-- IMPORTANT: This must be incremented every time this function is changed
		game.GameState.ModsNikkelMHadesBiomesPatchRevision = 18
	end

	return base()
end)

function mod.PatchTestamentIncreasedRewards()
	local owedNightmare = 0
	for bountyName, _ in pairs(game.GameState.ShrineBountiesCompleted) do
		local bountyData = game.BountyData[bountyName]
		if game.Contains(mod.ModdedShrineBountyNames, bountyName) then
			-- Minus one since we already awarded one Nightmare when the testament was originally completed
			-- This will add 0 Nightmare for normal bounties, and 1/2 Nightmare for those rewarding 2/3 Nightmare on the higher heats
			owedNightmare = owedNightmare + bountyData.LootOptions[1].Overrides.AddResources.WeaponPointsRare - 1
		end
	end

	game.AddResource("WeaponPointsRare", owedNightmare, "Patch",
		{ Silent = true, SkipVoiceLines = true, SkipInventoryObjective = true })
end
