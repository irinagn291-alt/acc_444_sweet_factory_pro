"""Check product branding and localization parity in compiled Apple bundles."""

from pathlib import Path
import plistlib
import re
import sys

NAME = "Sweet Factory"
LOCALES = (
    "en", "en-GB", "en-CA", "fr-CA", "en-AU", "de", "fr", "it",
    "nl", "ja", "ko", "sv", "da", "nb", "fi", "es",
)
DISPLAY_KEYS = ("CFBundleDisplayName", "CFBundleName")
FORMAT_TOKEN = re.compile(r"%(?:\d+\$)?(?:lld|@|d|f)")
CONTENT = {
    "Fruit Receiving", "Orchard Hall", "Copper Kettles", "Citrus Press", "Syrup Room",
    "Cooling Hall", "Pectin Lab", "Jelly Loft", "Packing Annex", "Dispatch Hall",
    "Berry jelly", "Peach drop", "Cloud meringue", "Rose macaron", "Cocoa truffle",
    "Vanilla cupcake", "Rainbow cake", "Celebration tart",
    "Contract %lld", "Weekly order", "Berry", "Peach", "Citrus",
    "Jelly takes shape", "Fill your first ticket", "Open first order",
}


def plist(path):
    return plistlib.loads(path.read_bytes())


def tokens(text):
    return sorted(re.sub(r"\d+\$", "", token) for token in FORMAT_TOKEN.findall(text))


def check_bundle(bundle):
    info = plist(bundle / "Info.plist")
    for key in DISPLAY_KEYS:
        assert info[key] == NAME, (bundle, key, info[key])
    assert info["CFBundleDevelopmentRegion"] == "en"
    base = plist(bundle / "en.lproj/Localizable.strings")
    assert CONTENT <= base.keys(), CONTENT - base.keys()
    for language in LOCALES:
        folder = bundle / f"{language}.lproj"
        localized = plist(folder / "InfoPlist.strings")
        for key in DISPLAY_KEYS:
            assert localized[key] == NAME, (bundle, language, key, localized[key])
        copy = plist(folder / "Localizable.strings")
        assert copy[NAME] == NAME, (bundle, language, copy[NAME])
        assert copy.keys() == base.keys(), (bundle, language, base.keys() - copy.keys(), copy.keys() - base.keys())
        for key, value in copy.items():
            assert value.strip(), (bundle, language, key)
            assert tokens(key) == tokens(value), (bundle, language, key, value)
        print(f"{info['CFBundleIdentifier']} {language}: {len(copy)} keys, 8 recipes, 10 workshops, name {copy[NAME]!r}")
    return info


app = Path(sys.argv[1])
info = check_bundle(app)
extension = check_bundle(app / "PlugIns" / "GlazeWindow.appex")
assert info["CFBundleIdentifier"] == "com.sweetfactory.app"
assert extension["CFBundleIdentifier"] == "com.sweetfactory.app.glance"
assert info["UILaunchStoryboardName"] == "LaunchScreen"
storyboard = app / "LaunchScreen.storyboardc"
assert any(NAME.encode() in item.read_bytes() for item in storyboard.rglob("*.nib") if item.is_file())
assert not (app / "Watch").exists()
print("Compiled launch storyboard: 'Sweet Factory'. No watchOS target in this iPhone/iPad product.")
