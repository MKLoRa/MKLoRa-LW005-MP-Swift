//
//  MKMPSwiftDeviceInfoModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// Device Information 页面数据模型（对应 OC `MKMPDeviceInfoModel`）
public class MKMPSwiftDeviceInfoModel {

    public var macAddress = ""

    public var productMode = ""

    public var software = ""

    public var firmware = ""

    public var hardware = ""

    public var manu = ""

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMacAddress() {
                self.operationFailedBlockWithMsg("Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlockWithMsg("Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlockWithMsg("Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlockWithMsg("Read hardware error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlockWithMsg("Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlockWithMsg("Read manu error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readMacAddress() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readMacAddress(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.macAddress = result.mk_stringValue(forKey: "macAddress", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readDeviceModel(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.productMode = result.mk_stringValue(forKey: "modeID", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readSoftware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.software = result.mk_stringValue(forKey: "software", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readFirmware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.firmware = result.mk_stringValue(forKey: "firmware", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readHardware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.hardware = result.mk_stringValue(forKey: "hardware", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readManufacturer(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.manu = result.mk_stringValue(forKey: "manufacturer", default: "") ?? ""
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
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
