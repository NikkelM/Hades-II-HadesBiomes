-- Adds RoomData for Asphodel from Hades to Hades II
local roomReplacements = {
	-- GENERIC
	BaseAsphodel = {
		SecretDoorRequirements = {
			{
				Path = { "CurrentRun", "CurrentRoom", "Name" },
				IsNone = {
					"A_PreBoss01", "A_Boss01", "A_Boss02", "A_Boss03", "A_Shop01", "A_PostBoss01",
					"X_PreBoss01", "X_Boss01", "X_Boss02", "X_Shop01", "X_PostBoss01",
					"Y_PreBoss01", "Y_Boss01", "Y_Shop01", "Y_PostBoss01",
				},
			},
			{
				Path = { "CurrentRun", "CurrentRoom", "RoomSetName" },
				IsNone = { "Styx", "Challenge", "Surface" },
			},
			NamedRequirements = { "ChaosUnlocked", "NoRecentChaosEncounter" },
		},
		-- The Asphodel teleport in Hades II - we don't want it in Zagreus' Journey
		AnomalyDoorChance = 0.0,
		RoomSetName = "Asphodel",

		TimeChallengeSwitchRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockInfernalTrovesIncantation" },
			},
		},
		PerfectClearSwitchRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockMoonMonumentsIncantation" },
			},
		},
		EliteSwitchRequirements = {
			NamedRequirements = { "TalentLegal", },
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockMoonMonumentsIncantation" },
			},
		},
		WellShopRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockInRunWellShopsIncantation" },
			},
			RequiredMinCompletedRuns = 1,
			RequiredMinRoomsSinceWellShop = 3,
			RequiredMinBiomeDepth = 4,
		},
		SellShopRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockInRunSellShopsIncantation" },
			},
			RequiredMinCompletedRuns = 1,
			RequiredUpgradeableGodTraits = 3,
			RequiredMinRoomsSinceSellTraitShop = 2,
		},
		ShrinePointDoorRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockShrinePointGatesIncantation" },
			},
			{
				PathTrue = { "GameState", "ScreensViewed", "Shrine" },
			},
			RequiredMinRoomsSinceShrinePointDoor = 8,
			NamedRequirementsFalse = { "StandardPackageBountyActive" },
		},

		HasHarvestPoint = true,
		HasShovelPoint = true,
		HasPickaxePoint = true,
		HasExorcismPoint = true,
		HasFishingPoint = true,

		HarvestPointRequirements = {
			{
				SumPrevRooms = 3,
				Path = { "NumHarvestPoints" },
				Comparison = "<=",
				Value = 0,
			},
			OrRequirements = {
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_PlantAsphodel" },
						Comparison = "<",
						Value = 13,
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.5,
				},
			},
		},
		ShovelPointRequirements = {
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesCompletedRunsCache" },
				Comparison = ">=",
				Value = 1,
			},
			{
				PathTrue = { "GameState", "WorldUpgradesAdded", "WorldUpgradeToolsShop" },
			},
			{
				Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_SeedTartarus" },
				Comparison = ">=",
				Value = 3,
			},
			{
				SumPrevRooms = 4,
				Path = { "NumShovelPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumPickaxePoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumExorcismPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumFishingPoints" },
				Comparison = "<=",
				Value = 0,
			},
			OrRequirements = {
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_SeedAsphodel" },
						Comparison = "<",
						Value = 12,
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.5,
					{
						SumPrevRooms = 2,
						Path = { "NumPickaxePoints" },
						Comparison = "<=",
						Value = 0,
					},
				},
			},
		},
		PickaxePointRequirements = {
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesCompletedRunsCache" },
				Comparison = ">=",
				Value = 1,
			},
			{
				Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_OreTartarus" },
				Comparison = ">=",
				Value = 6,
			},
			{
				SumPrevRooms = 4,
				Path = { "NumPickaxePoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumShovelPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumExorcismPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumFishingPoints" },
				Comparison = "<=",
				Value = 0,
			},
			OrRequirements = {
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_OreAsphodel" },
						Comparison = "<",
						Value = 14,
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.4,
					{
						SumPrevRooms = 2,
						Path = { "NumShovelPoints" },
						Comparison = "<=",
						Value = 0,
					},
				},
			},
		},
		ExorcismPointRequirements = {
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesCompletedRunsCache" },
				Comparison = ">=",
				Value = 2,
			},
			{
				Path = { "CurrentRun", "BiomeDepthCache" },
				Comparison = ">=",
				Value = 2,
			},
			{
				Path = { "GameState", "ExorcisedNames", "3dGhostIdle" },
				Comparison = ">=",
				Value = 2,
			},
			{
				SumPrevRooms = 6,
				Path = { "NumExorcismPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumShovelPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumPickaxePoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumFishingPoints" },
				Comparison = "<=",
				Value = 0,
			},
			OrRequirements = {
				-- collection
				{
					OrRequirements = {
						{
							{
								Path = { "GameState", "LifetimeResourcesGained", "MemPointsCommon" },
								Comparison = "<=",
								Value = 1500,
							},
						},
						{
							{
								Path = { "GameState", "ExorcisedNames", "AsphodelGhostIdle" },
								Comparison = "<",
								Value = 2,
							},
						},
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.5,
					{
						SumPrevRooms = 2,
						Path = { "NumFishingPoints" },
						Comparison = "<=",
						Value = 0,
					},
				},
			},
		},
		FishingPointRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgradesAdded", "WorldUpgradeToolsShop" },
			},
			{
				SumPrevRooms = 5,
				Path = { "NumFishingPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumShovelPoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumPickaxePoints" },
				Comparison = "<=",
				Value = 0,
			},
			{
				SumPrevRooms = 1,
				Path = { "NumExorcismPoints" },
				Comparison = "<=",
				Value = 0,
			},

			OrRequirements = {
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", },
						NotHasAll = { "Fish_Asphodel_Common_01", "Fish_Asphodel_Rare_01", "Fish_Asphodel_Legendary_01" },
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.5,
					{
						SumPrevRooms = 2,
						Path = { "NumExorcismPoints" },
						Comparison = "<=",
						Value = 0,
					},
				},
			},
		},

		ThreadedEvents = {
			{
				FunctionName = "DisplayInfoBanner",
				Args = game.RoomEventData.BountyInfoBannerArgs,
				GameStateRequirements = {
					NamedRequirements = { "ShouldShowBountyInfoBanner" },
				},
			},
			{
				FunctionName = "DisplayBiomeLocationBanner",
				Args = { DreamText = "ModsNikkelMHadesBiomesLocation_Hades_Asphodel_DreamBanner", Delay = 0.45, Duration = 2.0 },
				GameStateRequirements = {
					NamedRequirements = { "ShouldShowDreamInfoBanner" },
				},
			},
		},
		PostCombatReloadThreadedEvents = {
			{
				FunctionName = "DisplayInfoBanner",
				Args = game.RoomEventData.BountyInfoBannerArgs,
				GameStateRequirements = {
					NamedRequirements = { "ShouldShowBountyInfoBanner" },
				},
			},
			{
				FunctionName = "DisplayBiomeLocationBanner",
				Args = { DreamText = "ModsNikkelMHadesBiomesLocation_Hades_Asphodel_DreamBanner", Delay = 0.45, Duration = 2.0 },
				GameStateRequirements = {
					NamedRequirements = { "ShouldShowDreamInfoBanner" },
				},
			},
		},

		CombatOverMusicEvents = mod.CombatOverMusicEvents.Generic,
	},
	X_Intro = {
		ThreadedEvents = {
			{
				FunctionName = _PLUGIN.guid .. "." .. "DisplayLocationText",
				GameStateRequirements = {
					NamedRequirementsFalse = { "ShouldShowBountyInfoBanner" },
				},
				Args = {
					Text = "Location_Asphodel",
					DreamText = "ModsNikkelMHadesBiomesLocation_Hades_Asphodel_DreamBanner",
					AnimationName = "ModsNikkelMHadesBiomesInfoBannerAsphodelIn",
					AnimationOutName = "ModsNikkelMHadesBiomesInfoBannerAsphodelOut",
				},
			},
			{
				FunctionName = "DisplayInfoBanner",
				GameStateRequirements = {
					NamedRequirements = { "ShouldShowBountyInfoBanner" },
				},
				Args = game.RoomEventData.BountyInfoBannerArgs,
			},
			{
				FunctionName = _PLUGIN.guid .. "." .. "CheckLocationUnlock",
				Args = {
					Biome = "Asphodel"
				},
			},
			{
				FunctionName = "CheckObjectiveSetSource",
				Args = { ObjectiveSetName = "BountyAdvancedTooltip" },
			},
		},

		EnterVoiceLines = {
			-- Chaos Trial/Bounty
			{ GlobalVoiceLines = "StartPackagedBountyRunVoiceLines" },
			-- TODO: Normal Melinoe voicelines
		},
		-- For Achilles
		ExitVoiceLines = {
			ObjectType = "ModsNikkelMHadesBiomes_NPC_Achilles_01",
			{
				ChanceToPlay = 0.5,
				RandomRemaining = true,
				BreakIfPlayed = true,
				PreLineAnim = "AchillesIdleGreeting",
				Cooldowns = {
					{ Name = "AchillesAnyQuipSpeech", Time = 12 },
				},
				-- Be well.
				{ Cue = "/VO/Modsnikkelmhadesbiomesachilles_0060", RequiredFalsePlayedThisRoom = { "/VO/Modsnikkelmhadesbiomesachilles_0060" } },
				-- Be strong.
				{ Cue = "/VO/Modsnikkelmhadesbiomesachilles_0061", RequiredFalsePlayedThisRoom = { "/VO/Modsnikkelmhadesbiomesachilles_0061" } },
				-- Keep at it.
				{ Cue = "/VO/Modsnikkelmhadesbiomesachilles_0373", RequiredFalsePlayedThisRoom = { "/VO/Modsnikkelmhadesbiomesachilles_0373" } },
				-- Just watch yourself.
				{ Cue = "/VO/Modsnikkelmhadesbiomesachilles_0369", RequiredFalsePlayedThisRoom = { "/VO/Modsnikkelmhadesbiomesachilles_0369" } },
			},
		},
	},

	X_Reprieve01 = {
		GameStateRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockAsphodelReprieveIncantation" },
			},
			{
				Path = { "CurrentRun", "BiomeDepthCache" },
				Comparison = ">=",
				Value = 4,
			},
		},
	},

	-- SHOPS
	X_Shop01 = {
		StoreDuplicateItemId = 515385,
		Binks = mod.NilValue,
	},
	X_PreBoss01 = {
		StoreDuplicateItemId = 547715,
		Binks = mod.NilValue,
	},

	X_Boss01 = {
		EnterGlobalVoiceLines = "ModsNikkelMHadesBiomesEnteredHydraChamberVoiceLines",
	},
	X_Boss02 = {
		EnterGlobalVoiceLines = "ModsNikkelMHadesBiomesEnteredHydraChamberVoiceLines",
	},
	X_PostBoss01 = {
		EnterVoiceLines = {
			Cooldowns = {
				{ Name = "MelinoeAnyQuipSpeech" },
			},
			{
				PreLineWait = 2,
				RandomRemaining = true,
				BreakIfPlayed = true,
				SuccessiveChanceToPlay = 0.5,

				{ Cue = "/VO/MelinoeField_2624", Text = "A magnificent beast, but a threat..." },
				{ Cue = "/VO/MelinoeField_1102", Text = "Think I can finally go...", },
				{ Cue = "/VO/MelinoeField_3011", Text = "Foul creature..." },
				{ Cue = "/VO/MelinoeField_1104", Text = "I can get out now..." },
				{ Cue = "/VO/Melinoe_1000",      Text = "Done." },
				{ Cue = "/VO/MelinoeField_1338", Text = "One step closer..." },
				{ Cue = "/VO/MelinoeField_1339", Text = "Little by little..." },
			},
		},
	},
}

local roomModifications = {
	-- GENERIC
	BaseAsphodel = {
		-- These are loaded in LoadCurrentRoomResources, which is called OnAnyLoad
		LoadModdedAudioBanks = { "EnemiesModsNikkelMHadesBiomes", "SoundsModsNikkelMHadesBiomes", "ModsNikkelMHadesBiomesMusicModded", "ModsNikkelMHadesBiomesMusicAsphodelModded", "ModsNikkelMHadesBiomesAmbienceModded", },
		LoadModdedPackages = { "BiomeB" },

		NarrativeContextArt = "ModsNikkelMHadesBiomes_DialogueBackground_Asphodel",

		Ambience = "/Leftovers/Object Ambiences/LavaAmbience_MatchSiteB",
		ReverbValue = 1.0,
		-- Always play Bass
		MusicActiveStems = { "Bass" },

		SaveProfileLocationText = "ModsNikkelMHadesBiomesLocation_Hades_Asphodel",
		DreamSaveProfileLocationText = "ModsNikkelMHadesBiomesLocation_Hades_Asphodel_Dream",
		DreamLocationText = "ModsNikkelMHadesBiomesLocation_Hades_Asphodel_DreamBanner",
		DreamResultText = "ModsNikkelMHadesBiomesRunHistoryScreenResult_Asphodel_Dream",

		TimeChallengeEncounterOptions = { "TimeChallengeAsphodel" },
		PerfectClearEncounterOptions = { "PerfectClearChallengeAsphodel" },
		EliteChallengeEncounterOptions = { "EliteChallengeAsphodel" },

		LocationAnimName = "ModsNikkelMHadesBiomesInfoBannerAsphodelIn",
		LocationAnimOutName = "ModsNikkelMHadesBiomesInfoBannerAsphodelOut",

		EntranceFunctionName = _PLUGIN.guid .. "." .. "AsphodelEnterRoomPresentation",

		-- /Music/CharonShopTheme
		ShopSecretMusic = "{4c02268d-911d-481a-bd46-0b789bef4997}",

		-- From 0.4
		TargetMetaRewardsRatio = 0.3,
	},

	-- OPENING ROOMS
	X_Intro = {
		LoadModdedVoiceBanks = { "Modsnikkelmhadesbiomesachilles", "Modsnikkelmhadesbiomeszagreushome" },
		InheritFrom = { "BaseAsphodel", "BiomeStartRoom", },
		Starting = true,
		BlockRunProgressUI = true,
		StartUnthreadedEvents = {
			{ FunctionName = "EndBiomeRecords", },
			{ FunctionName = "EndAllBiomeStates" },
			{
				FunctionName = "ActivatePrePlaced",
				Args = {
					FractionMin = 1.0,
					FractionMax = 1.0,
					LegalTypes = { "ModsNikkelMHadesBiomes_NPC_Achilles_01" },
				},
			},
			{ FunctionName = "CheckConversations" },
		},

		-- For Dream Dives
		NoReward = mod.NilValue,
		ForcedRewardStore = "RunProgress",
		IneligibleRewards = game.RewardSets.OpeningRoomBans,
		-- The terrain tile itself
		SpawnRewardOnId = 554486,
		DisableRewardMagnetisim = true,
		RewardGameStateRequirements = {
			{
				PathTrue = { "CurrentRun", "IsDreamRun" },
			},
			{
				Path = { "CurrentRun", "EnteredBiomes" },
				Comparison = "==",
				Value = 0,
			},
		},
		ModsNikkelMHadesBiomes_DreamRunHeroEndPoint = 50060,

		HarvestPointChances = { 0.02, },
		ShovelPointChance = 0.02,
		PickaxePointChance = 0.02,
		ExorcismPointChance = 0.02,
		FishingPointChance = 0.02,
	},

	-- SHOPS
	X_Shop01 = {
		LoadModdedVoiceBanks = { "Modsnikkelmhadesbiomescharon" },
		StoreDataName = "WorldShop",
		StartUnthreadedEvents = game.EncounterSets.ShopRoomEvents,
		FamiliarsPreferSpawnPointMovement = true,
		FrogFamiliarMaxLeapDistance = 800,

		ShovelPointChance = 0.35,
		PickaxePointChance = 0.35,
		ExorcismPointChance = 0.25,
		FishingPointChance = 0.25,

		-- Charon's Sack of Gold
		ForbiddenShopItemRequirements = {
			NamedRequirementsFalse = { "StandardPackageBountyActive" },
			{
				PathFalse = { "CurrentRun", "ForbiddenShopItemOffered" },
			},
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesClearedRunsCache" },
				Comparison = ">=",
				Value = 1,
			},
		},
		ForbiddenShopItemSpawnChance = 0.22,
		DistanceTriggers = {
			[2] = {
				TriggerObjectType = "ForbiddenShopItem",
				WithinDistance = 800,
				VoiceLines = {
					Queue = "Always",
					PlayOnce = true,
					PlayOnceContext = "ModsNikkelMHadesBiomes_ForbiddenShopItemApproach",
					UsePlayerSource = true,
					{ Cue = "/VO/Melinoe_0827", Text = "Something there.", },
					{ Cue = "/VO/Melinoe_2154", Text = "Gold coins...",    PreLineWait = 0.4, },
					{ Cue = "/VO/Melinoe_1219", Text = "May I?",           PreLineWait = 0.4, },
				},
			},
		},
	},
	X_PreBoss01 = {
		SkipLastKillPresentation = true,
		StartUnthreadedEvents = game.EncounterSets.ShopRoomEvents,
		IneligibleRewards = { "Devotion", "RoomMoneyDrop", },
		RewardPreviewIcon = "RoomRewardSubIcon_PreBoss",
		FamiliarsPreferSpawnPointMovement = true,
		FrogFamiliarMaxLeapDistance = 800,
		-- Deciding which room to create, depending on EM level
		ShrineMetaUpgradeName = mod.NilValue,
		LinkedRoomByPactLevel = mod.NilValue,
		LinkedRooms = { "X_Boss01", "X_Boss02" },

		-- Disable all music if it's a free reward room (no Charon/Shop)
		IgnoreStemMixer = true,
		MusicMutedStems = { "Drums", "Bass", "Guitar", },

		ZagContractRewardDestinationId = 776332,
		AutocompleteSurfaceShopDelivery = true,

		ShovelPointChance = 0.35,
		PickaxePointChance = 0.35,
		ExorcismPointChance = 0.25,
		FishingPointChance = 0.25,
	},

	-- MINIBOSSES
	X_MiniBoss01 = {
		RewardPreviewIcon = "RoomRewardSubIcon_Miniboss",
	},
	X_MiniBoss02 = {
		RewardPreviewIcon = "RoomRewardSubIcon_Miniboss",
		BackupCauseOfDeath = "SpreadShotUnitMiniboss",
	},
	X_Wrapping01 = {
		RewardPreviewIcon = "RoomRewardSubIcon_Miniboss",
		PostCombatReloadEvents = {
			[1] = { FunctionName = _PLUGIN.guid .. "." .. "WrappingPostCombatReloadPresentation", },
		},
		GameStateRequirements = {
			{
				FunctionName = _PLUGIN.guid .. "." .. "ModConfigLeafKeyHasValue",
				FunctionArgs = { LeafKey = "z_SpeedrunDisableLongMinibossEncounters", ExpectedValue = false },
			},
			{
				FunctionName = _PLUGIN.guid .. "." .. "ModConfigLeafKeyHasValue",
				FunctionArgs = { LeafKey = "z_SpeedrunDisableBargeOfDeath", ExpectedValue = false },
			},
		},
	},

	-- BOSSES
	-- GameStateRequirements to choose the correct arena depending on the EM level
	X_Boss01 = {
		GameStateRequirements = {
			NamedRequirementsFalse = { "BossDifficultyActive" },
		},
		-- Don't show bounty/Dream Run banners in boss room
		ThreadedEvents = {},
		PostCombatReloadThreadedEvents = {},
		UnthreadedEvents = {
			[1] = { FunctionName = _PLUGIN.guid .. "." .. "BossIntroHydra", },
		},
		EntranceFunctionName = _PLUGIN.guid .. "." .. "RoomEntranceBossHydra",
		RewardPreviewIcon = "RoomRewardSubIcon_Boss",
		ForcedReward = "ModsNikkelMHadesBiomes_BossResourceAsphodelDrop",
		FirstClearRewardStore = mod.NilValue,
		ForcedRewardStore = mod.NilValue,
		EligibleRewards = mod.NilValue,
		RewardConsumableOverrides = mod.NilValue,
		-- To not have the preview be created while the boat is still moving
		UnlockExitsWait = 1,
		BackupCauseOfDeath = "HydraHeadImmortal",
		CombatResolvedVoiceLines = {},

		CanSpawnDreamReward = true,
		SkipTimedDropResourceInDream = true,

		HasPickaxePoint = false,
	},
	X_Boss02 = {
		GameStateRequirements = {
			NamedRequirements = { "BossDifficultyActive" },
		},
		-- Don't show bounty/Dream Run banners in boss room
		ThreadedEvents = {},
		PostCombatReloadThreadedEvents = {},
		BackupCauseOfDeath = "HydraHeadImmortal",
		CombatResolvedVoiceLines = {},

		HasPickaxePoint = false,
	},

	-- OTHER
	X_Story01 = {
		LoadModdedVoiceBanks = { "Eurydice", "Orpheus", "Modsnikkelmhadesbiomeszagreushome", "ZagreusField" },
		RewardPreviewOverride = "ModsNikkelMHadesBiomes_StoryPreview",
		ModsNikkelMHadesBiomes_DisableRewardPreviewOverrideOnChaosCurse = true,
		-- We play our own music in this room, don't play any by default
		IgnoreMusic = true,

		GameStateRequirements = {
			RequiredSeenRooms = mod.NilValue,
			RequiredSeenEncounter = "BossHydra",
			NamedRequirementsFalse = { "StandardPackageBountyActive" },
			-- Since Orpheus is now appearing during the current run instead of in the house (previous run), fix the requirement
			RequiredFalseTextLinesLastRun = mod.NilValue,
			RequiredFalseTextLinesThisRun = game.ConcatTableValuesIPairs(
				{ "HermesFirstPickUp", "Fury2FirstAppearance", "Fury3FirstAppearance", "OrpheusAboutSingersReunionQuest01" },
				mod.HadesNPCFirstMeetingTextLines),
		},

		HarvestPointChances = { 0.4, 0.1, },
		ShovelPointChance = 0.35,
		PickaxePointChance = 0.35,
		ExorcismPointChance = 0.35,
		FishingPointChance = 0.15,

		HarvestPointRequirements = {
			OrRequirements = {
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_PlantAsphodel" },
						Comparison = "<",
						Value = 8,
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.5,
				},
			},
		},
		ShovelPointRequirements = {
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesCompletedRunsCache" },
				Comparison = ">=",
				Value = 1,
			},
			{
				PathTrue = { "GameState", "WorldUpgradesAdded", "WorldUpgradeToolsShop" },
			},
			{
				Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_SeedTartarus" },
				Comparison = ">=",
				Value = 3,
			},
			OrRequirements =
			{
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_SeedAsphodel" },
						Comparison = "<",
						Value = 6,
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.5,
				},
			},
		},
		PickaxePointRequirements = {
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesCompletedRunsCache" },
				Comparison = ">=",
				Value = 1,
			},
			{
				Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_OreTartarus" },
				Comparison = ">=",
				Value = 6,
			},
			OrRequirements = {
				-- collection
				{
					{
						Path = { "GameState", "LifetimeResourcesGained", "ModsNikkelMHadesBiomes_OreAsphodel" },
						Comparison = "<",
						Value = 14,
					},
				},
				-- accumulation
				{
					ChanceToPlay = 0.4,
				},
			},
		},
	},
	X_Reprieve01 = {
		EntranceFunctionName = _PLUGIN.guid .. "." .. "AsphodelEnterRoomPresentation",
		SuppressRewardSpawnSounds = false,
		SecretMusic = "/Music/BlankMusicCue",

		HarvestPointChances = { 0.5, 0.3, },
		ShovelPointChance = 0.2,
		PickaxePointChance = 0.3,
		ExorcismPointChance = 0.2,
		FishingPointChance = 0.15,
	},
	X_PostBoss01 = {
		-- For Intercom
		LoadModdedVoiceBanks = { "Modsnikkelmhadesbiomesintercom" },
		-- "/Leftovers/Ambience/CreepyHauntedWindLoop"
		Ambience = "{32411cfc-6220-4c71-a3b7-d39d6ec62214}",
		ExitPreviewAnim = "ModsNikkelMHadesBiomes_ExitPreview",
		ThreadedEvents = {
			[1] = { FunctionName = "HadesSpeakingPresentation", Args = { VoiceLines = game.GlobalVoiceLines.HadesPostBossVoiceLines, StartDelay = 2.5, SubtitleColor = game.Color.HadesVoice, LineHistoryName = "Hades" } },
		},
		-- In vanilla the game adds a SetupGameStateRequirement to the obstacle, but we don't do that in modded rooms
		-- So to prevent the well from spawning even without the incantation, we set ForceWellShop to false and just use the WellShopSpawnChance
		ForceWellShop = false,
		-- Defines where the well spawns, making sure the sell shop spawns on the other possible ID - available IDs are 480768 and 532755
		WellShopChallengeBaseId = 480768,
		WellShopRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgradesAdded", "ModsNikkelMHadesBiomes_UnlockPostBossWellShopsIncantation" },
			},
		},
		SellShopRequirements = {
			{
				PathTrue = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockPostBossSellShopsIncantation" },
			},
		},
		ObstacleData = {
			[486504] = {
				SetupGameStateRequirements = {
					RequiredCosmetics = mod.NilValue,
				},
				SetupEvents = {
					{
						FunctionName = "OverwriteSelf",
						Args = {
							OnUsedFunctionName = _PLUGIN.guid .. "." .. "LockedGiftRackPresentation",
							UseText = "UseLockedGiftRack",
							Animation = "GiftRackClosed",
						},
						GameStateRequirements = {
							{
								PathFalse = { "GameState", "WorldUpgrades", "ModsNikkelMHadesBiomes_UnlockPostBossGiftRackIncantation" },
							},
						},
					},
				},
			},
			-- Makes the exit door interactable
			[430000] = {
				ActivateIds = { 430000, },
			},
		},
		LeavePostPresentationEvents = {
			{
				FunctionName = _PLUGIN.guid .. "." .. "ModsNikkelMHadesBiomesBiomeMapPresentation",
				Args = {
					HeroStartOffsetX = 230,
					HeroStartOffsetY = -320,
					FamiliarStartOffsetX = 120,
					FamiliarStartOffsetY = -285,

					HeroMoveOffsetX = -350,
					HeroMoveOffsetY = -630,
					HeroMoveDuration = 1.8,
					FamiliarMoveOffsetX = -350,
					FamiliarMoveOffsetY = -630,
					FamiliarMoveDuration = 1.8,
					CameraMoveOffsetY = -950,

					MoveEaseIn = 0.5,
					MoveEaseOut = 1.0,

					BiomeStart = "Asphodel",
					BiomeEnd = "Elysium",
					ShrineBounty = "BossTheseusAndMinotaur",
				},
			},
		},
	},
}

mod.ApplyModificationsAndInheritRoomData(mod.RoomData.Asphodel, roomModifications, roomReplacements, "Asphodel")
