import Foundation

guard CommandLine.arguments.count == 2, let bundle = Bundle(path: CommandLine.arguments[1]) else {
    fatalError("Pass the path to the compiled .app.")
}
let associations = [
    ("en-US", "en"), ("en-GB", "en-GB"), ("en-CA", "en-CA"), ("fr-CA", "fr-CA"),
    ("en-AU", "en-AU"), ("de-DE", "de"), ("fr-FR", "fr"), ("it-IT", "it"),
    ("nl-NL", "nl"), ("ja-JP", "ja"), ("ko-KR", "ko"), ("sv-SE", "sv"),
    ("da-DK", "da"), ("nb-NO", "nb"), ("fi-FI", "fi"), ("es-ES", "es")
]
let available = bundle.localizations.filter { $0 != "Base" }
for (preference, expected) in associations {
    let resolved = Bundle.preferredLocalizations(from: available, forPreferences: [preference]).first
    precondition(resolved == expected, "\(preference) resolved to \(resolved ?? "nothing"), expected \(expected)")
    print("\(preference) → \(expected)")
}
let unsupported = Bundle.preferredLocalizations(from: available, forPreferences: ["ru-RU", "zh-CN"]).first
precondition(unsupported == "en" && bundle.developmentLocalization == "en", "Expected English fallback")
print("Unsupported languages → en (US English)")
