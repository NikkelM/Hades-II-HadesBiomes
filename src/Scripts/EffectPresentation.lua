modutil.mod.Path.Wrap("EffectApplyPresentation", function(base, victim, effectData, args)
	if effectData == nil then
		return base(victim, effectData, args)
	elseif game.CurrentRun.ModsNikkelMHadesBiomesIsModdedRun and victim.ModsNikkelMHadesBiomesIsModdedEnemy and not victim.ModsNikkelMHadesBiomesOriginalHadesTwoEnemy then
		if effectData.Vfx == "ApolloBlindDebuffFx" then
			local offsetZ = victim.ModsNikkelMHadesBiomesEffectVfxOffsetZ or mod.DefaultModdedEnemyHeadVfxOffsetZ
			local vfxName = mod.ApolloBlindDebuffFxNamesByOffset[offsetZ] or mod.ApolloBlindDebuffFxNamesByOffset[100]

			local moddedEffectData = game.ShallowCopyTable(effectData)
			moddedEffectData.Vfx = vfxName

			return base(victim, moddedEffectData, args)
		end

		local vfxOffsetZ = mod.GetModdedEnemyEffectVfxOffsetZ(victim, effectData.Vfx)
		if vfxOffsetZ then
			local previousOffsetZ = victim.EffectVfxOffsetZ
			victim.EffectVfxOffsetZ = (previousOffsetZ or 0) + vfxOffsetZ

			base(victim, effectData, args)

			victim.EffectVfxOffsetZ = previousOffsetZ
			return
		end
	end

	return base(victim, effectData, args)
end)

mod.ModdedRootPresentationIds = {}

modutil.mod.Path.Wrap("RootApplyPresentation", function(base, victim, victimId)
	if game.CurrentRun.ModsNikkelMHadesBiomesIsModdedRun and victim and victim.ModsNikkelMHadesBiomesIsModdedEnemy and not victim.ModsNikkelMHadesBiomesOriginalHadesTwoEnemy then
		local id = victimId or victim.ObjectId
		mod.ModdedRootPresentationIds[id] = true
		if victim.TetherIds ~= nil then
			for _, tetherId in ipairs(victim.TetherIds) do
				mod.ModdedRootPresentationIds[tetherId] = true
			end
		end
	end

	-- Fix vanilla nil-check missing
	if game.CurrentRun.ModsNikkelMHadesBiomesIsModdedRun and victim == nil then
		if victimId then
			game.FrameState.DeferredPresentation = game.FrameState.DeferredPresentation or {}
			game.FrameState.DeferredPresentation.DoRootApplyPresentation = game.FrameState.DeferredPresentation
					.DoRootApplyPresentation or {}
			table.insert(game.FrameState.DeferredPresentation.DoRootApplyPresentation, victimId)
		end

		return
	end

	return base(victim, victimId)
end)

modutil.mod.Path.Wrap("DoRootApplyPresentation", function(base, ids)
	base(ids)

	mod.ModdedRootPresentationIds = {}
end)
