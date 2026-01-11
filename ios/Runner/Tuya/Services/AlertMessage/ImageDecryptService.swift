import Foundation
import UIKit
import ThingSmartBaseKit
import ThingEncryptImage

class ImageDecryptService {
    static let shared = ImageDecryptService()
    private init() {}

    enum DecryptResult {
        case success(Data)
        case failure(Error)
    }

    /// Core: download & decrypt ảnh, trả về Data
    private func downloadAndDecrypt(url: String, key: String?, completion: @escaping (DecryptResult) -> Void) {
        print("🔑 [ImageDecryptService] Start decrypt")
        print("👉 URL: \(url)")
        if let k = key {
            print("👉 Key: \(k)")
        } else {
            print("👉 Key: nil")
        }

        let downloader = ThingEncryptImageDownloader.sharedManager()
        downloader.downloadEncryptImage(withPath: url, encryptKey: key) { image, _, _, _, error in
            if let error = error {
                print("❌ [ImageDecryptService] Decrypt failed: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }

            guard let img = image else {
                print("❌ [ImageDecryptService] Image nil sau khi decrypt")
                let err = NSError(
                    domain: "ImageDecryptService",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "Cannot decode image"]
                )
                completion(.failure(err))
                return
            }

            guard let data = img.pngData() else {
                print("❌ [ImageDecryptService] Không convert được UIImage -> PNG Data")
                let err = NSError(
                    domain: "ImageDecryptService",
                    code: -2,
                    userInfo: [NSLocalizedDescriptionKey: "Cannot convert UIImage to Data"]
                )
                completion(.failure(err))
                return
            }

            print("✅ [ImageDecryptService] Decrypt success, size = \(data.count) bytes")
            completion(.success(data))
        }
    }

    /// Giải mã và lưu vào file
    func downloadAndDecryptToFile(url: String, key: String?, completion: @escaping (Result<String, Error>) -> Void) {
        print("📂 [ImageDecryptService] downloadAndDecryptToFile")
        downloadAndDecrypt(url: url, key: key) { result in
            switch result {
            case .success(let data):
                let fileName = UUID().uuidString + ".png"
                let filePath = (NSTemporaryDirectory() as NSString).appendingPathComponent(fileName)
                do {
                    try data.write(to: URL(fileURLWithPath: filePath))
                    print("✅ [ImageDecryptService] File saved at: \(filePath)")
                    completion(.success(filePath))
                } catch {
                    print("❌ [ImageDecryptService] Failed to write file: \(error.localizedDescription)")
                    completion(.failure(error))
                }
            case .failure(let error):
                print("❌ [ImageDecryptService] Error in decryptToFile: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }

    /// Giải mã và trả về bytes (Uint8List cho Flutter)
    func downloadAndDecryptToBytes(url: String, key: String?, completion: @escaping (Result<Data, Error>) -> Void) {
        print("🧩 [ImageDecryptService] downloadAndDecryptToBytes")
        downloadAndDecrypt(url: url, key: key) { result in
            switch result {
            case .success(let data):
                print("✅ [ImageDecryptService] Return \(data.count) bytes cho Flutter")
                completion(.success(data))
            case .failure(let error):
                print("❌ [ImageDecryptService] Error in decryptToBytes: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }
}
