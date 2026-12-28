//
//  MKMPSwiftLoadStatusModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// Load Status Notification 页面数据模型（对应 OC `MKMPLoadStatusModel`）
public class MKMPSwiftLoadStatusModel {

    /// 当前负载状态
    public var loadStatus = false

    public var loadStart = false

    public var loadStop = false

    public var threshold = ""

    private let readQueue = DispatchQueue(label: "OverProtectionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readLoadStatus() {
                self.operationFailedBlockWithMsg("Read Load Status Error", block: failedBlock)
                return
            }
            if !self.readNotifications() {
                self.operationFailedBlockWithMsg("Read Load Status Notifications Error", block: failedBlock)
                return
            }
            if !self.readStatusThreshold() {
                self.operationFailedBlockWithMsg("Read Load Status Threshold Error", block: failedBlock)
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
            if !self.configNotifications() {
                self.operationFailedBlockWithMsg("Config Load Status Notifications Error", block: failedBlock)
                return
            }
            if !self.configStatusThreshold() {
                self.operationFailedBlockWithMsg("Config Load Status Threshold Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readLoadStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLoadStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.loadStatus = result.mk_boolValue(forKey: "load", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifications() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLoadStatusNotifications(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.loadStart = result.mk_boolValue(forKey: "loadStart", default: false)
            self.loadStop = result.mk_boolValue(forKey: "loadStop", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifications() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configLoadStatusNotifications(loadStart, stopIsOn: loadStop, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStatusThreshold() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLoadStatusThreshold(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.threshold = result.mk_stringValue(forKey: "value", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStatusThreshold() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configLoadStatusThreshold(Int(threshold) ?? 0, sucBlock: {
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
            let error = NSError(domain: "LoadStatusParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let value = Int(threshold) ?? 0
        if !MKValid.isStringValid(threshold) || value < 1 || value > 10 {
            return false
        }
        return true
    }
}
