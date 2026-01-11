//
//  TuyaDeviceSharingUIHandler.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 19/9/25.
//

//
//  TuyaDeviceSharingUIHandler.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 2025-09-19.
//

import Flutter
import ThingSmartDeviceKit
import UIKit

@objc class TuyaDeviceSharingUIHandler: NSObject, FlutterPlugin, FlutterStreamHandler {

  private var eventSink: FlutterEventSink?

  // MARK: - Plugin Registration
  static func register(with registrar: FlutterPluginRegistrar) {
    let methodChannel = FlutterMethodChannel(
      name: "tuya_device_sharing_ui",
      binaryMessenger: registrar.messenger()
    )
    let eventChannel = FlutterEventChannel(
      name: "tuya_device_sharing_ui_event",
      binaryMessenger: registrar.messenger()
    )
    let instance = TuyaDeviceSharingUIHandler()
    registrar.addMethodCallDelegate(instance, channel: methodChannel)
    eventChannel.setStreamHandler(instance)
  }

  // MARK: - Flutter Method Call Handler
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "showDeviceSharingUI":
      showDeviceSharingUI(call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Show Device Sharing UI
  private func showDeviceSharingUI(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    print("🔄 TuyaDeviceSharingUIHandler: showDeviceSharingUI called")

    guard let args = call.arguments as? [String: Any],
      let deviceId = args["deviceId"] as? String
    else {
      print("❌ Missing deviceId argument")
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS", message: "Device ID missing",
          details: nil))
      return
    }

    print("✅ Device ID: \(deviceId)")

    // Get the root view controller
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
      let window = windowScene.windows.first,
      let rootViewController = window.rootViewController
    else {
      print("❌ Could not get root view controller")
      result(
        FlutterError(
          code: "NO_ROOT_VC", message: "Could not get root view controller",
          details: nil))
      return
    }

    // Get navigation controller
    let navigationController: UINavigationController
    if let navController = rootViewController as? UINavigationController {
      navigationController = navController
    } else if let navController = rootViewController.navigationController {
      navigationController = navController
    } else {
      // Create a new navigation controller if needed
      let shareVC = DeviceSharingViewController(deviceId: deviceId)
      shareVC.eventCallback = { [weak self] (eventType: String, info: [String: Any]?) in
        var eventData: [String: Any] = ["event": eventType]
        if let info = info {
          eventData["info"] = info
        }
        self?.eventSink?(eventData)
      }

      let newNavController = UINavigationController(rootViewController: shareVC)
      rootViewController.present(newNavController, animated: true)
      result("success")
      return
    }

    // Create a custom sharing view controller using ThingSmartDeviceKit APIs
    let shareVC = DeviceSharingViewController(deviceId: deviceId)
    shareVC.eventCallback = { [weak self] (eventType: String, info: [String: Any]?) in
      var eventData: [String: Any] = ["event": eventType]
      if let info = info {
        eventData["info"] = info
      }
      self?.eventSink?(eventData)
    }

    // Present the sharing UI
    print("🚀 Presenting DeviceSharingViewController")
    navigationController.pushViewController(shareVC, animated: true)
    result("success")
  }

  // MARK: - Flutter Stream Handler
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }
}

// MARK: - Custom Device Sharing View Controller
class DeviceSharingViewController: UIViewController {
  private let deviceId: String
  var eventCallback: ((String, [String: Any]?) -> Void)?

  private var tableView: UITableView!
  private var sharingMembers: [[String: Any]] = []

  init(deviceId: String) {
    self.deviceId = deviceId
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    setupNavigationBar()
    loadSharingMembers()
  }

  private func setupNavigationBar() {
    title = "Device Sharing"

    // Add button
    navigationItem.rightBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .add,
      target: self,
      action: #selector(addShareMember)
    )

    // Close button (if presented modally)
    if navigationController?.viewControllers.first == self {
      navigationItem.leftBarButtonItem = UIBarButtonItem(
        barButtonSystemItem: .close,
        target: self,
        action: #selector(closeViewController)
      )
    }
  }

  private func setupUI() {
    view.backgroundColor = .systemBackground

    // Create table view
    tableView = UITableView(frame: .zero, style: .grouped)
    tableView.translatesAutoresizingMaskIntoConstraints = false
    tableView.delegate = self
    tableView.dataSource = self
    tableView.register(UITableViewCell.self, forCellReuseIdentifier: "SharingMemberCell")
    view.addSubview(tableView)

    // Add constraints
    NSLayoutConstraint.activate([
      tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])

    // Add empty state view
    setupEmptyStateView()
  }

  private func setupEmptyStateView() {
    let emptyView = UIView()
    emptyView.translatesAutoresizingMaskIntoConstraints = false

    let iconImageView = UIImageView(image: UIImage(systemName: "person.2.circle"))
    iconImageView.translatesAutoresizingMaskIntoConstraints = false
    iconImageView.tintColor = .systemGray
    iconImageView.contentMode = .scaleAspectFit

    let titleLabel = UILabel()
    titleLabel.text = "No Sharing Members"
    titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
    titleLabel.textColor = .systemGray
    titleLabel.textAlignment = .center
    titleLabel.translatesAutoresizingMaskIntoConstraints = false

    let subtitleLabel = UILabel()
    subtitleLabel.text = "Tap the + button to share this device with others"
    subtitleLabel.font = UIFont.systemFont(ofSize: 14)
    subtitleLabel.textColor = .systemGray2
    subtitleLabel.textAlignment = .center
    subtitleLabel.numberOfLines = 0
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

    emptyView.addSubview(iconImageView)
    emptyView.addSubview(titleLabel)
    emptyView.addSubview(subtitleLabel)

    NSLayoutConstraint.activate([
      iconImageView.centerXAnchor.constraint(equalTo: emptyView.centerXAnchor),
      iconImageView.centerYAnchor.constraint(equalTo: emptyView.centerYAnchor, constant: -40),
      iconImageView.widthAnchor.constraint(equalToConstant: 64),
      iconImageView.heightAnchor.constraint(equalToConstant: 64),

      titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 16),
      titleLabel.leadingAnchor.constraint(equalTo: emptyView.leadingAnchor, constant: 20),
      titleLabel.trailingAnchor.constraint(equalTo: emptyView.trailingAnchor, constant: -20),

      subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
      subtitleLabel.leadingAnchor.constraint(equalTo: emptyView.leadingAnchor, constant: 20),
      subtitleLabel.trailingAnchor.constraint(equalTo: emptyView.trailingAnchor, constant: -20),
    ])

    tableView.backgroundView = emptyView
  }

  private func loadSharingMembers() {
    print("📱 Loading sharing members for device: \(deviceId)")

    // TODO: Integrate with your existing DeviceSharingHandler to load real data
    // For now, show empty state
    sharingMembers = []

    DispatchQueue.main.async {
      self.tableView.reloadData()
      self.eventCallback?(
        "sharing_members_loaded", ["deviceId": self.deviceId, "count": self.sharingMembers.count])
    }
  }

  @objc private func addShareMember() {
    print("➕ Add share member tapped for device: \(deviceId)")

    let alert = UIAlertController(
      title: "Share Device", message: "Enter email address to share this device",
      preferredStyle: .alert)

    alert.addTextField { textField in
      textField.placeholder = "Email address"
      textField.keyboardType = .emailAddress
    }

    let shareAction = UIAlertAction(title: "Share", style: .default) { [weak self] _ in
      guard let email = alert.textFields?.first?.text, !email.isEmpty else { return }
      self?.shareDeviceWithEmail(email)
    }

    let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)

    alert.addAction(shareAction)
    alert.addAction(cancelAction)

    present(alert, animated: true)

    eventCallback?("add_share_member_requested", ["deviceId": deviceId])
  }

  private func shareDeviceWithEmail(_ email: String) {
    print("📧 Sharing device \(deviceId) with \(email)")

    // TODO: Implement actual sharing logic using DeviceSharingHandler
    // For now, just show success message

    let alert = UIAlertController(
      title: "Success", message: "Device shared with \(email)", preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "OK", style: .default))
    present(alert, animated: true)

    eventCallback?("device_shared", ["deviceId": deviceId, "email": email])
  }

  @objc private func closeViewController() {
    if let navController = navigationController, navController.viewControllers.count > 1 {
      navController.popViewController(animated: true)
    } else {
      dismiss(animated: true)
    }
  }
}

// MARK: - TableView DataSource & Delegate
extension DeviceSharingViewController: UITableViewDataSource, UITableViewDelegate {

  func numberOfSections(in tableView: UITableView) -> Int {
    return sharingMembers.isEmpty ? 0 : 1
  }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return sharingMembers.count
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: "SharingMemberCell", for: indexPath)

    let member = sharingMembers[indexPath.row]
    cell.textLabel?.text = member["name"] as? String ?? "Unknown"
    cell.detailTextLabel?.text = member["email"] as? String ?? ""
    cell.accessoryType = .disclosureIndicator

    return cell
  }

  func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    return "Shared Members"
  }

  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)

    let member = sharingMembers[indexPath.row]
    eventCallback?("member_selected", ["deviceId": deviceId, "member": member])
  }
}
