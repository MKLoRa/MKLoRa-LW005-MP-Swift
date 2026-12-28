//
//  MKMPSwiftSwitchSettingsModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// Switch Control 页面数据模型（对应 OC `MKMPSwitchSettingsModel`）
public class MKMPSwiftSwitchSettingsModel {

    public var isOn = false

    public var interval = ""

    /// 0:Off,1:On,2:Restore Last Mode
    public var mode = 0

    private let readQueue = DispatchQueue(label: "SwitchSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readSwitchStatus() {
                self.operationFailedBlockWithMsg("Read Switch Status Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlockWithMsg("Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readDefauleMode() {
                self.operationFailedBlockWithMsg("Read Power On Default Mode Error", block: failedBlock)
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
            if !self.configSwitchStatus() {
                self.operationFailedBlockWithMsg("Config Switch Status Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlockWithMsg("Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configDefauleMode() {
                self.operationFailedBlockWithMsg("Config Power On Default Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readSwitchStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readSwitchStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.isOn = result.mk_boolValue(forKey: "isOn", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configSwitchStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configSwitchStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readReportIntervalOfSwitchPayloads(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.interval = result.mk_stringValue(forKey: "interval", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configReportIntervalOfSwitchPayloads(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDefauleMode() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readRepoweredDefaultMode(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.mode = result.mk_integerValue(forKey: "mode", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDefauleMode() -> Bool {
        var success = false
        let defaultMode = MKMPSwiftRepoweredDefaultMode(rawValue: mode) ?? .offMode
        MKMPSwiftInterface.mp_configRepoweredDefaultMode(defaultMode, sucBlock: {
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
            let error = NSError(domain: "SwitchSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let value = Int(interval) ?? 0
        if !MKValid.isStringValid(interval) || value < 10 || value > 600 {
            return false
        }
        return true
    }
}
