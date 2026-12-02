import AVFoundation
import Foundation

guard CommandLine.arguments.count == 6 else {
    fatalError("Usage: swift trim-diorama-onboarding.swift RECORDING TIMESTAMP TEST_LOG OUTPUT TEST_LABEL")
}
let directory = URL(fileURLWithPath: CommandLine.arguments[1])
let videoStarted = try String(contentsOfFile: CommandLine.arguments[2], encoding: .utf8)
let log = try String(contentsOfFile: CommandLine.arguments[3], encoding: .utf8)
let output = URL(fileURLWithPath: CommandLine.arguments[4])
let test = CommandLine.arguments[5]
let expression = try NSRegularExpression(
    pattern: #"Start Test at (\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d+)"#
)
let completion = try NSRegularExpression(pattern: #"\((\d+\.\d+) seconds\)\."#)
let lines = log.components(separatedBy: .newlines)
guard let testStart = lines.firstIndex(where: { $0.contains(test + "]") && $0.contains("started.") }),
      let testEnd = lines[testStart...].firstIndex(where: {
          $0.contains(test + "]") && ($0.contains("passed (") || $0.contains("failed ("))
      }),
      let dateLine = lines[testStart...testEnd].first(where: { $0.contains("Start Test at") }),
      let dateMatch = expression.firstMatch(in: dateLine, range: NSRange(dateLine.startIndex..., in: dateLine)),
      let dateRange = Range(dateMatch.range(at: 1), in: dateLine),
      let durationMatch = completion.firstMatch(in: lines[testEnd], range: NSRange(lines[testEnd].startIndex..., in: lines[testEnd])),
      let durationRange = Range(durationMatch.range(at: 1), in: lines[testEnd]),
      let duration = Double(lines[testEnd][durationRange]),
      let timecode = Double(videoStarted.trimmingCharacters(in: .whitespacesAndNewlines)) else {
    fatalError("Couldn't find timestamps for \(test)")
}
let formatter = DateFormatter()
formatter.locale = Locale(identifier: "en_US_POSIX")
formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
guard let startDate = formatter.date(from: String(dateLine[dateRange])) else {
    fatalError("Couldn't read the test timestamp")
}
let asset = AVURLAsset(url: directory)
let videoLength = try await asset.load(.duration).seconds
let start = max(0, startDate.timeIntervalSince1970 - timecode)
let length = min(videoLength - start, duration)
guard length > 2, let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPreset1280x720) else {
    fatalError("Onboarding recording does not cover the expected interval")
}
exporter.timeRange = CMTimeRange(
    start: CMTime(seconds: start, preferredTimescale: 600),
    duration: CMTime(seconds: length, preferredTimescale: 600)
)
try await exporter.export(to: output, as: .mp4)
print("Exported \(String(format: "%.1f", length)) seconds of live simulator footage")
