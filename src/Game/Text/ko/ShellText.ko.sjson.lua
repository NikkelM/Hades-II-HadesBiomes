local shellTextFile = rom.path.combine(rom.paths.Content(), "Game\\Text\\ko\\ShellText.ko.sjson")

local order = {
	"Id",
	"InheritFrom",
	"DisplayName",
	"Description",
	"OverwriteLocalization",
}

local newData = {}

local installHadesModsFailureText =
"{#DialogLegendaryFormat}Zagreus' Journey{#Prev}를 설치하려 하시나요? 먼저 {#DialogLegendaryFormat}하데스 1의 모드를 모두 제거{#Prev}해야 합니다! 하데스 1 설치 폴더의 {#DialogLegendaryFormat}Mods {#Prev}폴더를 삭제한 뒤 {#DialogLegendaryFormat}modimporter.exe를 실행{#Prev}하세요! 그다음 모드 관리자 설정에서 {#DialogLegendaryFormat}firstTimeSetup{#Prev}과 {#DialogLegendaryFormat}uninstall{#Prev}을 {#DialogLegendaryFormat}true{#Prev}로 바꾸어 모드를 다시 설치해 주세요. "

local modifiedEntries = {
	FileAccessErrorPC = {
		Description = {
			Mode = "Prepend",
			Text = installHadesModsFailureText,
		},
	},
	DataFileCorrupt = {
		Description = {
			Mode = "Prepend",
			Text = installHadesModsFailureText,
		},
	},
}

sjson.hook(shellTextFile, function(data)
	mod.AddTableKeysSkipDupes(data.Texts, newData, "Id", order)

	for _, entry in ipairs(data.Texts) do
		local modifiedEntry = modifiedEntries[entry.Id]
		if modifiedEntry then
			for key, value in pairs(modifiedEntry) do
				if value.Mode == "Prepend" then
					entry[key] = value.Text .. (entry[key] or "")
				elseif value.Mode == "Append" then
					entry[key] = (entry[key] or "") .. value.Text
				elseif value.Mode == "Replace" then
					entry[key] = value
				else
					mod.DebugPrint("Unknown modification mode '" ..
						tostring(value.Mode) .. "' for entry Id '" .. entry.Id .. "' in ScreenText.ko.sjson", 4)
				end
			end
		end
	end
end)
