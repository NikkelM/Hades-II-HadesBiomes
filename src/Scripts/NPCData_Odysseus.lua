local newModdedInteractTextLines = {
	-- #region High-Priority contextual reactions
	-- First conversation immediately after a modded run
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutModdedRoute01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "OdysseusFirstMeeting",
			CreateNewPriorityGroup = true,
		},
		PlayOnce = true,
		UseableOffSource = true,
		StatusAnimation = "ModsNikkelMHadesBiomes_StatusIconWantsToTalk",
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				Path = { "GameState", "ModsNikkelMHadesBiomesCompletedRunsCache" },
				Comparison = ">=",
				Value = 1,
			},
			-- Only right after a modded run, as it references using the Chaos Gate the previous night
			{
				PathTrue = { "CurrentRun", "ModsNikkelMHadesBiomesIsModdedRun" },
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0000",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"Got a most peculiar report, Goddess. Our eyes down in the Training Grounds say a Chaos Gate opened up there, that you went through it last night, and that you turned up by your own tent come morning. Care to explain?"
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0004",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Hesitant_01",
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"I don't know if I {#Emph}can {#Prev}explain what happened, Odysseus. Usually these Gates let me visit Chaos in their domain. Last night however, I seemed to relive my brother's memories instead, as part of one of Chaos' experiments."
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0001",
			PreLineAnim = "Odysseus_KnifeToss",
			Text =
			"Now {#Emph}that {#Prev}is the start of a tale worth hearing, I reckon. Do report back on what you find, Goddess... I'm sure we can put that knowledge to good use."
		},
		EndVoiceLines = {
			{
				PreLineWait = 0.35,
				UsePlayerSource = true,
				RequiredMinElapsedTime = 2,
				{ Cue = "/VO/Melinoe_0057", Text = "I will." },
			},
		},
	},
	-- #region Second Persephone Meeting
	{
		-- Alt below
		-- Doesn't have mod ending, has vanilla ending
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutModdedRoute01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathFalse = { "GameState", "TextLinesRecord", "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01_A" },
			},
			{
				PathTrue = { "GameState", "TextLinesRecord", "PersephoneMeeting02" },
			},
			{
				PathFalse = { "GameState", "TextLinesRecord", "Ending01" },
			},
			{
				PathTrue = { "GameState", "TextLinesRecord", "TrueEnding01" },
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0002",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"I hear you made it all the way to the Surface journeying through that Nightmare Realm of yours, Goddess?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0005",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"I did. It was no easy journey, facing my brother's adversaries, and even my own father in the end. But it was worth it, to learn more about my brother and my family's past.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0003",
			Text = "The pursuit of knowledge is a worthy ambition, Goddess. Tell me then, what did you find up there?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0006",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Vulnerable_01",
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"Some answers, and more questions, to be truthful. My brother faced our father to find our mother, who'd left him at birth, believing him dead. His and my own childhood are not too dissimilar, it seems, growing up without her.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0004",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"The past is the past, Goddess, and the future is what you make of it. You have her back now, all three of them, so make the most of it.",
		},
	},
	{
		-- Doesn't have vanilla ending yet
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01_A",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathFalse = { "GameState", "TextLinesRecord", "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01" },
			},
			{
				PathTrue = { "GameState", "TextLinesRecord", "PersephoneMeeting02" },
			},
			{
				PathFalse = { "GameState", "TextLinesRecord", "Ending01" },
			},
			{
				PathFalse = { "GameState", "TextLinesRecord", "TrueEnding01" },
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0002",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"I hear you made it all the way to the Surface journeying through that Nightmare Realm of yours, Goddess?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0005",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"I did. It was no easy journey, facing my brother's adversaries, and even my own father in the end. But it was worth it, to learn more about my brother and my family's past.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0003",
			Text = "The pursuit of knowledge is a worthy ambition, Goddess. Tell me then, what did you find up there?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0006",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Vulnerable_01",
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"Some answers, and more questions, to be truthful. My brother faced our father to find our mother, who'd left him at birth, believing him dead. His and my own childhood are not too dissimilar, it seems, growing up without her.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0005",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"The past is the past, Goddess, and the future is what you make of it. You'll see the three of them again, and not only in your nightmares, I am sure of it.",
		},
	},
	-- #endregion
	-- #region Mod Ending
	{
		-- Alt below
		-- Doesn't have vanilla ending yet
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutModdedEnding01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathFalse = { "GameState", "TextLinesRecord", "ModsNikkelMHadesBiomes_OdysseusAboutModdedEnding01_A" },
			},
			{
				PathTrue = { "GameState", "TextLinesRecord", "Ending01" },
			},
			{
				PathFalse = { "GameState", "TextLinesRecord", "TrueEnding01" },
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0007",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"Odysseus, one of these nights, in the Nightmare Realm... I experienced how my brother reunited our family. My mother, she chose to return home, to live with father and brother.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0006",
			Text =
			"Many tales have been told amongst the shades, often in hushed voices. Tell me, Goddess, what happened that fateful night?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0008",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkPensive01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"Brother and father, they had been fighting to the death each time they faced each other, but that time... father let Zagreus pass, without a fight. I think he knew it was the right thing to do.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0007",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"Really! {#Emph}That's {#Prev}a part of the story I've not heard before. The ruler of the Underworld is not one known to be holding his temper in check. What next?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0009",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Vulnerable_01",
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"Lord Charon made an appearance, and ferried mother and brother across the rivers of the Underworld, all the way back to the House. It's where my dream faded, but I can only hope they had enough time together before Chronos took everything from them.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0008",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"Aye, it was a sudden end to what should have been a chance to grow into a family. But I trust in you to see to it that your family can find their happiness again soon, Goddess.",
		},
	},
	{
		-- Has vanilla ending
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutModdedEnding01_A",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutPersephoneMeeting01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathFalse = { "GameState", "TextLinesRecord", "ModsNikkelMHadesBiomes_OdysseusAboutModdedEnding01" },
			},
			{
				PathTrue = { "GameState", "TextLinesRecord", "Ending01" },
			},
			{
				PathTrue = { "GameState", "TextLinesRecord", "TrueEnding01" },
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0007",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"Odysseus, one of these nights, in the Nightmare Realm... I experienced how my brother reunited our family. My mother, she chose to return home, to live with father and brother.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0006",
			Text =
			"Many tales have been told amongst the shades, often in hushed voices. Tell me, Goddess, what happened that fateful night?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0010",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkPensive01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"Brother and father, they had been fighting to the death each time they faced each other, but that time... father let Zagreus pass. I think he knew it was the right thing to do.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0007",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"Really! {#Emph}That's {#Prev}a part of the story I've not heard before. The ruler of the Underworld is not one known to be holding his temper in check. What next?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0009",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Vulnerable_01",
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"Lord Charon made an appearance, and ferried mother and brother across the rivers of the Underworld, all the way back to the House. It's where my dream faded, but I can only hope they had enough time together before Chronos took everything from them.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0009",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"Aye, it was a sudden end to what should have been a chance to grow into a family. But now you all are once again reunited, and dare I say richer for it.",
		},
	},
	-- #endregion
	-- #endregion
	-- #region Boss encounter reactions
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutFuries01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "OdysseusAboutLosingToHecate01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				Path = { "CurrentRun", "RoomsEntered" },
				HasAny = { "A_Boss01", "A_Boss02", "A_Boss03" },
			},
			{
				Path = { "GameState", "RoomsEntered" },
				CountOf = { "A_Boss01", "A_Boss02", "A_Boss03" },
				Comparison = ">=",
				Value = 2,
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0011",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"I met another of the Furies down in the Nightmare Realm recently, Odysseus. They were the guardians of Tartarus, and tasked with ensuring my brother would never escape, as I understand it.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0010",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"Aye, the Erinyes were in the employ of your father. They kept the tortured souls of Tartarus in check, each responsible for their own flavour of torment.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0012",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"I wonder how it is that no matter what turn I take down there, I always end up running into one of them. Is it one of Chaos' designs, or simply fate?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0011",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"Neither is the answer, if what my sources tell me holds true. It is simply the nature of that intricate labyrinth of chambers that is your father's domain, and none other than you or your brother would even be able to get to its outer reaches as you did, and require the Erinyes to step in.",
		},
	},
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutHydra01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutFuries01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				Path = { "CurrentRun", "RoomsEntered" },
				HasAny = { "X_Boss01", "X_Boss02" },
			},
			{
				Path = { "GameState", "RoomsEntered" },
				SumOf = { "X_Boss01", "X_Boss02" },
				Comparison = ">=",
				Value = 3,
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0012",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"About that Hydra I hear you battled fiercely, Goddess. You won't be able to incapacitate it permanently, but if you focus your attention on whichever one seems to be in charge at the time, you might just stand a chance to get past.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0013",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"There always seems to be one of them that's really got it in for me. And once I get it angry enough, the others come in to attack me from the sides. Sometimes it's hard to keep track of them all.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0013",
			PreLineAnim = "Odysseus_KnifeToss",
			Text =
			"Divide and conquer, a strategy as old as time itself. Plan ahead carefully and keep the Hydra on its toes. Well, you know what I mean.",
		},
	},
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutChampions01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutHydra01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathFalse = { "GameState", "TextLinesRecord", "ModsNikkelMHadesBiomes_OdysseusAboutChampions01_A" },
			},
			{
				PathTrue = { "CurrentRun", "RoomsEntered", "Y_Boss01" },
			},
			{
				Path = { "GameState", "RoomsEntered", "Y_Boss01" },
				Comparison = ">=",
				Value = 3,
			},
			{
				Path = { "GameState", "EncountersCompletedCache", "BossTheseusAndMinotaur" },
				Comparison = "==",
				Value = 0,
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0014",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			Text =
			"You've had a few bouts with the Champions of the arena down in Elysium, haven't you, Goddess? But as I hear it, you've not managed to get past them yet.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0014",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Hesitant_01",
			PreLineAnim = "MelTalkBrooding01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkBrooding01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"What you've heard is correct, Odysseus, as much as it pains me to admit. No matter which way I turn, I always either get the bull's horns in my chest, or Theseus' spear in the back. I don't know how my brother managed to get past them in his time.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0015",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"Aye, getting a handle on two foes with such complementary fighting styles is no easy task. Focusing on dispatching the Minotaur first to create space around yourself should give you the advantage you need, so give that a try next time.",
		},
	},
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutChampions01_A",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutChampions01",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathFalse = { "GameState", "TextLinesRecord", "ModsNikkelMHadesBiomes_OdysseusAboutChampions01" },
			},
			{
				PathTrue = { "CurrentRun", "RoomsEntered", "Y_Boss01" },
			},
			{
				Path = { "GameState", "EncountersCompletedCache", "BossTheseusAndMinotaur" },
				Comparison = ">=",
				Value = 3,
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0016",
			PreLineAnim = "Odysseus_Explaining",
			Text =
			"You've had a few bouts with the Champions of the arena up in Elysium, haven't you, Goddess? And made it clear that you are not to be underestimated.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0015",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"What you've heard is correct, Odysseus. Theseus and the Minotaur are a formidable pair, but I've found ways to handle them. By now, reliving Theseus' taunts towards my brother is what challenges me most.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0017",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"Aye, he can be a divisive sort, the King. But do not allow your past victories against the pair to make you overconfident, Goddess. There is a reason the two remained Champions of Elysium for as long as they did.",
		},
	},
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutHades01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterNarrativeTextLine = "ModsNikkelMHadesBiomes_OdysseusAboutChampions01_A",
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				PathTrue = { "CurrentRun", "EncountersOccurredCache", "BossHades" },
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0018",
			Text =
			"So, you've faced your father just like your brother used to, down in that Nightmare Realm, have you not, Goddess? Tell me, what did you learn?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0016",
			UsePlayerSource = true,
			Portrait = "Portrait_Mel_Vulnerable_01",
			PreLineAnim = "MelTalkBrooding01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkBrooding01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"It was a strange feeling, Odysseus. All my life I longed to see him, thought about what it would have been like to grow up under his care. Reliving how he fought to the death with my brother... it made me cherish the childhood I had with all of you here in the Crossroads all the more.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0019",
			Portrait = "Portrait_Odysseus_Thoughtful_01",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"I often wonder how things would have gone differently had certain events never transpired. The smallest of decisions can have far-reaching consequences. Such as how your brother's disobedience is what led the two of us to have this very conversation. Knowing this, what is the risk of any change you could make?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0017",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"You're right, Odysseus. I shouldn't try to change the past and instead focus on what it gave me. I can always experience what life could have been like by stepping into my brother's memories again.",
		},
	},
	-- #endregion
	{
		Name = "ModsNikkelMHadesBiomes_OdysseusAboutModdedResources01",
		ModsNikkelMHadesBiomes_TextLineMetadata = {
			InsertAfterTextLineGroupContaining = "OdysseusGrantsPlantFMoly01",
			CreateNewPriorityGroup = true,
		},
		PlayOnce = true,
		OnQueuedFunctionName = "CheckDistanceTriggerThread",
		OnQueuedFunctionArgs = game.PresetEventArgs.OdysseusGreeting,
		GameStateRequirements = {
			{
				Path = { "GameState", "LifetimeResourcesGained" },
				SumOf = mod.GrowableResourceNames,
				Comparison = ">=",
				Value = 9,
			},
			{
				Path = { "GameState", "LifetimeResourcesGained" },
				CountOf = mod.GrowableResourceNames,
				Comparison = ">=",
				Value = 3,
			},
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0020",
			PreLineAnim = "Odysseus_Pensive_Start",
			PostLineAnim = "Odysseus_Pensive_End",
			Text =
			"I've seen you tend to some strange new crops in your little garden lately, Goddess. Tell me, where did you come by them?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0018",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkExplaining01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelTalkExplaining01ReturnToIdle",
			PostLineAnimTarget = "Hero",
			Text =
			"They come from the Nightmare Realm, Odysseus. I cannot explain how I am able to bring them back to the Crossroads from there, it must be another of Chaos' workings. I only know that they aid me in remembering more of the memories I have of my brother's journey.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0021",
			Text =
			"Aye, now that is an explanation I should have expected. Chaos is one you can always depend on to mix things up in the most unexpected ways. These plants... were they known well to your brother too, then?",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustommelinoe_0019",
			UsePlayerSource = true,
			PreLineAnim = "MelTalkPensive01",
			PreLineAnimTarget = "Hero",
			PostLineAnim = "MelinoeIdleWeaponless",
			PostLineAnimTarget = "Hero",
			Text =
			"I truly do not think so. Nothing I have learnt about him or my father would suggest that they took any particular interest in gardening. My ability to identify and cultivate these plants must be something I got from mother.",
		},
		{
			Cue = "/VO/Modsnikkelmhadesbiomescustomodysseus_0022",
			PreLineAnim = "Odysseus_KnifeToss",
			Text =
			"There certainly are worse things to inherit than that, Goddess. You take care of them well, and I am sure they will repay you in kind.",
		},
	},
}

mod.AddNarrativeDataEntries(newModdedInteractTextLines, "NPC_Odysseus_01", "InteractTextLineSets", {
	TextLinePriorityType = "InteractTextLinePriorities",
	SkipModdedRunRequirement = true,
	SkipUseRecordRequirement = true,
	IsWorldNpc = true,
	DummyCues = {
		Npc = { "/VO/Odysseus_0110", "/VO/Odysseus_0111", "/VO/Odysseus_0463", },
		Melinoe = { "/VO/Melinoe_5107", },
	},
	DummyVoiceBank = "Odysseus",
})
