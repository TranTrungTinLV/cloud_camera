//
//  TuyaCloudPlaybackViewFactory.swift
//  Runner
//
//  Created for Cloud Playback Feature
//

import Flutter
import Foundation
import ThingSmartCameraKit

class TuyaCloudPlaybackViewFactory: NSObject, FlutterPlatformViewFactory {
    private var messenger: FlutterBinaryMessenger

    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        return TuyaCloudPlaybackView(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger
        )
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

class TuyaCloudVideoContainer: UIView {
    weak var videoView: UIView?
    weak var videoContentView: UIView?  // ✅ NEW: Content view layer

    override func layoutSubviews() {
        super.layoutSubviews()

        // Layout content view first
        if let contentView = videoContentView {
            contentView.frame = self.bounds
        }

        // Then layout video view within content view
        if let videoView = videoView, let contentView = videoContentView {
            videoView.frame = contentView.bounds
            // Force immediate layout update - critical for fullscreen transitions
            videoView.setNeedsLayout()
            videoView.layoutIfNeeded()
        }
    }
}

class TuyaCloudPlaybackView: NSObject, FlutterPlatformView {
    private var containerView: TuyaCloudVideoContainer
    private var videoContentView: UIView?  // ✅ NEW: Content view
    private var videoView: UIView?
    private var deviceId: String = ""
    private let cloudService = TuyaCloudPlaybackService.shared
    private var methodChannel: FlutterMethodChannel?

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        containerView = TuyaCloudVideoContainer(frame: frame)
        containerView.backgroundColor = .black
        super.init()

        // ✅ Setup content view layer (like TuyaPlaybackView)
        videoContentView = UIView(frame: containerView.bounds)
        videoContentView?.backgroundColor = .black
        videoContentView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        containerView.addSubview(videoContentView!)
        containerView.videoContentView = videoContentView

        if let arguments = args as? [String: Any],
           let devId = arguments["deviceId"] as? String {
            self.deviceId = devId
            // ✅ Call setup after a small delay to ensure cloud manager is ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.setupVideoView()
            }
        }

        // Setup method channel for view-specific commands
        if let messenger = messenger {
            methodChannel = FlutterMethodChannel(
                name: "tuya_cloud_playback_view_\(viewId)",
                binaryMessenger: messenger
            )
            methodChannel?.setMethodCallHandler { [weak self] call, result in
                self?.handleMethodCall(call, result: result)
            }
        }

        // Listen for app lifecycle
        setupNotifications()
    }

    func view() -> UIView {
        return containerView
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        videoView?.removeFromSuperview()
        print("🗑️ [CloudPlaybackView] Deinitialized for: \(deviceId)")
    }

    // MARK: - Private Methods

    private func setupVideoView() {
        guard !deviceId.isEmpty else { return }
        guard let videoContentView = videoContentView else {
            print("❌ [CloudPlaybackView] videoContentView is nil")
            return
        }

        let manager = cloudService.getOrCreateCloudManager(deviceId: deviceId)

        if let view = manager?.videoView() {
            // Remove from any previous superview to avoid crashes
            view.removeFromSuperview()

            // ✅ CRITICAL: Add to videoContentView, NOT containerView
            view.frame = videoContentView.bounds
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.backgroundColor = .black
            videoContentView.addSubview(view)

            self.videoView = view
            containerView.videoView = view // Start tracking for layout updates

            print("✅ [CloudPlaybackView] Video view attached to content view. Frame: \(view.frame)")
        } else {
            print("❌ [CloudPlaybackView] Failed to get video view for: \(deviceId)")
        }
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    @objc private func handleAppWillResignActive() {
        print("📱 [CloudPlaybackView] App will resign active - device: \(deviceId)")
    }

    @objc private func handleAppDidBecomeActive() {
        print("📱 [CloudPlaybackView] App did become active - device: \(deviceId)")
        // Refresh video view if needed
        if videoView?.superview != videoContentView {
            setupVideoView()
        }
    }

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "refreshView":
            // ✅ CRITICAL: Force complete layout update (especially for exit fullscreen)
            DispatchQueue.main.async {
                // Force container layout
                self.containerView.setNeedsLayout()
                self.containerView.layoutIfNeeded()

                // Force content view layout
                if let contentView = self.videoContentView {
                    contentView.setNeedsLayout()
                    contentView.layoutIfNeeded()
                }

                // Force video view layout
                if let videoView = self.videoView {
                    videoView.setNeedsLayout()
                    videoView.layoutIfNeeded()
                    print("✅ [CloudPlaybackView] Forced layout refresh - video frame: \(videoView.frame)")
                }

                result(["success": true])
            }

        case "setFrame":
            if let args = call.arguments as? [String: Any],
               let width = args["width"] as? Double,
               let height = args["height"] as? Double {
                let newFrame = CGRect(x: 0, y: 0, width: width, height: height)
                containerView.frame = newFrame
                videoView?.frame = containerView.bounds

                print("📏 [CloudPlaybackView] setFrame called: \(width)x\(height)")
                result(["success": true])
            } else {
                result(FlutterError(code: "INVALID_ARGS", message: "width and height required", details: nil))
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
