//
//  MKMPSwiftLEDSettingsModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// LED Settings 页面数据模型（对应 OC `MKMPLEDSettingsModel`）
public class MKMPSwiftLEDSettingsModel {

    public var networkIsOn = false

    public var powerIsOn = false

    private let readQueue = DispatchQueue(label: "LEDSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStatus() {
                self.operationFailedBlockWithMsg("Read Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStatus() {
                self.operationFailedBlockWithMsg("Config Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLEDIndicatorStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.powerIsOn = result.mk_boolValue(forKey: "powerStatus", default: false)
            self.networkIsOn = result.mk_boolValue(forKey: "networkStatus", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configNetworkIndicatorStatus(networkIsOn, powerIndicatorStatus: powerIsOn, sucBlock: {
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
            let error = NSError(domain: "LEDSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
