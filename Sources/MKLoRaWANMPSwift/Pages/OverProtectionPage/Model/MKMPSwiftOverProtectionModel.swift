//
//  MKMPSwiftOverProtectionModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// 保护页面类型（对应 OC `mp_overProtectionType`）
public enum MKMPSwiftOverProtectionType: Int, Sendable {
    /// 过载
    case load = 0
    /// 过压
    case voltage
    /// 欠压
    case sagVoltage
    /// 过流
    case current
}

/// 保护设置页面数据模型（对应 OC `MKMPOverProtectionModel`）
public class MKMPSwiftOverProtectionModel {

    public var type: MKMPSwiftOverProtectionType

    public var isOn = false

    public var overThreshold = ""

    public var timeThreshold = ""

    /// 0:欧法   1:美规  2:英规
    private var specification = 0

    private let readQueue = DispatchQueue(label: "OverProtectionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init(type: MKMPSwiftOverProtectionType) {
        self.type = type
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readSpecification() {
                self.operationFailedBlockWithMsg("Read Specification Error", block: failedBlock)
                return
            }
            if self.type == .load {
                // 过载
                if !self.readOverLoadProtectionData() {
                    self.operationFailedBlockWithMsg("Read Over Value Error", block: failedBlock)
                    return
                }
            } else if self.type == .voltage {
                // 过压
                if !self.readOverVoltageProtectionData() {
                    self.operationFailedBlockWithMsg("Read Over Value Error", block: failedBlock)
                    return
                }
            } else if self.type == .sagVoltage {
                // 欠压
                if !self.readSagVoltageProtectionData() {
                    self.operationFailedBlockWithMsg("Read Over Value Error", block: failedBlock)
                    return
                }
            } else if self.type == .current {
                // 过流
                if !self.readOverCurrentProtectionData() {
                    self.operationFailedBlockWithMsg("Read Over Value Error", block: failedBlock)
                    return
                }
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
            if self.type == .load {
                // 过载
                if !self.configOverLoadProtection() {
                    self.operationFailedBlockWithMsg("Config Over Value Error", block: failedBlock)
                    return
                }
            } else if self.type == .voltage {
                // 过压
                if !self.configOverVoltageProtection() {
                    self.operationFailedBlockWithMsg("Config Over Value Error", block: failedBlock)
                    return
                }
            } else if self.type == .sagVoltage {
                // 欠压
                if !self.configSagVoltageProtection() {
                    self.operationFailedBlockWithMsg("Config Over Value Error", block: failedBlock)
                    return
                }
            } else if self.type == .current {
                // 过流
                if !self.configOverCurrentProtection() {
                    self.operationFailedBlockWithMsg("Config Over Value Error", block: failedBlock)
                    return
                }
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readSpecification() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readSpecificationsOfDevice(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.specification = result.mk_integerValue(forKey: "specification", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOverVoltageProtectionData() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readOverVoltageProtection(sucBlock: { returnData in
            success = true
            self.fetchProtectionDatas(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOverVoltageProtection() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configOverVoltage(isOn,
                                                productModel: productModel(),
                                                overThreshold: Int(overThreshold) ?? 0,
                                                timeThreshold: Int(timeThreshold) ?? 0,
                                                sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSagVoltageProtectionData() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readSagVoltageProtection(sucBlock: { returnData in
            success = true
            self.fetchProtectionDatas(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configSagVoltageProtection() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configSagVoltage(isOn,
                                               productModel: productModel(),
                                               overThreshold: Int(overThreshold) ?? 0,
                                               timeThreshold: Int(timeThreshold) ?? 0,
                                               sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOverCurrentProtectionData() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readOverCurrentProtection(sucBlock: { returnData in
            success = true
            self.fetchProtectionDatas(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOverCurrentProtection() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configOverCurrent(isOn,
                                                productModel: productModel(),
                                                overThreshold: Int(overThreshold) ?? 0,
                                                timeThreshold: Int(timeThreshold) ?? 0,
                                                sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOverLoadProtectionData() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readOverLoadProtection(sucBlock: { returnData in
            success = true
            self.fetchProtectionDatas(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOverLoadProtection() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configOverLoad(isOn,
                                             productModel: productModel(),
                                             overThreshold: Int(overThreshold) ?? 0,
                                             timeThreshold: Int(timeThreshold) ?? 0,
                                             sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func fetchProtectionDatas(_ returnData: Any) {
        let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
        isOn = result.mk_boolValue(forKey: "isOn", default: false)
        overThreshold = result.mk_stringValue(forKey: "overThreshold", default: "") ?? ""
        timeThreshold = result.mk_stringValue(forKey: "timeThreshold", default: "") ?? ""
    }

    private func productModel() -> MKMPSwiftProductModel {
        MKMPSwiftProductModel(rawValue: specification) ?? .fe
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "OverProtectionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let timeValue = Int(timeThreshold) ?? 0
        if !MKValid.isStringValid(overThreshold) || !MKValid.isStringValid(timeThreshold)
            || timeValue < 1 || timeValue > 30 {
            return false
        }
        var maxValue = 0
        var minValue = 0
        if type == .load {
            // 过载
            if specification == 0 {
                // 欧法
                minValue = 10
                maxValue = 4416
            } else if specification == 1 {
                // 美规
                minValue = 10
                maxValue = 2160
            } else if specification == 2 {
                // 英规
                minValue = 10
                maxValue = 3588
            }
        } else if type == .voltage {
            // 过压
            if specification == 0 {
                // 欧法
                minValue = 231
                maxValue = 264
            } else if specification == 1 {
                // 美规
                minValue = 121
                maxValue = 138
            } else if specification == 2 {
                // 英规
                minValue = 231
                maxValue = 264
            }
        } else if type == .sagVoltage {
            // 欠压
            if specification == 0 {
                // 欧法
                minValue = 196
                maxValue = 229
            } else if specification == 1 {
                // 美规
                minValue = 102
                maxValue = 119
            } else if specification == 2 {
                // 英规
                minValue = 196
                maxValue = 229
            }
        } else if type == .current {
            // 过流
            if specification == 0 {
                // 欧法
                minValue = 1
                maxValue = 192
            } else if specification == 1 {
                // 美规
                minValue = 1
                maxValue = 180
            } else if specification == 2 {
                // 英规
                minValue = 1
                maxValue = 156
            }
        }
        let overValue = Int(overThreshold) ?? 0
        if overValue < minValue || overValue > maxValue {
            return false
        }
        return true
    }
}
