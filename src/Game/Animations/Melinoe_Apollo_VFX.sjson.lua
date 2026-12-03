local animationsFile = rom.path.combine(rom.paths.Content(), "Game\\Animations\\Melinoe_Apollo_VFX.sjson")

local addAnimations = {
	-- #region BlindEffect/Daze
	{
		Name = mod.ApolloBlindDebuffHeadVfxNamesByOffset[mod.DefaultModdedEnemyHeadVfxOffsetZ],
		InheritFrom = "ApolloBlindDebuffFx",
		OffsetZ = mod.DefaultModdedEnemyHeadVfxOffsetZ + mod.ApolloBlindDebuffBaseOffsetZ,
		ClearCreateAnimations = true,
	},
	{
		Name = mod.ApolloBlindDebuffFxNamesByOffset[mod.DefaultModdedEnemyHeadVfxOffsetZ],
		InheritFrom = "ApolloBlindDebuffFx",
		FilePath = "Dev\\blank_invisible",
		VisualFx = "null",
		ReplaySoundOnLoop = false,
		ClearCreateAnimations = true,
		CreateAnimations = {
			{ Name = mod.ApolloBlindDebuffHeadVfxNamesByOffset[mod.DefaultModdedEnemyHeadVfxOffsetZ] },
			{ Name = "ApolloBlindDebuffFlare" },
			{ Name = "ApolloGroundFlare" },
			{ Name = "ApolloGroundGlowDebuff" },
		},
	},
	-- #endregion
}

-- #region BlindEffect/Daze
for _, offsetZ in ipairs(mod.ApolloBlindDebuffFxOffsets) do
	if offsetZ ~= mod.DefaultModdedEnemyHeadVfxOffsetZ then
		table.insert(addAnimations, {
			Name = mod.ApolloBlindDebuffHeadVfxNamesByOffset[offsetZ],
			InheritFrom = mod.ApolloBlindDebuffHeadVfxNamesByOffset[mod.DefaultModdedEnemyHeadVfxOffsetZ],
			OffsetZ = offsetZ + mod.ApolloBlindDebuffBaseOffsetZ,
		})
		table.insert(addAnimations, {
			Name = mod.ApolloBlindDebuffFxNamesByOffset[offsetZ],
			InheritFrom = mod.ApolloBlindDebuffFxNamesByOffset[mod.DefaultModdedEnemyHeadVfxOffsetZ],
			ClearCreateAnimations = true,
			CreateAnimations = {
				{ Name = mod.ApolloBlindDebuffHeadVfxNamesByOffset[offsetZ] },
				{ Name = "ApolloBlindDebuffFlare" },
				{ Name = "ApolloGroundFlare" },
				{ Name = "ApolloGroundGlowDebuff" },
			},
		})
	end
end
-- #endregion

sjson.hook(animationsFile, function(data)
	mod.RunInstallStep("Melinoe_Apollo_VFX")

	local sjsonLoads = mod.TryLoadCachedSjsonFile("sjsonLoads.sjson") or {}
	sjsonLoads["Melinoe_Apollo_VFX"] = true
	mod.SaveCachedSjsonFile("sjsonLoads.sjson", sjsonLoads)

	mod.AddTableKeysSkipDupes(data.Animations, addAnimations, "Name")
end)
