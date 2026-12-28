//
//  MKMPSwiftDeviceSettingModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Device Settings 页面数据模型（对应 OC `MKMPDeviceSettingModel`）
public class MKMPSwiftDeviceSettingModel {

    public var timeZone = 0

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeZone() {
                self.operationFailedBlockWithMsg("Read Time Zone Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configTimeZone() {
                self.operationFailedBlockWithMsg("Config Time Zone Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTimeZone() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readTimeZone(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.timeZone = result.mk_integerValue(forKey: "timeZone", default: 0) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeZone() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configTimeZone(timeZone - 24, sucBlock: {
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
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
