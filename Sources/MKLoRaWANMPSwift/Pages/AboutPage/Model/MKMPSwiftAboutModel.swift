//
//  MKMPSwiftAboutModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKMPAboutModel`）
public class MKMPSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW005-MP"
        // 与 OC 一致：取 App 的 CFBundleShortVersionString
        appVersionLabel = "APP Version:" + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKMPSwiftResource.icon(name: "mp_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKMPSwiftResource.icon(name: "mp_aboutBottomIcon")
    }
}
