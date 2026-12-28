//
//  MKMPSwiftLoRaSettingModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRaWAN 设置页支持项（对应 OC `MKMPLoRaSettingConfigModel`）
public class MKMPSwiftLoRaSettingConfigModel {

    public var supportClassType = true

    public var supportMessageType = true

    public var supportServerPlatform = true

    public var supportMaxRetransmissionTimes = true

    public var supportADRACK = false

    public var supportTransmissions = false

    public init() {}
}

/// LoRaWAN 全功能设置页数据模型（对应 OC `MKMPLoRaSettingModel`）
public class MKMPSwiftLoRaSettingModel: MKLoRaSwiftFullSettingPageProtocol {

    // MARK: - 支持项

    public let configModel = MKMPSwiftLoRaSettingConfigModel()

    public var supportClassType: Bool { configModel.supportClassType }

    public var supportMessageType: Bool { configModel.supportMessageType }

    public var supportServerPlatform: Bool { configModel.supportServerPlatform }

    public var supportMaxRetransmissionTimes: Bool { configModel.supportMaxRetransmissionTimes }

    public var supportADRACK: Bool { configModel.supportADRACK }

    public var supportTransmissions: Bool { configModel.supportTransmissions }

    // MARK: - 参数

    /// 1:ABP,2:OTAA
    public var modem = 0

    public var devEUI = ""

    public var appEUI = ""

    public var appKey = ""

    public var devAddr = ""

    public var nwkSKey = ""

    public var appSKey = ""

    public var region = 0

    /// 0：classA,1:classC
    public var classType = 0

    /// 0:非确认帧，1:确认帧
    public var messageType = 0

    /// 0:Third Party NS    1:MOKO IoT DM
    public var platform: Int? = 0

    /// Gateway ID
    public var gatewayEUI: String? = ""

    public var needAdvanceSetting = true

    public var advancedStatus = false

    public var CHL = 0

    public var CHH = 0

    public var dutyIsOn = false

    public var join: Int? = 0

    public var adrIsOn = false

    public var transmissions: Int? = 0

    public var retransmission: Int? = 0

    public var DRL: Int? = 0

    public var DRH: Int? = 0

    public var ackLimit: String? = ""

    public var ackDelay: String? = ""

    private let readQueue = DispatchQueue(label: "loraParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - 读取/配置

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readDevEUI() {
                self.operationFailedBlockWithMsg("Read DevEUI Error", block: failedBlock)
                return
            }
            if !self.readAppEUI() {
                self.operationFailedBlockWithMsg("Read AppEUI Error", block: failedBlock)
                return
            }
            if !self.readAppKey() {
                self.operationFailedBlockWithMsg("Read AppKey Error", block: failedBlock)
                return
            }
            if !self.readDevAddr() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readAppSkey() {
                self.operationFailedBlockWithMsg("Read AppSKEY Error", block: failedBlock)
                return
            }
            if !self.readNwkSkey() {
                self.operationFailedBlockWithMsg("Read NWKSKEY Error", block: failedBlock)
                return
            }
            if !self.readMessageType() {
                self.operationFailedBlockWithMsg("Read Message Type Error", block: failedBlock)
                return
            }
            if !self.readClassType() {
                self.operationFailedBlockWithMsg("Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readRetransmission() {
                self.operationFailedBlockWithMsg("Read Max retransmission times Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.currentRegion() == 1 || self.currentRegion() == 2 || self.currentRegion() == 8 {
                // US915、AU915、CN470
                if !self.readCHValue() {
                    self.operationFailedBlockWithMsg("Read CH Error", block: failedBlock)
                    return
                }
            }
            // Duty-cycle
            if self.currentRegion() == 3 || self.currentRegion() == 4
                || self.currentRegion() == 5 || self.currentRegion() == 9 {
                // EU868,CN779, EU433,RU864
                if !self.readDutyStatus() {
                    self.operationFailedBlockWithMsg("Read Duty Cycle Error", block: failedBlock)
                    return
                }
            }
            if self.currentRegion() == 2 || self.currentRegion() == 3
                || self.currentRegion() == 4 || self.currentRegion() == 5
                || self.currentRegion() == 6 || self.currentRegion() == 7
                || self.currentRegion() == 9 {
                // CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if !self.readJoinValue() {
                    self.operationFailedBlockWithMsg("Read Dr For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.readUplinkStrategy() {
                self.operationFailedBlockWithMsg("Read Uplink  Strategy Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configModem() {
                self.operationFailedBlockWithMsg("Config Modem Error", block: failedBlock)
                return
            }
            if !self.configRegion() {
                self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                return
            }
            if !self.configDevEUI() {
                self.operationFailedBlockWithMsg("Config DevEUI Error", block: failedBlock)
                return
            }
            if !self.configAppEUI() {
                self.operationFailedBlockWithMsg("Config AppEUI Error", block: failedBlock)
                return
            }
            if self.modem == 1 {
                // ABP
                if !self.configDevAddr() {
                    self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                    return
                }
                if !self.configAppSkey() {
                    self.operationFailedBlockWithMsg("Config AppSKEY Error", block: failedBlock)
                    return
                }
                if !self.configNwkSkey() {
                    self.operationFailedBlockWithMsg("Config NWKSKEY Error", block: failedBlock)
                    return
                }
            } else if self.modem == 2 {
                // OTAA
                if !self.configAppKey() {
                    self.operationFailedBlockWithMsg("Config AppKey Error", block: failedBlock)
                    return
                }
            }

            if !self.configMessageType() {
                self.operationFailedBlockWithMsg("Config Message Type Error", block: failedBlock)
                return
            }
            if !self.configClassType() {
                self.operationFailedBlockWithMsg("Config Class Type Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                if !self.restartDevice() {
                    self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                    return
                }
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.currentRegion() == 1 || self.currentRegion() == 2 || self.currentRegion() == 8 {
                // AU915、CN470、US915
                if !self.configCHValue() {
                    self.operationFailedBlockWithMsg("Config CH Error", block: failedBlock)
                    return
                }
            }
            if self.currentRegion() == 3 || self.currentRegion() == 4
                || self.currentRegion() == 5 || self.currentRegion() == 9 {
                // EU868,CN779, EU433,RU864
                if !self.configDutyStatus() {
                    self.operationFailedBlockWithMsg("Config Duty Cycle Error", block: failedBlock)
                    return
                }
            }

            if self.currentRegion() == 2 || self.currentRegion() == 3
                || self.currentRegion() == 4 || self.currentRegion() == 5
                || self.currentRegion() == 6 || self.currentRegion() == 7
                || self.currentRegion() == 9 {
                // CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if !self.configJoinValue() {
                    self.operationFailedBlockWithMsg("Config DR For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.configUplinkStrategy() {
                self.operationFailedBlockWithMsg("Config Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.configRetransmission() {
                self.operationFailedBlockWithMsg("Config Max retransmission times Error", block: failedBlock)
                return
            }
            if !self.restartDevice() {
                self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - public method

    public func configAdvanceSettingDefaultParams() {
        CHL = 0

        if (platform ?? 0) == 0 {
            // Third Party NS
            if currentRegion() == 1 || currentRegion() == 8 {
                // AU915、US915
                CHL = 8
                CHH = 15
            } else if currentRegion() == 2 {
                // CN470
                CHH = 7
            } else if currentRegion() == 3 || currentRegion() == 4
                || currentRegion() == 5 || currentRegion() == 6 || currentRegion() == 7 {
                // CN779、EU433、EU868、KR920、IN865
                CHH = 2
            } else if currentRegion() == 0 || currentRegion() == 9 {
                // RU864、AS923
                CHH = 1
            }
        } else {
            // MOKO IoT DM
            if region == 2 || region == 4 {
                // US915 FSB1、AU915 FSB1
                CHL = 0
                CHH = 7
            } else if region == 3 || region == 5 {
                // US915 FSB2、AU915 FSB2
                CHL = 8
                CHH = 15
            }
        }

        dutyIsOn = false

        adrIsOn = true
        if currentRegion() == 0 || currentRegion() == 1 {
            // AS923、AU915
            join = 2
            DRL = 2
            DRH = 2
        } else {
            join = 0
            DRL = 0
            DRH = 0
        }
    }

    public func currentRegion() -> Int {
        if (platform ?? 0) == 0 {
            // Third Party NS
            return region
        }
        // MOKO IoT DM
        if region == 0 {
            // AS923
            return 0
        }
        if region == 1 {
            // EU868
            return 5
        }
        if region == 2 || region == 3 {
            // US915 FSB1、US915 FSB2
            return 8
        }
        // AU915 FSB1、AU915 FSB2
        return 1
    }

    public func regionList() -> [String] {
        if (platform ?? 0) == 0 {
            // Third Party NS
            return ["AS923", "AU915", "CN470", "CN779", "EU433", "EU868", "KR920", "IN865", "US915", "RU864"]
        }
        // MOKO IoT DM
        return ["AS923", "EU868", "US915 FSB1", "US915 FSB2", "AU915 FSB1", "AU915 FSB2"]
    }

    /// region 即 RegionList 的下标（DM 模式下为 DM 列表下标）
    public func regionListIndex() -> Int {
        region
    }

    public func CHLValueList() -> [String] {
        if currentRegion() == 1 || currentRegion() == 8 {
            // AU915、US915
            return loadStringWithMaxValue(63)
        }
        if currentRegion() == 2 {
            // CN470
            return loadStringWithMaxValue(95)
        }
        if currentRegion() == 3 || currentRegion() == 4
            || currentRegion() == 5 || currentRegion() == 6 || currentRegion() == 7 {
            // CN779、EU433、EU868、KR920、IN865
            return loadStringWithMaxValue(2)
        }
        // RU864、AS923
        return loadStringWithMaxValue(1)
    }

    public func CHHValueList() -> [String] {
        let chlList = CHLValueList()
        guard CHL < chlList.count else { return [] }
        return Array(chlList[CHL...])
    }

    public func DRValueList() -> [String] {
        if currentRegion() == 0 {
            // AS923
            return ["2", "3", "4", "5"]
        }
        if currentRegion() == 1 {
            // AU915
            return ["2", "3", "4", "5", "6"]
        }
        if currentRegion() == 8 {
            // US915
            return loadStringWithMaxValue(4)
        }
        return loadStringWithMaxValue(5)
    }

    public func DRLValueList() -> [String] {
        DRValueList()
    }

    public func DRHValueList() -> [String] {
        let drlList = DRLValueList()
        var lowIndex = 0
        for (i, value) in drlList.enumerated() where Int(value) == (DRL ?? 0) {
            lowIndex = i
            break
        }
        return Array(drlList[lowIndex...])
    }

    public func retransmissionValueList() -> [String] {
        ["0", "1", "2", "3", "4", "5", "6", "7"]
    }

    // MARK: - 云端

    public var mokoDevEUI: String {
        let macAddress = MKMPSwiftConnectModel.shared.macAddress.replacingOccurrences(of: ":", with: "")
        guard macAddress.count >= 6 else { return "" }
        let eui = String(macAddress.prefix(6)) + "FFFF" + String(macAddress.dropFirst(6))
        return eui.uppercased()
    }

    public var account: String {
        MKMPSwiftCloudService.shared.service?.account ?? ""
    }

    public var isLoggedIn: Bool {
        MKMPSwiftCloudService.shared.service?.isLoggedIn ?? false
    }

    public func showLogin(from viewController: UIViewController, completion: @escaping () -> Void) {
        MKMPSwiftCloudService.shared.service?.showLogin(from: viewController, completion: completion)
    }

    public func showLogout(from viewController: UIViewController, completion: @escaping () -> Void) {
        MKMPSwiftCloudService.shared.service?.showLogout(from: viewController, completion: completion)
    }

    public func addDeviceToCloud(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        let createModel = MKMPSwiftCreateLoRaDeviceModel()
        createModel.macAddress = MKMPSwiftConnectModel.shared.macAddress
        createModel.gwId = gatewayEUI ?? ""
        createModel.region = region
        createModel.username = account

        let params = createModel.params()
        if let error = params["error"] as? String, MKValid.isStringValid(error) {
            operationFailedBlockWithMsg(error, block: failedBlock)
            return
        }

        guard let service = MKMPSwiftCloudService.shared.service else {
            operationFailedBlockWithMsg("Cloud service not available", block: failedBlock)
            return
        }
        service.addLoRaDevice(params: params, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.modem = result.mk_integerValue(forKey: "modem", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configModem() -> Bool {
        var success = false
        let type: MKMPSwiftLoRaWANModem = (modem == 1) ? .abp : .otaa
        MKMPSwiftInterface.mp_configModem(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            var region = result.mk_integerValue(forKey: "region", default: 0)
            if (self.platform ?? 0) == 1 {
                // MOKO IoT DM：设备返回通用 region，需要换算成 DM 列表下标
                if region == 5 {
                    region = 1
                } else if region == 8 {
                    region = 2
                } else if region == 1 {
                    region = 4
                } else if region != 0 {
                    region = 0
                }
            }
            self.region = region
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRegion() -> Bool {
        var success = false
        let type = MKMPSwiftLoRaWANRegion(rawValue: currentRegion()) ?? .as923
        MKMPSwiftInterface.mp_configRegion(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevEUI() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanDEVEUI(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.devEUI = result.mk_stringValue(forKey: "devEUI", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevEUI() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configDEVEUI(devEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppEUI() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanAPPEUI(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.appEUI = result.mk_stringValue(forKey: "appEUI", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppEUI() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configAPPEUI(appEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppKey() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanAPPKEY(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.appKey = result.mk_stringValue(forKey: "appKey", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppKey() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configAPPKEY(appKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevAddr() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanDEVADDR(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.devAddr = result.mk_stringValue(forKey: "devAddr", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevAddr() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configDEVADDR(devAddr, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppSkey() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanAPPSKEY(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.appSKey = result.mk_stringValue(forKey: "appSkey", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppSkey() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configAPPSKEY(appSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMessageType() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanMessageType(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.messageType = result.mk_integerValue(forKey: "messageType", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMessageType() -> Bool {
        var success = false
        let type: MKMPSwiftLoRaWANMessageType = (messageType == 1) ? .confirmMessage : .unconfirmMessage
        MKMPSwiftInterface.mp_configMessageType(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNwkSkey() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanNWKSKEY(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.nwkSKey = result.mk_stringValue(forKey: "nwkSkey", default: "") ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNwkSkey() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configNWKSKEY(nwkSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCHValue() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanCH(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.CHL = result.mk_integerValue(forKey: "CHL", default: 0)
            self.CHH = result.mk_integerValue(forKey: "CHH", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCHValue() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configCHL(CHL, CHH: CHH, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDutyStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanDutyCycleStatus(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.dutyIsOn = result.mk_boolValue(forKey: "isOn", default: false)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDutyStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configDutyCycleStatus(dutyIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readJoinValue() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanDR(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.join = result.mk_integerValue(forKey: "DR", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configJoinValue() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configDR(join ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUplinkStrategy() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanUplinkStrategy(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.adrIsOn = result.mk_boolValue(forKey: "isOn", default: false)
            self.DRL = result.mk_integerValue(forKey: "DRL", default: 0)
            self.DRH = result.mk_integerValue(forKey: "DRH", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUplinkStrategy() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configUplinkStrategy(adrIsOn, DRL: DRL ?? 0, DRH: DRH ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanClassType(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            let type = result.mk_integerValue(forKey: "classType", default: 0)
            self.classType = (type == 0) ? 0 : 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configClassType() -> Bool {
        var success = false
        let type: MKMPSwiftLoRaWANClassType = (classType == 1) ? .classC : .classA
        MKMPSwiftInterface.mp_configClassType(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRetransmission() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanMaxRetransmissionTimes(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.retransmission = result.mk_integerValue(forKey: "number", default: 0) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRetransmission() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_configLorawanMaxRetransmissionTimes((retransmission ?? 0) + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func restartDevice() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_restartDevice(sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private static func resultDictionary(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        // 1:ABP,2:OTAA
        if modem != 1 && modem != 2 {
            return false
        }
        if !MKValid.isStringValid(devEUI) || devEUI.count != 16 {
            return false
        }
        if !MKValid.isStringValid(appEUI) || appEUI.count != 16 {
            return false
        }
        if modem == 1 {
            // ABP
            if !MKValid.isStringValid(devAddr) || devAddr.count != 8 {
                return false
            }
            if !MKValid.isStringValid(nwkSKey) || nwkSKey.count != 32 {
                return false
            }
            if !MKValid.isStringValid(appSKey) || appSKey.count != 32 {
                return false
            }
        } else {
            // OTAA
            if !MKValid.isStringValid(appKey) || appKey.count != 32 {
                return false
            }
        }
        if currentRegion() < 0 || currentRegion() > 9 {
            return false
        }

        if messageType != 0 && messageType != 1 {
            return false
        }
        if needAdvanceSetting {
            if currentRegion() == 1 || currentRegion() == 2 || currentRegion() == 8 {
                if CHL < 0 || CHL > 95 || CHH < CHL || CHH > 95 {
                    return false
                }
            }
            if currentRegion() == 0 || currentRegion() == 2 || currentRegion() == 3
                || currentRegion() == 4 || currentRegion() == 5
                || currentRegion() == 6 || currentRegion() == 7 {
                // CN470, CN779, EU433, EU868,KR920, IN865, RU864
                let joinValue = join ?? 0
                if joinValue < 0 || joinValue > 5 {
                    return false
                }
            }
            let retransmissionValue = retransmission ?? 0
            if retransmissionValue < 0 && retransmissionValue > 7 {
                return false
            }
            let drlValue = DRL ?? 0
            let drhValue = DRH ?? 0
            if drlValue < 0 || drlValue > 6 || drhValue < drlValue || drhValue > 6 {
                return false
            }
        }
        return true
    }

    private func loadStringWithMaxValue(_ max: Int) -> [String] {
        var list: [String] = []
        for i in 0...max {
            list.append("\(i)")
        }
        return list
    }
}
