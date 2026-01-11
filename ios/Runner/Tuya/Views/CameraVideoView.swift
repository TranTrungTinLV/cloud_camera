import Flutter
import ThingSmartCameraKit
import UIKit

class TuyaCameraViewFactory: NSObject, FlutterPlatformViewFactory {
  private var messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    return TuyaCameraView(
      frame: frame,
      viewIdentifier: viewId,
      arguments: args,
      binaryMessenger: messenger
    )
  }
}

class TuyaCameraView: NSObject, FlutterPlatformView {
  private var containerView: UIView
  private var videoContentView: UIView?  // ✅ OPTIMIZED: Container for zoom/pan
  private var deviceId: String?
  private var videoViewAdded = false
  private var hasNotifiedReady = false
  private var isSettingUp = false  // ✅ Prevent concurrent setup calls
  private weak var cachedVideoView: UIView?  // ✅ Cache video view reference

  // ✅ OPTIMIZED: Zoom & Pan properties
  private var currentScale: CGFloat = 1.0
  private var lastScale: CGFloat = 1.0
  private var currentOffset: CGPoint = .zero
  private var lastOffset: CGPoint = .zero

  private let minZoomScale: CGFloat = 1.0
  private let maxZoomScale: CGFloat = 4.0

  private var pinchGestureRecognizer: UIPinchGestureRecognizer?
  private var panGestureRecognizer: UIPanGestureRecognizer?
  private var doubleTapGestureRecognizer: UITapGestureRecognizer?

  init(
    frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?,
    binaryMessenger messenger: FlutterBinaryMessenger
  ) {
    let validFrame =
      frame.size.width > 0
      ? frame
      : CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 300)

    containerView = UIView(frame: validFrame)
    containerView.backgroundColor = .black
    containerView.clipsToBounds = true  // ✅ Prevent zoom from extending beyond bounds

    // ✅ OPTIMIZED: Create content view for zoom/pan
    videoContentView = UIView(frame: validFrame)
    videoContentView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    containerView.addSubview(videoContentView!)

    super.init()

    if let args = args as? [String: Any],
      let deviceId = args["devId"] as? String
    {
      self.deviceId = deviceId

      if let forceRecreate = args["forceRecreate"] as? Bool, forceRecreate {
        hasNotifiedReady = false
        videoViewAdded = false
        cachedVideoView = nil
      }
    }

    setupNotificationObservers()
    attemptSetupVideoView()
  }

  func view() -> UIView {
    return containerView
  }

  private func setupNotificationObservers() {
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleCameraConnected),
      name: .cameraConnected,
      object: nil
    )

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleStreamStarted),
      name: .cameraStreamStarted,
      object: nil
    )

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleDeviceIdAvailable),
      name: .deviceIdAvailable,
      object: nil
    )
  }

  @objc private func handleCameraConnected() {
    attemptSetupVideoView()
  }

  @objc private func handleStreamStarted() {
    attemptSetupVideoView()
  }

  @objc private func handleDeviceIdAvailable(_ notification: Notification) {
    if let deviceId = notification.object as? String {
      self.deviceId = deviceId
      attemptSetupVideoView()
    }
  }

  private func attemptSetupVideoView() {
    // ✅ Prevent concurrent setup calls
    guard !isSettingUp else { return }

    let currentDeviceId = deviceId ?? TuyaCameraPlugin.deviceId
    guard currentDeviceId != nil else {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        self.attemptSetupVideoView()
      }
      return
    }

    setupVideoViewWithRetry(containerView: containerView, retryCount: 0)
  }

  private func setupVideoViewWithRetry(containerView: UIView, retryCount: Int) {
    // ✅ Check if already setup and video view is still valid
    if videoViewAdded, let cachedView = cachedVideoView, cachedView.superview == containerView {
      return  // Already setup, skip
    }

    isSettingUp = true

    guard let camera = TuyaCameraPlugin.sharedCamera else {
      isSettingUp = false
      if retryCount < 3 {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
          self.setupVideoViewWithRetry(containerView: containerView, retryCount: retryCount + 1)
        }
      }
      return
    }

    guard let videoView = camera.videoView() else {
      isSettingUp = false
      if retryCount < 5 {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
          self.setupVideoViewWithRetry(containerView: containerView, retryCount: retryCount + 1)
        }
      }
      return
    }

    guard let contentView = videoContentView else {
      isSettingUp = false
      return
    }

    // ✅ Only detach if video view is in different parent
    if let superview = videoView.superview, superview !== contentView {
      videoView.removeFromSuperview()
    }

    // ✅ Clear content view only if needed
    if !contentView.subviews.contains(videoView) {
      contentView.subviews.forEach { $0.removeFromSuperview() }
    }

    // ✅ Configure video view (one-time setup)
    videoView.frame = contentView.bounds
    videoView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    videoView.backgroundColor = .clear

    if let videoRenderView = videoView as? (any ThingSmartVideoViewType) {
      videoRenderView.scaleToFill = true
    }

    // ✅ Add to content view if not already there
    if videoView.superview !== contentView {
      contentView.addSubview(videoView)
    }

    // ✅ Cache and mark as ready
    cachedVideoView = videoView
    videoViewAdded = true
    isSettingUp = false

    // ✅ Single layout pass (not 3-4 times!)
    videoView.frame = contentView.bounds
    contentView.layoutIfNeeded()

    // ✅ OPTIMIZED: Setup all gestures
    setupGestures()

    // ✅ Notify after short delay
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
      self.notifyVideoViewReady()
    }
  }

  // MARK: - OPTIMIZED: Zoom & Pan Gestures

  private func setupGestures() {
    guard let contentView = videoContentView else { return }

    // Remove existing gestures
    contentView.gestureRecognizers?.forEach { contentView.removeGestureRecognizer($0) }

    // ✅ Pinch gesture for zooming
    let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
    pinch.delegate = self
    contentView.addGestureRecognizer(pinch)
    pinchGestureRecognizer = pinch

    // ✅ Pan gesture for panning (1 or 2 fingers)
    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
    pan.delegate = self
    pan.minimumNumberOfTouches = 1
    pan.maximumNumberOfTouches = 2
    contentView.addGestureRecognizer(pan)
    panGestureRecognizer = pan

    // ✅ Double tap to reset/zoom
    let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
    doubleTap.numberOfTapsRequired = 2
    contentView.addGestureRecognizer(doubleTap)
    doubleTapGestureRecognizer = doubleTap

    contentView.isUserInteractionEnabled = true

    print("✅ [LiveView] Optimized gestures setup completed")
  }

  // ✅ OPTIMIZED: Pinch handler
  @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
    guard let view = gesture.view else { return }

    switch gesture.state {
    case .began:
      lastScale = currentScale
      print("🔍 [LiveView] Pinch began - scale: \(currentScale)")

    case .changed:
      // Calculate new scale
      let newScale = lastScale * gesture.scale
      currentScale = min(max(newScale, minZoomScale), maxZoomScale)

      // Apply transform
      updateTransform(for: view, animated: false)

    case .ended, .cancelled:
      print("🔍 [LiveView] Pinch ended - final scale: \(String(format: "%.2f", currentScale))")

      // Snap back if too close to min
      if currentScale < minZoomScale + 0.05 {
        resetZoom(animated: true)
      } else {
        // Constrain offset when zoom ends
        constrainOffset(for: view)
        updateTransform(for: view, animated: true)
      }

    default:
      break
    }
  }

  // ✅ OPTIMIZED: Pan handler
  @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
    guard let view = gesture.view else { return }

    // Only pan when zoomed in
    guard currentScale > minZoomScale else { return }

    switch gesture.state {
    case .began:
      lastOffset = currentOffset

    case .changed:
      let translation = gesture.translation(in: view.superview)
      currentOffset = CGPoint(
        x: lastOffset.x + translation.x,
        y: lastOffset.y + translation.y
      )

      // Apply transform
      updateTransform(for: view, animated: false)

    case .ended, .cancelled:
      // Constrain to bounds
      constrainOffset(for: view)
      updateTransform(for: view, animated: true)

    default:
      break
    }
  }

  // ✅ NEW: Double tap to reset or zoom
  @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
    guard gesture.state == .ended else { return }

    if currentScale > minZoomScale {
      // Reset zoom if zoomed in
      resetZoom(animated: true)
      print("🔄 [LiveView] Double tap - reset zoom")
    } else {
      // Zoom to 2x at tap location if not zoomed
      guard let view = gesture.view else { return }
      let tapPoint = gesture.location(in: view)
      zoomToPoint(tapPoint, scale: 2.0, in: view, animated: true)
      print("🔍 [LiveView] Double tap - zoom to 2x")
    }
  }

  // ✅ OPTIMIZED: Update transform with proper calculation
  private func updateTransform(for view: UIView, animated: Bool) {
    let transform = CGAffineTransform(scaleX: currentScale, y: currentScale)
      .translatedBy(x: currentOffset.x / currentScale, y: currentOffset.y / currentScale)

    if animated {
      UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseOut) {
        view.transform = transform
      }
    } else {
      view.transform = transform
    }
  }

  // ✅ OPTIMIZED: Constrain offset to prevent panning outside bounds
  private func constrainOffset(for view: UIView) {
    guard let containerView = view.superview else { return }

    // Calculate maximum allowed offset
    let scaledWidth = view.bounds.width * currentScale
    let scaledHeight = view.bounds.height * currentScale

    let maxOffsetX = max(0, (scaledWidth - containerView.bounds.width) / 2)
    let maxOffsetY = max(0, (scaledHeight - containerView.bounds.height) / 2)

    // Clamp offset
    currentOffset.x = min(max(currentOffset.x, -maxOffsetX), maxOffsetX)
    currentOffset.y = min(max(currentOffset.y, -maxOffsetY), maxOffsetY)
  }

  // ✅ NEW: Zoom to specific point
  private func zoomToPoint(_ point: CGPoint, scale: CGFloat, in view: UIView, animated: Bool) {
    guard let containerView = view.superview else { return }

    currentScale = min(max(scale, minZoomScale), maxZoomScale)

    // Calculate offset to center the tap point
    let containerCenter = CGPoint(
      x: containerView.bounds.midX,
      y: containerView.bounds.midY
    )

    let offsetX = (containerCenter.x - point.x) * currentScale
    let offsetY = (containerCenter.y - point.y) * currentScale

    currentOffset = CGPoint(x: offsetX, y: offsetY)

    // Constrain and apply
    constrainOffset(for: view)
    updateTransform(for: view, animated: animated)
  }

  // ✅ OPTIMIZED: Reset zoom with animation
  private func resetZoom(animated: Bool) {
    guard let view = videoContentView else { return }

    currentScale = minZoomScale
    currentOffset = .zero
    lastScale = minZoomScale
    lastOffset = .zero

    if animated {
      UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
        view.transform = .identity
      }
    } else {
      view.transform = .identity
    }

    print("🔄 [LiveView] Zoom reset to default")
  }

  // ✅ Debug method để track video view state
  private func debugVideoViewState() {
    guard let camera = TuyaCameraPlugin.sharedCamera else {
      print("[DEBUG] Camera instance is nil")
      return
    }

  }

  // ✅ Notify handler khi video view đã ready
  private func notifyVideoViewReady() {
    guard !hasNotifiedReady else { return }
    hasNotifiedReady = true

    // Debug video view state trước khi notify
    debugVideoViewState()

    // Tìm handler instance và notify
    if let appDelegate = UIApplication.shared.delegate,
      let handler = findCameraHandler()
    {
      print("[TuyaCameraView] 📢 Notifying handler that video view is ready")
      handler.notifyVideoViewReady()
    }
  }

  // Helper để tìm camera handler instance
  private func findCameraHandler() -> TuyaCameraHandler? {
    return TuyaCameraHandler.shared
  }

  private func addPlaceholderLabel(to view: UIView, text: String) {
    let label = UILabel()
    label.text = text
    label.textColor = .white
    label.textAlignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(label)

    NSLayoutConstraint.activate([
      label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
    ])
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }
}

// MARK: - UIGestureRecognizerDelegate

extension TuyaCameraView: UIGestureRecognizerDelegate {
  func gestureRecognizer(
    _ gestureRecognizer: UIGestureRecognizer,
    shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
  ) -> Bool {
    // Allow pinch gesture to work with other gestures
    return true
  }
}
extension TuyaCameraHandler {
  private static var _shared: TuyaCameraHandler?

  static var shared: TuyaCameraHandler? {
    return _shared
  }

  static func setShared(_ handler: TuyaCameraHandler) {
    _shared = handler
  }
}
