import argparse
import json
import os
from pathlib import Path
import shutil
import stat
import tempfile

from deppth2.sggpio import PackageReader
from PIL import Image


NATIVE_PACKAGES = {
    "ModsNikkelMHadesBiomesFxOriginal": ("Fx",),
    "ModsNikkelMHadesBiomesGUIOriginal": ("GUI",),
    "ModsNikkelMHadesBiomesTheseusGodFxOriginal": (
        "AthenaUpgrade",
        "DemeterUpgrade",
        "DionysusUpgrade",
        "PoseidonUpgrade",
    ),
}


def remove_readonly(function, path, _):
    os.chmod(path, stat.S_IWRITE)
    function(path)


def find_native_source(relative_path, native_roots):
    candidates = [root / relative_path for root in native_roots if (root / relative_path).is_file()]
    if not candidates:
        raise FileNotFoundError(f"No native 720p PNG for {relative_path} under {', '.join(map(str, native_roots))}")
    if len(candidates) > 1:
        raise RuntimeError(f"Multiple native 720p PNGs for {relative_path}: {', '.join(map(str, candidates))}")
    return candidates[0]


def load_original_sizes(manifest_path):
    manifest_entries = PackageReader.load_package(str(manifest_path), True)
    original_sizes = {}
    for atlas in manifest_entries.values():
        for subatlas in atlas.subAtlases:
            name = subatlas["name"]
            size = (
                subatlas["originalSize"]["x"],
                subatlas["originalSize"]["y"],
            )
            if original_sizes.setdefault(name, size) != size:
                raise RuntimeError(f"{manifest_path}: conflicting originalSize values for {name}")
    return original_sizes


def copy_native_pair(native_png, destination_png, expected_size):
    sidecar = native_png.with_suffix(".json")
    try:
        metadata = json.loads(sidecar.read_text(encoding="utf-8-sig"))
        declared_size = metadata["originalSize"]["x"], metadata["originalSize"]["y"]
        scale_x, scale_y = metadata["scaleRatio"]["x"], metadata["scaleRatio"]["y"]
    except (ValueError, KeyError) as error:
        raise RuntimeError(f"{sidecar}: invalid native 720p metadata: {error}") from error

    with Image.open(native_png) as image:
        packed_size = round(image.width * scale_x), round(image.height * scale_y)
    if declared_size != expected_size or packed_size != expected_size:
        raise RuntimeError(
            f"{sidecar}: expected logical size {expected_size}, declared {declared_size}, "
            f"would pack as {packed_size}"
        )
    destination_png.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(native_png, destination_png)
    shutil.copyfile(sidecar, destination_png.with_suffix(".json"))


def generate_source(package_name, packages_root, hades_packages_root):
    source_root = packages_root / f"{package_name}_source"
    destination_root = packages_root / f"{package_name}_source_720p"
    native_roots = [
        hades_packages_root / "720p" / name / "textures"
        for name in NATIVE_PACKAGES[package_name]
    ]
    source_pngs = sorted(path for path in source_root.rglob("*.png") if path.is_file())
    if not source_pngs:
        raise RuntimeError(f"No canonical PNGs found in {source_root}")
    for native_root in native_roots:
        if not native_root.is_dir():
            raise FileNotFoundError(f"Extracted Hades 720p package does not exist: {native_root}")

    manifest_path = packages_root.parents[1] / "data" / "Content" / "Packages" / "1080p" / f"{package_name}.pkg_manifest"
    original_sizes = load_original_sizes(manifest_path)
    with tempfile.TemporaryDirectory(prefix="native-720p-", dir=packages_root) as directory:
        staged = Path(directory) / "textures"
        for source_png in source_pngs:
            relative_path = source_png.relative_to(source_root)
            logical_name = relative_path.with_suffix("").as_posix().replace("/", "\\")
            if logical_name not in original_sizes:
                raise RuntimeError(f"{manifest_path} does not contain {logical_name}")
            native_png = find_native_source(relative_path, native_roots)
            copy_native_pair(native_png, staged / relative_path, original_sizes[logical_name])

        if destination_root.exists():
            shutil.rmtree(destination_root, onexc=remove_readonly)
        staged.rename(destination_root)
    return destination_root, len(source_pngs)


def main():
    packages_root = Path(__file__).resolve().parent
    default_hades_root = Path(
        os.environ.get(
            "HADES_PACKAGES_ROOT",
            r"D:\Program Files (x86)\Steam\steamapps\common\Hades\Content\Win\Packages",
        )
    )

    parser = argparse.ArgumentParser(
        description="Stage native Hades 720p PNGs and sidecars for the three direct ports."
    )
    parser.add_argument(
        "packages",
        nargs="*",
        choices=sorted(NATIVE_PACKAGES),
        help="Mod package names to stage (default: all three)",
    )
    parser.add_argument(
        "--hades-packages-root",
        type=Path,
        default=default_hades_root,
    )
    args = parser.parse_args()

    for package_name in args.packages or sorted(NATIVE_PACKAGES):
        source_root, native_count = generate_source(
            package_name,
            packages_root,
            args.hades_packages_root,
        )
        print(f"{package_name}: staged {native_count} native 720p textures in {source_root}")


if __name__ == "__main__":
    main()
