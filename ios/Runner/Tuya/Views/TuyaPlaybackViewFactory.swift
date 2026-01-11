//
//  TuyaPlaybackView.swift - OPTIMIZED VERSION
//  Runner
//
//  Optimized zoom and pan functionality
//

import Flutter
import Foundation
import ThingSmartCameraKit
import UIKit

// MARK: - TuyaPlaybackViewFactory
class TuyaPlaybackViewFactory: NSObject, FlutterPlatformViewFactory {
  private var messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    let view = TuyaPlaybackView(frame: frame, viewId: viewId, messenger: messenger, args: args)
    return view
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

// MARK: - TuyaPlaybackView
class TuyaPlaybackView: NSObject, FlutterPlatformView {
  private var _view: UIView
  private var _messenger: FlutterBinaryMessenger
  private var _viewId: Int64
  private var _camera: ThingSmartCameraType?
  private var _deviceId: String?
  private var _selectedDate: (year: Int, month: Int, day: Int)?
  private var _playbackSegments: [[String: Any]] = []
  private var _currentSegmentIndex: Int = 0

  // UI Components
  private var _videoView: UIView?
  private var _videoContentView: UIView?  // Container cho video thực tế để zoom/pan
  private var _statusLabel: UILabel?
  private var _activityIndicator: UIActivityIndicatorView?
  private var _errorLabel: UILabel?

  // State
  private var _isConnected = false
  private var _isPlaybackActive = false
  private var _hasVideoData = false
  private var _isDisposed = false
  private var _autoStart: Bool = false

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

  init(frame: CGRect, viewId: Int64, messenger: FlutterBinaryMessenger, args: Any?) {
    _view = UIView(frame: frame)
    _messenger = messenger
    _viewId = viewId

    super.init()

    setupUI()
    parseArguments(args)
    setupCamera()
    subscribeToServiceEvents()
  }

  deinit {
    cleanupCamera()
  }

  private func cleanupCamera() {
    guard !_isDisposed else { return }
    _isDisposed = true

    NotificationCenter.default.removeObserver(self)

    if _isPlaybackActive {
      _camera?.stopPlayback()
      _isPlaybackActive = false
    }

    if _isConnected {
      _camera?.disConnect()
      _isConnected = false
    }

    _camera = nil
    _videoView = nil
    _videoContentView = nil
    _statusLabel = nil
    _activityIndicator = nil
    _errorLabel = nil
  }

  func view() -> UIView {
    return _view
  }

  // MARK: - Setup Methods

  private func setupUI() {
    _view.backgroundColor = UIColor.black

    // ✅ OPTIMIZED: Video container với clipsToBounds
    _videoView = UIView(frame: _view.bounds)
    _videoView?.backgroundColor = UIColor.black
    _videoView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    _videoView?.clipsToBounds = true  // Quan trọng để không pan ra ngoài
    _view.addSubview(_videoView!)

    // ✅ NEW: Content view để zoom/pan
    _videoContentView = UIView(frame: _videoView!.bounds)
    _videoContentView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    _videoView?.addSubview(_videoContentView!)

    // Activity indicator
    _activityIndicator = UIActivityIndicatorView(style: .large)
    _activityIndicator?.color = UIColor.white
    _activityIndicator?.center = _view.center
    _activityIndicator?.autoresizingMask = [
      .flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin,
    ]
    _view.addSubview(_activityIndicator!)

    // Status label
    _statusLabel = UILabel()
    _statusLabel?.textColor = UIColor.white
    _statusLabel?.textAlignment = .center
    _statusLabel?.font = UIFont.systemFont(ofSize: 14)
    _statusLabel?.numberOfLines = 0
    _statusLabel?.translatesAutoresizingMaskIntoConstraints = false
    _view.addSubview(_statusLabel!)

    NSLayoutConstraint.activate([
      _statusLabel!.centerXAnchor.constraint(equalTo: _view.centerXAnchor),
      _statusLabel!.centerYAnchor.constraint(equalTo: _view.centerYAnchor, constant: 30),
      _statusLabel!.leadingAnchor.constraint(
        greaterThanOrEqualTo: _view.leadingAnchor, constant: 20),
      _statusLabel!.trailingAnchor.constraint(
        lessThanOrEqualTo: _view.trailingAnchor, constant: -20),
    ])

    // Error label
    _errorLabel = UILabel()
    _errorLabel?.textColor = UIColor.red
    _errorLabel?.textAlignment = .center
    _errorLabel?.font = UIFont.systemFont(ofSize: 12)
    _errorLabel?.numberOfLines = 0
    _errorLabel?.isHidden = true
    _errorLabel?.translatesAutoresizingMaskIntoConstraints = false
    _view.addSubview(_errorLabel!)

    NSLayoutConstraint.activate([
      _errorLabel!.centerXAnchor.constraint(equalTo: _view.centerXAnchor),
      _errorLabel!.bottomAnchor.constraint(equalTo: _view.bottomAnchor, constant: -20),
      _errorLabel!.leadingAnchor.constraint(
        greaterThanOrEqualTo: _view.leadingAnchor, constant: 20),
      _errorLabel!.trailingAnchor.constraint(
        lessThanOrEqualTo: _view.trailingAnchor, constant: -20),
    ])
  }

  private func parseArguments(_ args: Any?) {
    guard let arguments = args as? [String: Any] else { return }
    print("🏗️ [PlaybackView] nhân params từ flutter ")
    _deviceId = arguments["devId"] as? String

    if let year = arguments["year"] as? Int,
      let month = arguments["month"] as? Int,
      let day = arguments["day"] as? Int
    {
      _selectedDate = (year: year, month: month, day: day)
    }

    _autoStart = arguments["autoStart"] as? Bool ?? false
  }

  private func setupCamera() {
    guard let deviceId = _deviceId else { return }
    createCameraInstance(deviceId: deviceId)
  }

  private func createCameraInstance(deviceId: String) {
    if let existing = TuyaPlaybackService.shared.getCameraInstance(deviceId: deviceId) {
      _camera = existing
    } else {
      guard let device = ThingSmartDevice(deviceId: deviceId) else { return }
      let p2pType = (device.deviceModel.skills?["p2pType"] as? NSNumber)?.intValue ?? 0
      guard
        let newCamera = ThingSmartCameraFactory.camera(
          withP2PType: p2pType,
          deviceId: deviceId,
          delegate: nil
        )
      else { return }

      TuyaPlaybackService.shared.registerCameraInstance(newCamera, forDeviceId: deviceId)
      _camera = newCamera
    }

    guard let camera = _camera else { return }
    camera.autoRender = true
    camera.delegate = TuyaPlaybackService.shared
    camera.connect?(with: .auto)
  }

  private func setupCameraView() {
    guard let camera = _camera,
      let videoContentView = _videoContentView
    else { return }

    DispatchQueue.main.async {
      videoContentView.subviews.forEach { $0.removeFromSuperview() }

      if let cameraVideoView = camera.videoView() {
        cameraVideoView.frame = videoContentView.bounds
        cameraVideoView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        videoContentView.addSubview(cameraVideoView)

        // ✅ Setup gestures on videoContentView instead of cameraVideoView
        self.setupGestures()

        print("✅ [PlaybackView] Camera video view added successfully")
      } else {
        print("❌ [PlaybackView] Camera video view is nil")
      }
    }
  }

  private func updateUI(status: String, isError: Bool = false) {
    DispatchQueue.main.async {
      if isError {
        self._statusLabel?.isHidden = true
        self._activityIndicator?.stopAnimating()
        self._errorLabel?.text = status
        self._errorLabel?.isHidden = false
      } else {
        self._errorLabel?.isHidden = true
        self._statusLabel?.text = status
        self._statusLabel?.isHidden = false

        if status.contains("Connecting") || status.contains("Loading") {
          self._activityIndicator?.startAnimating()
        } else {
          self._activityIndicator?.stopAnimating()
        }
      }
    }
  }

  private func hideAllStatusUI() {
    DispatchQueue.main.async {
      self._statusLabel?.isHidden = true
      self._errorLabel?.isHidden = true
      self._activityIndicator?.stopAnimating()
    }
  }

  // MARK: - Playback Control Methods

  private func startAutoPlayback() {
    guard let camera = _camera, let date = _selectedDate else { return }
    camera.queryRecordTimeSlice(
      withYear: UInt(date.year),
      month: UInt(date.month),
      day: UInt(date.day)
    )
  }

  private func playFirstSegment() {
    guard let camera = _camera, !_playbackSegments.isEmpty else { return }

    let firstSegment = _playbackSegments[0]
    guard let startTime = firstSegment["startTime"] as? Int,
      let endTime = firstSegment["endTime"] as? Int
    else { return }

    camera.startPlayback(startTime, startTime: startTime, stopTime: endTime)
  }

  private func playSegment(at index: Int) {
    guard let camera = _camera,
      !_playbackSegments.isEmpty,
      index >= 0, index < _playbackSegments.count
    else { return }

    let segment = _playbackSegments[index]

    guard let startTime = segment["startTime"] as? Int,
      let endTime = segment["endTime"] as? Int
    else { return }

    if let deviceId = _deviceId, let selectedDate = _selectedDate {
      let calendar = Calendar.current
      let dateComponents = DateComponents(
        year: selectedDate.year,
        month: selectedDate.month,
        day: selectedDate.day,
        hour: 0,
        minute: 0,
        second: 0
      )
      let dayStartDate = calendar.date(from: dateComponents) ?? Date()
      let zeroClock = Int(dayStartDate.timeIntervalSince1970)

      TuyaPlaybackService.shared.setupProgressTracking(
        deviceId: deviceId,
        startTime: startTime,
        zeroClock: zeroClock
      )
    }

    camera.startPlayback(startTime, startTime: startTime, stopTime: endTime)
  }
}

// MARK: - Service Communication
extension TuyaPlaybackView {

  private func subscribeToServiceEvents() {
    guard let deviceId = _deviceId else { return }

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleCameraConnectedNotification(_:)),
      name: Notification.Name("CameraConnected_\(deviceId)"),
      object: nil
    )

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handlePlaybackSegmentsNotification(_:)),
      name: Notification.Name("PlaybackSegments_\(deviceId)"),
      object: nil
    )

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handlePlaybackStartedNotification(_:)),
      name: Notification.Name("PlaybackStarted_\(deviceId)"),
      object: nil
    )

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handlePlaybackFinishedNotification(_:)),
      name: Notification.Name("PlaybackFinished_\(deviceId)"),
      object: nil
    )
  }

  @objc private func handleCameraConnectedNotification(_ notification: Notification) {
    DispatchQueue.main.async {
      self.handleCameraConnected()
    }
  }

  @objc private func handlePlaybackSegmentsNotification(_ notification: Notification) {
    guard let segments = notification.userInfo?["segments"] as? [[String: Any]] else { return }
    DispatchQueue.main.async {
      self.handlePlaybackSegments(segments)
    }
  }

  @objc private func handlePlaybackStartedNotification(_ notification: Notification) {
    DispatchQueue.main.async {
      self.handlePlaybackStarted()
    }
  }

  @objc private func handlePlaybackFinishedNotification(_ notification: Notification) {
    DispatchQueue.main.async {
      self.handlePlaybackFinished()
    }
  }

  func handlePlaybackSegments(_ segments: [[String: Any]]) {
    _playbackSegments = segments
    _currentSegmentIndex = 0

    if _playbackSegments.isEmpty {
      updateUI(status: "No recordings found for this date", isError: true)
    } else {
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
        self.playSegment(at: self._currentSegmentIndex)
      }
    }
  }

  func handleCameraConnected() {
    _isConnected = true
    setupCameraView()

    if _autoStart {
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
        self.startAutoPlayback()
      }
    }
  }

  func handlePlaybackStarted() {
    _isPlaybackActive = true
    hideAllStatusUI()
  }

  func handlePlaybackFinished() {
    _isPlaybackActive = false
    _currentSegmentIndex += 1

    if _currentSegmentIndex < _playbackSegments.count {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        self.playSegment(at: self._currentSegmentIndex)
      }
    } else {
      updateUI(status: "ended...")
    }
  }
}

// MARK: - ✅ OPTIMIZED Zoom & Pan Implementation
extension TuyaPlaybackView {

  private func setupGestures() {
    guard let contentView = _videoContentView else { return }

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

    // ✅ Double tap to reset zoom
    let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
    doubleTap.numberOfTapsRequired = 2
    contentView.addGestureRecognizer(doubleTap)
    doubleTapGestureRecognizer = doubleTap

    contentView.isUserInteractionEnabled = true

    print("✅ [PlaybackView] Gestures setup completed")
  }

  // ✅ OPTIMIZED: Pinch handler
  @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
    guard let view = gesture.view else { return }

    switch gesture.state {
    case .began:
      lastScale = currentScale

    case .changed:
      // Calculate new scale
      let newScale = lastScale * gesture.scale
      currentScale = min(max(newScale, minZoomScale), maxZoomScale)

      // Apply transform
      updateTransform(for: view, animated: false)

    case .ended, .cancelled:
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

  // ✅ NEW: Double tap to reset
  @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
    guard gesture.state == .ended else { return }

    if currentScale > minZoomScale {
      // Reset zoom if zoomed in
      resetZoom(animated: true)
    } else {
      // Zoom to 2x at tap location if not zoomed
      guard let view = gesture.view else { return }
      let tapPoint = gesture.location(in: view)
      zoomToPoint(tapPoint, scale: 2.0, in: view, animated: true)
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
    guard let view = _videoContentView else { return }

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
  }
}

// MARK: - UIGestureRecognizerDelegate
extension TuyaPlaybackView: UIGestureRecognizerDelegate {

  func gestureRecognizer(
    _ gestureRecognizer: UIGestureRecognizer,
    shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
  ) -> Bool {
    // Allow pinch and pan to work together
    return true
  }
}
