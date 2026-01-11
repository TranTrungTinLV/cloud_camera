//
//  TuyaCameraConnectionService.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 26/12/25.
//

import Foundation
import ThingSmartCameraKit
import UIKit

/// Service tập trung quản lý logic kết nối và preview camera
/// Đây là single source of truth cho tất cả camera connection operations
class TuyaCameraConnectionService {

    // MARK: - Singleton
    static let shared = TuyaCameraConnectionService()

    private init() {}

    // MARK: - Result Types
    enum ConnectionResult {
        case success(ThingSmartCameraType)
        case failure(Error)
    }

    enum ConnectionError: LocalizedError {
        case deviceNotFound
        case cameraCreationFailed
        case invalidP2PType

        var errorDescription: String? {
            switch self {
            case .deviceNotFound:
                return "Không tìm thấy thiết bị"
            case .cameraCreationFailed:
                return "Không thể tạo camera instance"
            case .invalidP2PType:
                return "P2P type không hợp lệ"
            }
        }
    }

    // MARK: - Public Methods

    /// Kết nối camera với đầy đủ lifecycle và retry mechanism
    /// - Parameters:
    ///   - deviceId: ID của thiết bị camera
    ///   - delegate: ThingSmartCameraDelegate để nhận callbacks
    ///   - videoView: UIView để attach video (optional, có thể attach sau)
    ///   - maxRetries: Số lần thử lại tối đa (default: 3)
    ///   - completion: Callback với kết quả kết nối
    func connectCamera(
        deviceId: String,
        delegate: ThingSmartCameraDelegate,
        videoView: UIView? = nil,
        maxRetries: Int = 3,
        completion: @escaping (ConnectionResult) -> Void
    ) {
        connectCameraWithRetry(
            deviceId: deviceId,
            delegate: delegate,
            videoView: videoView,
            retryCount: 0,
            maxRetries: maxRetries,
            completion: completion
        )
    }

    // MARK: - Private Connection Methods

    /// Internal method với retry logic
    private func connectCameraWithRetry(
        deviceId: String,
        delegate: ThingSmartCameraDelegate,
        videoView: UIView?,
        retryCount: Int,
        maxRetries: Int,
        completion: @escaping (ConnectionResult) -> Void
    ) {
        // 1. Lấy device từ SDK
        guard let device = ThingSmartDevice(deviceId: deviceId) else {
            completion(.failure(ConnectionError.deviceNotFound))
            return
        }

        // 2. Lấy p2pType (cực kỳ quan trọng cho kết nối đúng)
        let p2pType = (device.deviceModel.skills?["p2pType"] as? NSNumber)?.intValue ?? 0

        // 3. Tạo Camera instance
        guard let camera = ThingSmartCameraFactory.camera(
            withP2PType: p2pType,
            deviceId: deviceId,
            delegate: delegate
        ) else {
            print("❌ [CameraConnectionService] Camera creation failed")

            // Retry nếu còn lần thử
            if retryCount < maxRetries {
                let delay = 1.0 * Double(retryCount + 1) // 1s, 2s, 3s

                DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                    self?.connectCameraWithRetry(
                        deviceId: deviceId,
                        delegate: delegate,
                        videoView: videoView,
                        retryCount: retryCount + 1,
                        maxRetries: maxRetries,
                        completion: completion
                    )
                }
                return
            }

            completion(.failure(ConnectionError.cameraCreationFailed))
            return
        }


        // 4. Cấu hình camera tối ưu
        camera.autoRender = true

        // 5. Bật Hardware Decode (Tăng tốc phần cứng - giảm lag CPU)
        if camera.responds(to: Selector(("enableHardwareDecode:"))) {
            camera.perform(Selector(("enableHardwareDecode:")), with: NSNumber(value: true))
        }

        // 🔧 Tối ưu hóa rendering: Một số version SDK có thuộc tính này để giảm lag
        if camera.responds(to: Selector(("setLowLatencyMode:"))) {
            camera.perform(Selector(("setLowLatencyMode:")), with: NSNumber(value: true))
        }

        // 🔧 CRITICAL FIX: Check wireless_awake (DP 149) TRƯỚC KHI connect cho camera 4G
        device.checkAndEnableWirelessAwake { [weak self] in
            guard let self = self else { return }

            // 🚀 OPTIMIZATION: Chọn connect mode phù hợp
            // Cho camera 4G, dùng .fromInternet để bỏ qua LAN discovery (nhanh hơn & ổn định hơn trên 4G)
            // Cho camera thường, dùng .auto
            let connectMode: ThingSmartCameraConnectMode = device.isWirelessAwakeSupported() ? .fromInternet : .auto

            print("🔌 [CameraConnectionService] Connecting with mode: \(connectMode.rawValue) (attempt \(retryCount + 1)/\(maxRetries + 1))")

            // 6. Bắt đầu kết nối P2P (SAU KHI wake-up)
            if camera.responds(to: Selector(("connectWithMode:"))) {
                camera.perform(
                    Selector(("connectWithMode:")),
                    with: NSNumber(value: connectMode.rawValue)
                )
            } else {
                // SDK cũ - sử dụng connect()
                camera.connect()
            }
        }

        // 7. Trả về camera instance ngay (connection sẽ diễn ra async)
        // Note: Delegate sẽ nhận callback cameraDidConnected hoặc cameraDisconnected
        completion(.success(camera))
    }

    /// Bắt đầu preview với retry logic
    /// - Parameters:
    ///   - deviceId: ID của thiết bị
    ///   - camera: Camera instance đã connected (và đã được wake-up)
    ///   - quality: Chất lượng video (standard/high)
    ///   - videoView: UIView để attach video (optional cho multi-lens)
    ///   - completion: Callback với kết quả
    func startPreview(
        deviceId: String,
        camera: ThingSmartCameraType,
        quality: ThingSmartCameraDefinition,
        videoView: UIView? = nil,
        completion: @escaping (Bool) -> Void
    ) {
        print("🎬 [CameraConnectionService] Starting preview for: \(deviceId)")

        // ✅ Không cần check wireless_awake nữa - đã check trong connectCamera()
        // Camera đã được wake-up và connected rồi, chỉ cần start preview
        performStartPreview(
            camera: camera,
            quality: quality,
            videoView: videoView,
            completion: completion
        )
    }

    /// Ngắt kết nối camera an toàn
    /// - Parameters:
    ///   - camera: Camera instance cần disconnect
    ///   - captureThumb: Có capture thumbnail trước khi disconnect không
    ///   - completion: Callback khi hoàn thành
    func disconnectCamera(
        camera: ThingSmartCameraType?,
        captureThumb: Bool = false,
        completion: (() -> Void)? = nil
    ) {
        guard let camera = camera else {
            completion?()
            return
        }

        print("🔌 [CameraConnectionService] Disconnecting camera...")

        // 1. Capture thumbnail nếu cần
        if captureThumb {
            // TODO: Implement thumbnail capture logic
            // Có thể extract từ TuyaCameraHandler.captureThumbnail()
        }

        // 2. Stop preview
        camera.stopPreview()

        // 3. Disconnect P2P
        camera.disConnect()

        print("✅ [CameraConnectionService] Disconnected")
        completion?()
    }

    // MARK: - Private Methods

    /// Thực hiện start preview (được gọi sau khi wireless_awake check xong)
    private func performStartPreview(
        camera: ThingSmartCameraType,
        quality: ThingSmartCameraDefinition,
        videoView: UIView?,
        completion: @escaping (Bool) -> Void
    ) {
        // 1. Start preview
        camera.startPreview(with: quality)

        // 2. Attach video view nếu có (với retry logic)
        if let view = videoView {
            attachVideoViewWithRetry(
                camera: camera,
                view: view,
                retryCount: 0,
                maxRetries: 3
            )
        }

        // 3. Return success
        // Note: Actual success sẽ được xác nhận qua delegate callback cameraDidBeginPreview
        completion(true)
    }

    /// Attach video view với retry mechanism
    private func attachVideoViewWithRetry(
        camera: ThingSmartCameraType,
        view: UIView,
        retryCount: Int,
        maxRetries: Int
    ) {
        // Delay một chút để đảm bảo videoView() đã sẵn sàng
        let delay = retryCount == 0 ? 0.2 : 0.5 * Double(retryCount)

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak camera, weak view] in
            guard let camera = camera, let view = view else { return }

            if let videoView = camera.videoView() {
                // Cleanup old views
                view.subviews.forEach { $0.removeFromSuperview() }

                // Add video view
                videoView.frame = view.bounds
                videoView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                videoView.backgroundColor = .clear
                view.addSubview(videoView)
                view.bringSubviewToFront(videoView)
                view.setNeedsLayout()
                view.layoutIfNeeded()

                print("✅ [CameraConnectionService] VideoView attached (retry: \(retryCount))")
            } else if retryCount < maxRetries {
                // Retry
                print("⚠️ [CameraConnectionService] VideoView not ready, retrying... (\(retryCount + 1)/\(maxRetries))")
                self.attachVideoViewWithRetry(
                    camera: camera,
                    view: view,
                    retryCount: retryCount + 1,
                    maxRetries: maxRetries
                )
            } else {
                print("❌ [CameraConnectionService] Failed to attach videoView after \(maxRetries) retries")
            }
        }
    }
}
