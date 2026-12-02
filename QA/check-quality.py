"""Check the Tier-1 content set, untranslated phrases, and bundled PCM masters."""
from pathlib import Path
import array
import json
import wave

ROOT = Path(__file__).resolve().parents[1]
catalog = json.loads((ROOT / "Resources/Localizable.xcstrings").read_text())["strings"]
languages = ("en", "en-GB", "en-CA", "fr-CA", "en-AU", "de", "fr", "it", "nl", "ja", "ko", "sv", "da", "nb", "fi", "es")
english = {"en", "en-GB", "en-CA", "en-AU"}
common = {"Sweet Factory", "OK", "Factory Glance"}
equivalent_terms = {
    "de": {"Simulation · %lld/%lld s"},
    "fr": {"Fruit", "Simulation · %lld/%lld s"},
    "fr-CA": {"Fruit", "Simulation · %lld/%lld s"},
    "nl": {"Citrus", "Fruit", "Compact", "Variant %@", "Upgrades", "Deadline"},
    "sv": {"Citrus", "Variant %@"},
    "da": {"Citrus", "Variant %@"},
    "nb": {"Variant %@"},
}
content = (
    "Jelly takes shape", "Set the belts in motion", "Fill your first ticket",
    "Fruit Receiving", "Orchard Hall", "Copper Kettles", "Citrus Press", "Syrup Room",
    "Cooling Hall", "Pectin Lab", "Jelly Loft", "Packing Annex", "Dispatch Hall",
    "Berry jelly", "Peach drop", "Cloud meringue", "Rose macaron", "Cocoa truffle",
    "Vanilla cupcake", "Rainbow cake", "Celebration tart",
    "Ingredient order causes rejects", "Bottleneck at the packer", "Zero-defect shipment",
    "File exported", "Imported save", "Use imported save", "Sound effects", "Workshop music",
)
assert set(content) <= catalog.keys()


def text(key, language):
    return catalog[key]["localizations"][language]["stringUnit"]["value"]


for key, entry in catalog.items():
    assert set(entry["localizations"]) == set(languages), key
    for language in set(languages) - english:
        if text(key, language) == text(key, "en"):
            assert key in common | equivalent_terms.get(language, set()), (key, language)

for language in languages:
    assert text("Sweet Factory", language) == "Sweet Factory"
    print(f"{language}: {len(catalog)} keys, {len(content)} named gameplay and flow checks")

for name in ("belt", "pack", "reject", "jam", "ship", "workshop"):
    with wave.open(str(ROOT / "Resources" / "WorkshopAudio" / f"{name}.wav"), "rb") as file:
        assert (file.getnchannels(), file.getsampwidth(), file.getframerate()) == (1, 2, 22050), name
        frames = array.array("h")
        frames.frombytes(file.readframes(file.getnframes()))
        peak = max(map(abs, frames))
        assert 320 < peak < 26214, (name, peak)
        print(f"{name}: {len(frames) / 22050:.2f} s, peak {peak / 32767:.3f}")
