import AppKit
import AVFoundation
import Foundation
import Vision

func words(in image: CGImage) throws -> [String] {
    let recognizer = VNRecognizeTextRequest()
    recognizer.recognitionLevel = .accurate
    try VNImageRequestHandler(cgImage: image).perform([recognizer])
    return recognizer.results?.compactMap { $0.topCandidates(1).first?.string } ?? []
}

func readImage(_ file: String) -> CGImage? {
    guard let image = NSImage(contentsOfFile: file) else { return nil }
    var area = CGRect(origin: .zero, size: image.size)
    return image.cgImage(forProposedRect: &area, context: nil, hints: nil)
}

let args = Array(CommandLine.arguments.dropFirst())
if args.first == "--splash" {
    let asset = AVURLAsset(url: URL(fileURLWithPath: args[1]))
    let length = try await asset.load(.duration).seconds
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.requestedTimeToleranceBefore = .zero
    generator.requestedTimeToleranceAfter = .zero
    generator.maximumSize = CGSize(width: 720, height: 1280)
    let stop = min(length, Double(args[4]) ?? 12)
    var found = false
    for sample in stride(from: Double(args[3]) ?? 0, to: stop, by: 0.1) {
        let when = CMTime(seconds: sample, preferredTimescale: 600)
        guard let (screen, _) = try? await generator.image(at: when) else { continue }
        // The system launch has just one centered line, separate from the carousel header.
        let bounds = CGRect(x: 0, y: Double(screen.height) * 0.39, width: Double(screen.width), height: Double(screen.height) * 0.22)
        guard let center = screen.cropping(to: bounds), try words(in: center).contains("Sweet Factory") else { continue }
        let png = NSBitmapImageRep(cgImage: screen).representation(using: .png, properties: [:])!
        try png.write(to: URL(fileURLWithPath: args[2]))
        print("Sweet Factory at \(sample)s")
        found = true
        break
    }
    if !found { exit(1) }
} else {
    for file in args {
        guard let image = readImage(file) else { continue }
        let text = try words(in: image)
        let names = text.filter { $0.contains("Sweet Factory") }
        print("\(URL(fileURLWithPath: file).lastPathComponent): \(names.joined(separator: " | "))")
    }
}
