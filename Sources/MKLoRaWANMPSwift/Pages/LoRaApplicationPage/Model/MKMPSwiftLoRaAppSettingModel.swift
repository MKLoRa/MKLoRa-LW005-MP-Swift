//
//  MKMPSwiftLoRaAppSettingModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Application Settings 页面数据模型（对应 OC `MKMPLoRaAppSettingModel`）
public class MKMPSwiftLoRaAppSettingModel: MKLoRaSwiftApplicationPageProtocol {

    public var timeSyncInterval = ""

    public var checkInterval = ""

    private let readQueue = DispatchQueue(label: "LoRaAppSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    /// MP 没有 Message Type Settings 行
    public var hideMessageType: Bool {
        true
    }

    public var checkIntervalTitle: String {
        "Network Check Interval"
    }

    public var checkIntervalPlaceholder: String {
        "0~255"
    }

    public var checkIntervalUnit: String {
        "H"
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Read Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.readNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Read Network Check Interval Error", block: failedBlock)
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
            if !self.configTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Config Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.configNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Config Network Check Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTimeSyncInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanTimeSyncInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.timeSyncInterval = result.mk_stringValue(forKey: "interval", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeSyncInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configTimeSyncInterval(Int(timeSyncInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNetworkCheckInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanNetworkCheckInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.checkInterval = result.mk_stringValue(forKey: "interval", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNetworkCheckInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configLorawanNetworkCheckInterval(Int(checkInterval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "LoRaAppSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let timeSync = Int(timeSyncInterval) ?? -1
        if !MKValid.isStringValid(timeSyncInterval) || timeSync < 0 || timeSync > 255 {
            return false
        }
        let interval = Int(checkInterval) ?? -1
        if !MKValid.isStringValid(checkInterval) || interval < 0 || interval > 255 {
            return false
        }
        return true
    }
}
