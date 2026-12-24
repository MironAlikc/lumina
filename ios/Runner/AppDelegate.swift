import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OcrPlugin") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "lumina/ocr",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      OcrPlugin.handle(call, result: result)
    }
  }
}

enum OcrPlugin {
  static func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "recognize" else {
      result(FlutterMethodNotImplemented)
      return
    }

    guard
      let args = call.arguments as? [String: Any],
      let rawPath = args["path"] as? String,
      let image = image(from: rawPath),
      let cgImage = image.cgImage
    else {
      result("")
      return
    }

    DispatchQueue.global(qos: .userInitiated).async {
      let text = recognize(cgImage: cgImage)
      DispatchQueue.main.async {
        result(text)
      }
    }
  }

  private static func image(from path: String) -> UIImage? {
    let cleaned = path.replacingOccurrences(of: "file://", with: "")
    if let image = UIImage(contentsOfFile: cleaned) {
      return image
    }
    if let url = URL(string: path) {
      return UIImage(contentsOfFile: url.path)
    }
    return nil
  }

  private static func recognize(cgImage: CGImage) -> String {
    if let text = run(cgImage: cgImage, languages: ["uk-UA", "ru-RU", "en-US"]),
       !text.isEmpty {
      return text
    }
    return run(cgImage: cgImage, languages: nil) ?? ""
  }

  private static func run(cgImage: CGImage, languages: [String]?) -> String? {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    request.minimumTextHeight = 0.012
    if let languages {
      request.recognitionLanguages = languages
    }

    let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    do {
      try handler.perform([request])
      return joinRows(request.results ?? [])
    } catch {
      return nil
    }
  }

  /// Vision returns a receipt's name and price columns as separate blocks.
  /// Joins blocks that sit on the same printed row, left to right.
  private static func joinRows(_ observations: [VNRecognizedTextObservation]) -> String {
    var rows: [[VNRecognizedTextObservation]] = []
    for item in observations.sorted(by: { $0.boundingBox.midY > $1.boundingBox.midY }) {
      if let last = rows.last?.last,
         abs(last.boundingBox.midY - item.boundingBox.midY)
           < min(last.boundingBox.height, item.boundingBox.height) / 2 {
        rows[rows.count - 1].append(item)
      } else {
        rows.append([item])
      }
    }
    return rows
      .map { row in
        row.sorted { $0.boundingBox.minX < $1.boundingBox.minX }
          .compactMap { $0.topCandidates(1).first?.string }
          .joined(separator: " ")
      }
      .joined(separator: "\n")
  }
}
