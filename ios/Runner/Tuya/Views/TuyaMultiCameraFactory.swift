//
//  TuyaMultiCameraFactory.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 25/10/25.
//

import Flutter
import UIKit

/// Factory tạo ra các PlatformView cho nhiều camera
class TuyaMultiCameraFactory: NSObject, FlutterPlatformViewFactory {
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
        return TuyaMultiCameraView(frame: frame, viewIdentifier: viewId, arguments: args)
    }
    
    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}
