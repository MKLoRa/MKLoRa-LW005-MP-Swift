//
//  MKMPSwiftBleSettingsModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Bluetooth Settings 页面数据模型（对应 OC `MKMPBleSettingsDataModel`）
public class MKMPSwiftBleSettingsModel {

    public var advName = ""

    public var advInterval = ""

    public var connectable = false

    public var needPassword = false

    /// Tx Power 档位索引
    public var txPower = 0

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlockWithMsg("Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readAdvInterval() {
                self.operationFailedBlockWithMsg("Read Adv Interval Error", block: failedBlock)
                return
            }
            if !self.readConnectable() {
                self.operationFailedBlockWithMsg("Read Connectable Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlockWithMsg("Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlockWithMsg("Read Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlockWithMsg("Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configAdvInterval() {
                self.operationFailedBlockWithMsg("Config Adv Interval Error", block: failedBlock)
                return
            }
            if !self.configConnectable() {
                self.operationFailedBlockWithMsg("Config Connectable Error", block: failedBlock)
                return
            }
            if !self.configNeedPassword() {
                self.operationFailedBlockWithMsg("Config Need Password Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlockWithMsg("Config Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAdvName() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readDeviceName(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.advName = result.mk_stringValue(forKey: "deviceName", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvName() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readAdvInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.advInterval = result.mk_stringValue(forKey: "interval", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configAdvInterval(Int(advInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readConnectable() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readDeviceConnectable(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.connectable = result.mk_boolValue(forKey: "connectable", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configConnectable() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configConnectableStatus(connectable, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNeedPassword() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.needPassword = result.mk_boolValue(forKey: "need", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNeedPassword() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readTxPower(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.txPower = self.fetchTxPowerValueString(result.mk_stringValue(forKey: "txPower", default: "") ?? "")
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        let type = MKMPSwiftTxPower(rawValue: txPower) ?? .neg40dBm
        MKMPSwiftInterface.mp_configTxPower(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if advName.count > 16 {
            return false
        }
        let interval = Int(advInterval) ?? 0
        if !MKValid.isStringValid(advInterval) || interval < 1 || interval > 100 {
            return false
        }
        return true
    }

    private func fetchTxPowerValueString(_ content: String) -> Int {
        if content == "-40dBm" { return 0 }
        if content == "-20dBm" { return 1 }
        if content == "-16dBm" { return 2 }
        if content == "-12dBm" { return 3 }
        if content == "-8dBm" { return 4 }
        if content == "-4dBm" { return 5 }
        if content == "0dBm" { return 6 }
        if content == "3dBm" { return 7 }
        if content == "4dBm" { return 8 }
        return 0
    }
}
