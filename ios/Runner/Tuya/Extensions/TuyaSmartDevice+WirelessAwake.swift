//
//  TuyaSmartDevice+WirelessAwake.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 26/12/25.
//

import ThingSmartCameraKit

extension ThingSmartDevice {

    /// Checks if the device supports "Wireless Awake" (DP 149) and ensures it is turned ON.
    /// This is critical for 4G/Cellular cameras to ensure the module is awake before streaming.
    ///
    /// - Parameter completion: Called when the check is done (whether skipped, succeeded, or failed).
    func checkAndEnableWirelessAwake(completion: @escaping () -> Void) {
        // 1. Check if DP 149 exists in the schema
        let dpId = "149"

        let hasWirelessAwakeDP = self.deviceModel.schemaArray?.contains(where: { schema in
            return schema.dpId == dpId
        }) ?? false

        guard hasWirelessAwakeDP else {
            completion()
            return
        }

        // 2. Check current status
        // DP 149: Boolean (true = Awake/ON, false = Sleep/OFF)
        let currentStatus = self.deviceModel.dps[dpId] as? Bool ?? false

        if currentStatus {
            completion()
        } else {
            // 3. Turn it ON
            self.publishDps([dpId: true], success: {
                 print("✅ [WirelessAwake] [\(self.devId ?? "")] Successfully turned ON.")
                 // 🔧 CRITICAL: Delay 1000ms để đảm bảo device thực sự wake up
                 DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                     print("✅ [WirelessAwake] [\(self.devId ?? "")] Wake-up delay completed.")
                     completion()
                 }
            }, failure: { (error) in
                print("❌ [WirelessAwake] [\(self.devId ?? "")] Failed to turn ON. Error: \(error?.localizedDescription ?? "Unknown")")
                // Even on failure, proceed to avoid blocking the user flow forever
                completion()
            })
        }
    }
    /// Returns true if the device supports "Wireless Awake" (DP 149).
    func isWirelessAwakeSupported() -> Bool {
        let dpId = "149"
        return self.deviceModel.schemaArray?.contains(where: { schema in
            return schema.dpId == dpId
        }) ?? false
    }
}
