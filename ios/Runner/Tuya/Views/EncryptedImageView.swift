import Flutter
import Foundation
import ThingEncryptImage
import UIKit

final class EncryptedImageViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    return EncryptedImagePlatformView(frame: frame, viewId: viewId, args: args)
  }
}

final class EncryptedImagePlatformView: NSObject, FlutterPlatformView {
  private let imageView: UIImageView

  init(frame: CGRect, viewId: Int64, args: Any?) {
    self.imageView = UIImageView(frame: frame)
    self.imageView.contentMode = .scaleAspectFill
    self.imageView.clipsToBounds = true
    super.init()
    applyArgs(args)
  }

  func view() -> UIView {
    return imageView
  }

  private func applyArgs(_ args: Any?) {
    guard let params = args as? [String: Any] else { return }
    let url = params["url"] as? String
    let key = params["key"] as? String

    if let url = url {
      if let key = key, !key.isEmpty {
        print("🔐 [EncryptedImagePlatformView] Loading encrypted image")
        print("   - URL: \(url)")
        print("   - Key: \(key.prefix(6))...")

        // Use downloader manually to debug errors
        let downloader = ThingEncryptImageDownloader.sharedManager()
        downloader.downloadEncryptImage(withPath: url, encryptKey: key) { [weak self] image, _, _, _, error in
          if let error = error {
            print("❌ [EncryptedImagePlatformView] Download failed: \(error.localizedDescription)")
            // Fallback to placeholder if needed?
          } else if let image = image {
            print("✅ [EncryptedImagePlatformView] Download success")
            DispatchQueue.main.async {
              self?.imageView.image = image
            }
          } else {
            print("⚠️ [EncryptedImagePlatformView] Download finished but image is nil")
          }
        }
      } else {
        print("🖼️ [EncryptedImagePlatformView] Loading normal image: \(url)")
        if let u = URL(string: url) {
           // Use standard image loading or Tuya's helper if available
           imageView.thing_setImage(with: u, placeholderImage: nil)
        }
      }
    }
  }
}
