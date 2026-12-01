# Custom Packages

Some important notes:
- The Portraits package is always loaded in both the Crossroads AND modded runs.
- The Crossroads package is only loaded in the Crossroads.
- The GUIModded package is only loaded in modded runs.

- The Cosmetics package is only loaded in the Crossroads, through the CosmeticsAPI.

# Creating new packages

Each new image/texture should be a single .png file.
All .png files for a package should be in the same folder (e.g. `ModsNikkelMHadesBiomesPortraits_source`).
Important: The folder/package name CANNOT end in the name of an existing package, as this will confuse the game (it will try to load the custom package as the original package).
Can also contain the source files (e.g. GIMP `.xcf` files).

Make sure that packages and their nested folders are not too long!
If the full path to a texture file is too long, the package will not be loaded and the game might even crash on startup.

## Modern approach

There are two modes for `deppth2 hpk`, with the modern TeamName-ModName format, and the legacy "Any" format.
If the target package name matches the TeamName-ModName format, all texture paths will have the TeamName-ModName prefix added to them automatically.
If using the legacy "Any" format, the texture paths will not have any prefix added to them.

In the parent folder of the source folder:
For the legacy format, run e.g. `deppth2 hpk -c BC7 -s ModsNikkelMHadesBiomesPortraits_source -t ModsNikkelMHadesBiomesPortraits`.

For the modern format, run e.g. `deppth2 hpk -c BC7 -s NikkelM-HadesBiomesCosmetics_source -t NikkelM-HadesBiomesCosmetics`.

To include hulls, use `--includehulls`.

This will create a new package named `NikkelM-NewPackageName.pkg` and the corresponding `NikkelM-NewPackageName.pkg_manifest`.

## Build custom 720p packages from 1080p sources

For the packages below, use the same source folder as for 1080p packages (make sure to move the built 1080p packages first), but with the `--lowres` flag to generate 720p packages:

- `NikkelM-HadesBiomesMainMenu`
- `NikkelM-HadesBiomesCosmetics`
- `NikkelM-HadesBiomesCosmeticsCardbacks`
- `ModsNikkelMHadesBiomesPortraits`
- `NikkelM-HadesBiomesCrossroads`
- `NikkelM-HadesBiomesFxModded`
- `NikkelM-HadesBiomesGUIModded`

```powershell
deppth2 hpk -c BC7 -s NikkelM-HadesBiomesCosmetics_source -t NikkelM-HadesBiomesCosmetics --lowres
```

## Generate package sources from native Hades 720p textures

`Z_Generate720pSources.py` stages native Hades 1 720p textures for these three mod packages only:

- `ModsNikkelMHadesBiomesFxOriginal` - `Fx`
- `ModsNikkelMHadesBiomesGUIOriginal` - `GUI`
- `ModsNikkelMHadesBiomesTheseusGodFxOriginal` - `AthenaUpgrade`, `DemeterUpgrade`, `DionysusUpgrade`, `PoseidonUpgrade`

The script looks up each PNG and its JSON sidecar by exact relative path.
It checks each texture's logical `originalSize` against the ZJ 1080p manifest and copies both files unchanged.

You'll need the native 720p subtextures already extracted with `deppth2 extract -s` under `<Hades packages root>\720p\<native package>\textures`.
The default Hades packages root is `D:\Program Files (x86)\Steam\steamapps\common\Hades\Content\Win\Packages`.
Override it with `--hades-packages-root` for one run or set `HADES_PACKAGES_ROOT` in your environment.

Run this from the repo root to regenerate all three ignored `<package>_source_720p` folders.
If you only need a subset, append the full mod package names from the list above.

```powershell
python development\Packages\Z_Generate720pSources.py
```

```powershell
deppth2 hpk -c BC7 -s ModsNikkelMHadesBiomesGUIOriginal_source_720p -t ModsNikkelMHadesBiomesGUIOriginal
```

## For Original Biome Packages

For the original biome packages in the "Original Biomes" subfolder, they already have the manifests and atlases set up, as extracted from the Hades game files.

To pack them, use the `pk` command once for 1080p and once for 720p, within the `Original Biomes` subfolder:

```powershell
deppth2 pk -c BC7 -s TartarusModsNikkelMHadesBiomes_source_original -t TartarusModsNikkelMHadesBiomes.pkg
```

```powershell
deppth2 pk -c BC7 -s TartarusModsNikkelMHadesBiomes_source_original_720p -t TartarusModsNikkelMHadesBiomes.pkg
```

## Deppth2 modifications

The legacy format is a custom modification to the local `deppth2` pip installation (not part of the upstream package at https://github.com/SGG-Modding/deppth).

Changes made to `texpacking.py` in the installed `deppth2` package:

In `build_atlases_hades`, replace the regex check block:
```python
if re.match(regexpattern, basename, flags=re.I|re.A):
		pass
else:
		print("Please provide a target with your mod guid, example ThunderstoreTeamName-Modname")
		return
```
with:
```python
includeBaseNameInFolderPath = True

if re.match(regexpattern, basename, flags=re.I|re.A):
		print("Using team name from target")
		pass
else:
		print("Not using team name")
		includeBaseNameInFolderPath = False
```

In the same function, pass the flag to `transform_atlas`:
```python
atlases.append(transform_atlas(target_dir, basename, f'{basename}{index}.json', namemap, hulls, source_dir, manifest_paths, scaleRatioMap=scaleRatioMap, manifestHulls=manifestHulls, includeBaseNameInFolderPath=includeBaseNameInFolderPath))
```

In `transform_atlas`, add the parameter and replace the subatlas name assignment:
```python
def transform_atlas(target_dir, basename, filename, namemap, hulls={}, source_dir='', manifest_paths=[], scaleRatioMap={}, manifestHulls=[], includeBaseNameInFolderPath=True):
```
```python
if includeBaseNameInFolderPath:
		subatlas['name'] = os.path.join(basename, os.path.splitext(os.path.relpath(namemap[texture_name], source_dir))[0])
else:
		subatlas['name'] = os.path.splitext(os.path.relpath(namemap[texture_name], source_dir))[0]
```

## Old approach

Then run `python.exe texture_packing.py` with the `ROOT_FOLDER` in the script set to the current package folder name (`ModsNikkelMHadesBiomesPortraits_source`).
Output will be the required texture `.png` files and the `atlas.json` file.
The extra `.json` file can be removed.

Create a new folder for the package (e.g. `ModsNikkelMHadesBiomesPortraits`).
Add the `atlas.json` file to the `manifest` subfolder.
Add the required texture `.png` files to the `textures/atlases` subfolder.

Run `deppth2 pk -c BC7 -s ModsNikkelMHadesBiomesPortraits -t ModsNikkelMHadesBiomesPortraits.pkg` to create the package file.

Copy the resulting `.pkg` and `.pkg_manifest` files to the `data/Content/Packages` folder.

Load the new package in `game.RoomData.ModsNikkelMHadesBiomesBaseRoom`, or wherever else it needs to be loaded.

### Setup

To run the script, follow this guide: [Hades-Texture-Packer](https://github.com/excellent-ae/Hades-Texture-Packer/tree/main)
