//
//  MKMPSwiftUpdateModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKLoRaSwiftCommonModule

/// DFU 升级页面数据模型（对应 OC `MKMPUpdateModel`）
public class MKMPSwiftUpdateModel: MKLoRaSwiftUpdatePageProtocol {

    public init() {}

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKMPSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKMPSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        "mk_mp_startDfuProcessNotification"
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKMPSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_mp_centralDeallocNotification, object: nil)
    }
}
