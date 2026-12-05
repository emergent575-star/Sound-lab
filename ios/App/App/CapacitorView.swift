import SwiftUI
import AVFoundation
import Capacitor

public struct CapacitorView: UIViewControllerRepresentable {
    public func makeUIViewController(context: Context) -> CAPBridgeViewController {
        SoundLabViewController()
    }

    public func updateUIViewController(_ vc: CAPBridgeViewController, context: Context) {}
}

/// Registers the app's own native helpers with the Capacitor bridge.
class SoundLabViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(MediaToolsPlugin())
    }
}

/// Pulls the sound out of a video file (for example an iPhone .mov) into an .m4a
/// that WebKit's decodeAudioData can always read.
@objc(MediaToolsPlugin)
public class MediaToolsPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "MediaToolsPlugin"
    public let jsName = "MediaTools"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "extractAudio", returnType: CAPPluginReturnPromise)
    ]

    @objc func extractAudio(_ call: CAPPluginCall) {
        guard let path = call.getString("path"), let input = URL(string: path) else {
            call.reject("Missing file path")
            return
        }
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("soundlab-\(UUID().uuidString).m4a")
        let asset = AVURLAsset(url: input)
        guard let session = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            call.reject("This video can't be converted")
            return
        }
        if #available(iOS 18.0, *) {
            Task {
                do {
                    try await session.export(to: output, as: .m4a)
                    call.resolve(["path": output.absoluteString])
                } catch {
                    call.reject("Couldn't read the sound in this video: \(error.localizedDescription)")
                }
            }
        } else {
            session.outputURL = output
            session.outputFileType = .m4a
            session.exportAsynchronously {
                if session.status == .completed {
                    call.resolve(["path": output.absoluteString])
                } else {
                    call.reject("Couldn't read the sound in this video: \(session.error?.localizedDescription ?? "unknown error")")
                }
            }
        }
    }
}
