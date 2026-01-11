//
//  ThingMallManager.swift
//  Runner
//
//  Created by Camera App
//  Tuya H5 Mall UI BizBundle Manager
//

import Flutter
import Foundation
import ThingModuleServices
import ThingSmartBizCore
import UIKit

/// Custom Errors for Mall operations
enum MallError: LocalizedError {
  case serviceNotAvailable
  case userNotLoggedIn
  case invalidArguments
  case noRootViewController
  case notSupported
  case sdkError(String)
  case mallInfoEmpty

  var errorDescription: String? {
    switch self {
    case .serviceNotAvailable: return "Tuya Mall Service Protocol is not available."
    case .userNotLoggedIn: return "User is not logged in."
    case .invalidArguments: return "Invalid arguments provided to the method channel."
    case .noRootViewController: return "Cannot find the root view controller to present UI."
    case .notSupported: return "The requested page type is not supported by the current SDK."
    case .mallInfoEmpty: return "Mall info is empty or invalid."
    case let .sdkError(message): return "Tuya SDK Error: \(message)"
    }
  }
}

/// Manager class handling all native communication for Tuya Mall
class ThingMallManager: NSObject {

  // MARK: - Singleton
  static let shared = ThingMallManager()

  private override init() {
    super.init()
  }

  // MARK: - Dependencies
  private var mallImpl: ThingMallProtocol? {
    return ThingSmartBizCore.sharedInstance().service(of: ThingMallProtocol.self)
      as? ThingMallProtocol
  }

  private var isUserLoggedIn: Bool {
    return ThingSmartUser.sharedInstance().isLogin
  }

  // MARK: - Public Service Methods

  /// Request mall entrance - queries mall info from Tuya Cloud
  /// Uses cached info if available, otherwise fetches from server.
  func requestMallEntrance(completion: @escaping (Result<Void, Error>) -> Void) {
    guard isUserLoggedIn else {
      completion(.failure(MallError.userNotLoggedIn))
      return
    }

    guard let impl = mallImpl else {
      completion(.failure(MallError.serviceNotAvailable))
      return
    }

    // 1. Check Cache First
    if let cachedInfo = impl.cachedMallInfo() {
      let enableMall = cachedInfo.enableMall()
      print("[MallManager] requestMallEntrance: Using cached info. enableMall: \(enableMall)")
      completion(.success(()))
      return
    }

    // 2. Fetch if not cached
    print("[MallManager] requestMallEntrance: Fetching mall info...")
    impl.fetchMallInfo { mallInfo, error in
      if let error = error {
        print("[MallManager] requestMallEntrance failed: \(error.localizedDescription)")
        completion(.failure(MallError.sdkError(error.localizedDescription)))
        return
      }

      guard let mallInfo = mallInfo else {
        completion(.failure(MallError.mallInfoEmpty))
        return
      }

      let enableMall = mallInfo.enableMall()
      print("[MallManager] requestMallEntrance success. enableMall: \(enableMall)")
      completion(.success(()))
    }
  }

  /// Get mall home URL
  /// Uses cached info if available, otherwise fetches from server.
  func getMallHomeUrl(completion: @escaping (Result<String, Error>) -> Void) {
    print("[MallManager] Getting Mall Home URL...")

    guard isUserLoggedIn else {
      completion(.failure(MallError.userNotLoggedIn))
      return
    }

    guard let impl = mallImpl else {
      completion(.failure(MallError.serviceNotAvailable))
      return
    }

    // 1. Check Cache First
    if let cachedInfo = impl.cachedMallInfo(), let url = cachedInfo.mallURL(), !url.isEmpty {
        print("[MallManager] getMallHomeUrl: Using cached URL: \(url)")
        completion(.success(url))
        return
    }

    // 2. Fetch if not cached or empty URL
    print("[MallManager] getMallHomeUrl: Cache miss, fetching info...")
    impl.fetchMallInfo { mallInfo, error in
      if let error = error {
        print("[MallManager] getMallHomeUrl failed: \(error.localizedDescription)")
        completion(.failure(MallError.sdkError(error.localizedDescription)))
        return
      }

      guard let mallInfo = mallInfo else {
        print("[MallManager] getMallHomeUrl: No mall info available")
        completion(.failure(MallError.mallInfoEmpty))
        return
      }

      let mallURL = mallInfo.mallURL() ?? ""
      if mallURL.isEmpty {
        print("[MallManager] getMallHomeUrl: URL is empty")
        completion(.failure(MallError.mallInfoEmpty))
        return
      }

      print("[MallManager] getMallHomeUrl success: \(mallURL)")
      completion(.success(mallURL))
    }
  }

  /// Requests and presents a specific mall page using a full URL
  func presentMallPage(
    with urlString: String, from rootVC: UIViewController,
    completion: @escaping (Result<Bool, Error>) -> Void
  ) {
    print("[MallManager] Requesting and presenting Mall URL: \(urlString)")

    guard isUserLoggedIn else {
      completion(.failure(MallError.userNotLoggedIn))
      return
    }

    guard let impl = mallImpl else {
      completion(.failure(MallError.serviceNotAvailable))
      return
    }

    // Should we requestMallPage or requestMallPageWithUrl?
    // The user provided method takes a URL string, so we use requestMallPageWithUrl.
    impl.requestMallPage(withUrl: urlString) { viewController, error in
      if let error = error {
        print("[MallManager] requestMallPageWithUrl failed: \(error.localizedDescription)")
        completion(.failure(MallError.sdkError(error.localizedDescription)))
        return
      }

      guard let vc = viewController else {
        print("[MallManager] requestMallPageWithUrl returned nil view controller.")
        completion(.failure(MallError.sdkError("Nil view controller returned.")))
        return
      }

      // Mall pages must be wrapped in a UINavigationController for proper navigation/dismissal if needed,
      // though typically the SDK might handle its own nav stack, wrapping in NavVC is safer for presentation.
      let navController = UINavigationController(rootViewController: vc)
      navController.modalPresentationStyle = .fullScreen

      DispatchQueue.main.async {
        rootVC.present(navController, animated: true) {
          print("[MallManager] Mall URL presented successfully.")
          completion(.success(true))
        }
      }
    }
  }

  // MARK: - Method Channel Handler

  func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    // print("[Native] Received method call: \(call.method)")

    switch call.method {
    case "requestMallEntrance":
      handleRequestMallEntrance(result: result)
    case "getMallHomeUrl":
      handleGetMallHomeUrl(result: result)
    case "requestMallPageWithUrl":
      handleRequestMallPageWithUrl(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleRequestMallPageWithUrl(
    call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    guard let args = call.arguments as? [String: Any],
      let urlString = args["url"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGS", message: MallError.invalidArguments.localizedDescription,
          details: nil))
      return
    }

    guard let window = UIApplication.shared.keyWindow,
      let rootVC = window.rootViewController
    else {
      result(
        FlutterError(
          code: "NO_ROOT_VC", message: MallError.noRootViewController.localizedDescription,
          details: nil))
      return
    }

    presentMallPage(with: urlString, from: rootVC) { presentResult in
      switch presentResult {
      case .success:
        result(true)
      case let .failure(error):
        let nsError = error as NSError
        result(
          FlutterError(code: nsError.domain, message: nsError.localizedDescription, details: nil))
      }
    }
  }

  private func handleRequestMallEntrance(result: @escaping FlutterResult) {
    requestMallEntrance { entranceResult in
      switch entranceResult {
      case .success:
        result(nil)
      case let .failure(error):
        print("   ⚠️ Error: \(error.localizedDescription)")
        let nsError = error as NSError
        result(
          FlutterError(code: nsError.domain, message: nsError.localizedDescription, details: nil))
      }
    }
  }

  private func handleGetMallHomeUrl(result: @escaping FlutterResult) {
    getMallHomeUrl { urlResult in
      switch urlResult {
      case let .success(url):
        result(url)
      case let .failure(error):
        print("   ⚠️ Error: \(error.localizedDescription)")
        let nsError = error as NSError
        result(
          FlutterError(code: nsError.domain, message: nsError.localizedDescription, details: nil))
      }
    }
  }
}
