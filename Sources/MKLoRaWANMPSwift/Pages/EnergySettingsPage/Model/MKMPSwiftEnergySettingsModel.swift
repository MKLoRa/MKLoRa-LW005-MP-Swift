//
//  MKMPSwiftEnergySettingsModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// Energy Settings 页面数据模型（对应 OC `MKMPEnergySettingsModel`）
public class MKMPSwiftEnergySettingsModel {

    /// 上报间隔，min
    public var reportInterval = ""

    /// 存储间隔，min
    public var saveInterval = ""

    /// 功率变化值，%
    public var powerChangeValue = ""

    /// 累计电能
    public var totalEnergy = ""

    private let readQueue = DispatchQueue(label: "EnergySettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readEnergyIntervalParams() {
                self.operationFailedBlockWithMsg("Read Interval Error", block: failedBlock)
                return
            }
            if !self.readPowerChangeValue() {
                self.operationFailedBlockWithMsg("Read Power Change Value Error", block: failedBlock)
                return
            }
            if !self.readEnergyDatas() {
                self.operationFailedBlockWithMsg("Read Energy Datas Error", block: failedBlock)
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
            if !self.configEnergyIntervalParams() {
                self.operationFailedBlockWithMsg("Config Interval Error", block: failedBlock)
                return
            }
            if !self.configPowerChangeValue() {
                self.operationFailedBlockWithMsg("Config Power Change Value Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readEnergyIntervalParams() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readEnergyIntervalParams(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.saveInterval = result.mk_stringValue(forKey: "saveInterval", default: "") ?? ""
            self.reportInterval = result.mk_stringValue(forKey: "repoertInterval", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEnergyIntervalParams() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configEnergyReportInterval(Int(reportInterval) ?? 0,
                                                         saveInterval: Int(saveInterval) ?? 0,
                                                         sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPowerChangeValue() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readPowerChangeValue(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.powerChangeValue = result.mk_stringValue(forKey: "value", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPowerChangeValue() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configPowerChangeValue(Int(powerChangeValue) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEnergyDatas() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readEnergyData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            let ec = result.mk_integerValue(forKey: "EC", default: 0)
            if ec == 0 {
                self.totalEnergy = "0.0"
            } else {
                let totalValueRounds = result.mk_integerValue(forKey: "totalRounds", default: 0)
                let value = (Float(totalValueRounds) * 1.0) / Float(ec)
                self.totalEnergy = String(format: "%.1f", value)
            }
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
            let error = NSError(domain: "EnergySettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let report = Int(reportInterval) ?? 0
        if !MKValid.isStringValid(reportInterval) || report < 1 || report > 60 {
            return false
        }
        let save = Int(saveInterval) ?? 0
        if !MKValid.isStringValid(saveInterval) || save < 1 || save > 60 {
            return false
        }
        let powerChange = Int(powerChangeValue) ?? 0
        if !MKValid.isStringValid(powerChangeValue) || powerChange < 1 || powerChange > 100 {
            return false
        }
        return true
    }
}
