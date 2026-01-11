//
//  PushManagementService.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 1/10/25.
//

import Foundation
#if canImport(ThingSmartBaseKit)
  import ThingSmartBaseKit

  class TuyaPushMessageService: NSObject {

    override init() {
      super.init()
    }

    // MARK: — Main push switch
    func getPushStatus(completion: @escaping (Bool, Error?) -> Void) {
        ThingSmartSDK.sharedInstance().getPushStatus(success: { enabled in
        completion(enabled, nil)
      }, failure: { error in
        completion(false, error)
      })
    }

    func setPushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      ThingSmartSDK.sharedInstance().setPushStatusWithStatus(enable, success: {
        completion(nil)
      }, failure: { error in
        completion(error)
      })
    }

    // MARK: — Device alerts push
    func getDevicePushStatus(completion: @escaping (Bool, Error?) -> Void) {
        ThingSmartSDK.sharedInstance().getDevicePushStatus(success: { enabled in
        completion(enabled, nil)
      }, failure: { error in
        completion(false, error)
      })
    }

    func setDevicePushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      ThingSmartSDK.sharedInstance().setDevicePushStatusWithStauts(enable, success: {
        completion(nil)
      }, failure: { error in
        completion(error)
      })
    }

    // MARK: — Family / Home messages
    func getFamilyPushStatus(completion: @escaping (Bool, Error?) -> Void) {
        ThingSmartSDK.sharedInstance().getFamilyPushStatus(success: { enabled in
        completion(enabled, nil)
      }, failure: { error in
        completion(false, error)
      })
    }

    func setFamilyPushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      ThingSmartSDK.sharedInstance().setFamilyPushStatusWithStauts(enable, success: {
        completion(nil)
      }, failure: { error in
        completion(error)
      })
    }

    // MARK: - Marketing
    func getMarketingPushStatus(completion: @escaping (Bool, Error?) -> Void) {
        ThingSmartSDK.sharedInstance().getMarketingPushStatus(success: { enabled in
        completion(enabled, nil)
      }, failure: { error in
        completion(false, error)
      })
    }

    func setMarketingPushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      ThingSmartSDK.sharedInstance().setMarketingPushStatusWithStauts(enable, success: {
        completion(nil)
      }, failure: { error in
        completion(error)
      })
    }

    // MARK: - Notice (System)
    // "System" in UI likely maps to "Notice" in Tuya SDK
    func getNoticePushStatus(completion: @escaping (Bool, Error?) -> Void) {
        ThingSmartSDK.sharedInstance().getNoticePushStatus(success: { enabled in
        completion(enabled, nil)
      }, failure: { error in
        completion(false, error)
      })
    }

    func setNoticePushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      ThingSmartSDK.sharedInstance().setNoticePushStatusWithStauts(enable, success: {
        completion(nil)
      }, failure: { error in
        completion(error)
      })
    }
  }

#else
  // Fallback stubs nếu ThingSmartBaseKit không được import
  class TuyaPushMessageService: NSObject {
    func getPushStatus(completion: @escaping (Bool, Error?) -> Void) {
      completion(false, nil)
    }
    func setPushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      completion(nil)
    }
    func getDevicePushStatus(completion: @escaping (Bool, Error?) -> Void) {
      completion(false, nil)
    }
    func setDevicePushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      completion(nil)
    }
    func getFamilyPushStatus(completion: @escaping (Bool, Error?) -> Void) {
      completion(false, nil)
    }
    func setFamilyPushStatus(enable: Bool, completion: @escaping (Error?) -> Void) {
      completion(nil)
    }
  }
#endif
