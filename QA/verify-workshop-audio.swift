import AVFoundation
import Foundation

private struct AudioCheckFailure: Error, CustomStringConvertible {
    let description: String
}

@main
struct VerifyWorkshopAudio {
    static func main() throws {
        let arguments = CommandLine.arguments
        try check(arguments.count == 3, "Pass the source audio directory and the built app's WorkshopAudio directory.")
        let source = URL(fileURLWithPath: arguments[1], isDirectory: true)
        let bundled = URL(fileURLWithPath: arguments[2], isDirectory: true)
        let expected = ["belt": 3087, "pack": 5292, "reject": 6836, "jam": 7497, "ship": 17199, "workshop": 264600]
        let listed = try FileManager.default.contentsOfDirectory(atPath: bundled.path)
        try check(Set(listed.filter { $0.hasSuffix(".wav") }) == Set(expected.keys.map { $0 + ".wav" }),
                  "Unexpected WAV inventory")

        var rmsByName: [String: Double] = [:]
        print("AVAudioFile offline PCM decode. Levels are digital dBFS. No playback engine is used.")
        for name in expected.keys.sorted() {
            let resource = name + ".wav"
            let url = bundled.appendingPathComponent(resource)
            let bundledData = try Data(contentsOf: url)
            let sourceData = try Data(contentsOf: source.appendingPathComponent(resource))
            try check(bundledData == sourceData, "\(name): bundled and source masters differ")

            let file = try AVAudioFile(forReading: url, commonFormat: .pcmFormatFloat32, interleaved: false)
            let format = file.processingFormat
            try check(file.fileFormat.streamDescription.pointee.mBitsPerChannel == 16 &&
                      format.sampleRate == 22050 && format.channelCount == 1, "\(name): unexpected WAV format")
            guard let frameCount = expected[name], file.length == frameCount,
                  let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length)) else {
                throw AudioCheckFailure(description: "\(name): frame count or buffer mismatch")
            }
            try file.read(into: buffer)
            guard buffer.frameLength == frameCount, let channel = buffer.floatChannelData?[0] else {
                throw AudioCheckFailure(description: "\(name): incomplete PCM decode")
            }
            let samples = UnsafeBufferPointer(start: channel, count: frameCount)
            let clipped = samples.filter { $0 <= -1 || $0 >= 32767 / 32768.0 }.count
            let samplePeak = peak(samples)
            let rms = sqrt(samples.reduce(0.0) { $0 + Double($1) * Double($1) } / Double(frameCount))
            rmsByName[name] = rms
            try check(samples.allSatisfy(\.isFinite) && clipped == 0 &&
                      decibels(samplePeak) <= -10 && decibels(samplePeak) >= -27,
                      "\(name): invalid sample data, clipping or unexpected peak")
            let head = peak(samples.prefix(22))
            let tail = peak(samples.suffix(22))
            try check(samples.first == 0 && samples.last == 0 && decibels(tail) <= -75,
                      "\(name): boundary samples or final millisecond are not quiet")
            if name == "workshop" {
                try check(decibels(head) <= -75, "The first millisecond of the music seam is not quiet")
            }
            print("\(resource) | \(frameCount) frames | peak \(level(samplePeak)) | RMS \(level(rms)) | clipped \(clipped) | first/last sample 0/0 | first/last 1 ms peak \(level(head)) / \(level(tail))")
        }

        guard let musicRMS = rmsByName.removeValue(forKey: "workshop") else {
            throw AudioCheckFailure(description: "Workshop loop RMS missing")
        }
        let cueGaps = rmsByName.values.map { decibels($0) - decibels(musicRMS) }.sorted()
        try check(cueGaps.allSatisfy { (6...14).contains($0) }, "Cue loudness outside the music-relative band")
        if let least = cueGaps.first, let most = cueGaps.last {
            print(String(format: "Cue RMS is %.2f to %.2f dB above music RMS.", least, most))
        }
        print("Loop seam step: 0 PCM units; both adjoining 1 ms windows below −75 dBFS peak.")

        for silent in [false, true] {
            let gate = WorkshopAudioGate(arguments: silent ? ["Sweet Factory", "-silent-qa"] : ["Sweet Factory"])
            for enabled in [false, true] {
                try check(gate.allowsPlayback(enabled: enabled) == (enabled && !silent), "Cue mute policy")
                for running in [false, true] {
                    try check(gate.allowsPlayback(enabled: enabled, active: running) ==
                              (enabled && running && !silent), "Music mute policy")
                }
            }
        }
        print("PASS: effect and music preference, music run/pause, and silent QA override (12 assertions).")
    }

    private static func check(_ condition: Bool, _ message: String) throws {
        guard condition else { throw AudioCheckFailure(description: message) }
    }

    private static func peak<S: Sequence>(_ values: S) -> Double where S.Element == Float {
        values.reduce(0) { max($0, Double(abs($1))) }
    }

    private static func decibels(_ amplitude: Double) -> Double { 20 * log10(amplitude) }

    private static func level(_ amplitude: Double) -> String {
        amplitude == 0 ? "digital silence" : String(format: "%.2f dBFS", decibels(amplitude))
    }
}
