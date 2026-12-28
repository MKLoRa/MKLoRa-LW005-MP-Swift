//
//  MKMPSwiftTaskAdopter.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKMPTaskAdopter`）
public enum MKMPSwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturerKey
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            let state = content.count == 10 ? hexSubstring(content, 8, 2) : ""
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02", "AA03":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    /// 解析自定义特征返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        if hexSubstring(readString, 0, 2) != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 6, length: 2))
        if readData.count != dataLen + 4 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 2)
        let content = hexSubstring(readString, 8, dataLen * 2)
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析读命令返回的数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        switch cmd {
        case "01":
            // 读取LoRaWAN入网类型
            return dataParserGetDataSuccess(["modem": decimalString(content)], .readLorawanModem)
        case "02":
            // 读取LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["devEUI": content], .readLorawanDEVEUI)
        case "03":
            // 读取LoRaWAN APPEUI
            return dataParserGetDataSuccess(["appEUI": content], .readLorawanAPPEUI)
        case "04":
            // 读取LoRaWAN APPKEY
            return dataParserGetDataSuccess(["appKey": content], .readLorawanAPPKEY)
        case "05":
            // 读取LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["devAddr": content], .readLorawanDEVADDR)
        case "06":
            // 读取LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["appSkey": content], .readLorawanAPPSKEY)
        case "07":
            // 读取LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["nwkSkey": content], .readLorawanNWKSKEY)
        case "08":
            // 读取LoRaWAN频段
            return dataParserGetDataSuccess(["region": decimalString(content)], .readLorawanRegion)
        case "09":
            // 读取LoRaWAN工作模式
            return dataParserGetDataSuccess(["classType": decimalString(content)], .readLorawanClassType)
        case "0a":
            // 读取LoRaWAN 上行数据类型
            return dataParserGetDataSuccess(["messageType": decimalString(content)], .readLorawanMessageType)
        case "0b":
            // 读取LoRaWAN CH
            let resultDic: [String: Any] = [
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanCH)
        case "0c":
            // 读取LoRaWAN duty cycle
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLorawanDutyCycleStatus)
        case "0d":
            // 读取LoRaWAN DR
            return dataParserGetDataSuccess(["DR": decimalString(content)], .readLorawanDR)
        case "0e":
            // 读取LoRaWAN 数据发送策略
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "transmissions": decimalString(content, 2, 2),
                "DRL": decimalString(content, 4, 2),
                "DRH": decimalString(content, 6, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanUplinkStrategy)
        case "0f":
            // 读取LoRaWAN 重传次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readLorawanMaxRetransmissionTimes)
        case "10":
            // 读取LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanDevTimeSyncInterval)
        case "11":
            // 读取LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanNetworkCheckInterval)
        case "21":
            // 读取设备广播名称
            return dataParserGetDataSuccess(["deviceName": utf8String(data, offset: 4)], .readDeviceName)
        case "22":
            // 读取广播间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAdvInterval)
        case "23":
            // 读取设备Tx Power
            let txPower = MKMPSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            return dataParserGetDataSuccess(["txPower": txPower], .readTxPower)
        case "24":
            // 读取可连接状态
            return dataParserGetDataSuccess(["connectable": content == "01"], .readDeviceConnectable)
        case "25":
            // 读取密码开关
            return dataParserGetDataSuccess(["need": content == "01"], .readConnectationNeedPassword)
        case "26":
            // 读取密码
            return dataParserGetDataSuccess(["password": utf8String(data, offset: 4)], .readPassword)
        case "41":
            // 读取设备上电后模式选择
            return dataParserGetDataSuccess(["mode": decimalString(content)], .readRepoweredDefaultMode)
        case "42":
            // 读取开关状态上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readReportIntervalOfSwitchPayloads)
        case "43":
            // 读取电量上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readReportIntervalOfElectricity)
        case "44":
            // 读取电能存储与上报间隔
            let resultDic: [String: Any] = [
                "saveInterval": decimalString(content, 0, 2),
                "repoertInterval": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readEnergyIntervalParams)
        case "45":
            // 读取功率变化存储阈值
            return dataParserGetDataSuccess(["value": decimalString(content)], .readPowerChangeValue)
        case "46":
            // 读取设备规格
            return dataParserGetDataSuccess(["specification": decimalString(content)], .readSpecificationsOfDevice)
        case "47":
            // 读取过压保护信息
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "overThreshold": decimalString(content, 2, 4),
                "timeThreshold": decimalString(content, 6, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readOverVoltageProtection)
        case "48":
            // 读取欠压保护信息
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "overThreshold": decimalString(content, 2, 2),
                "timeThreshold": decimalString(content, 4, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readSagVoltageProtection)
        case "49":
            // 读取过流保护信息
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "overThreshold": decimalString(content, 2, 2),
                "timeThreshold": decimalString(content, 4, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readOverCurrentProtection)
        case "4a":
            // 读取过载保护信息
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "overThreshold": decimalString(content, 2, 4),
                "timeThreshold": decimalString(content, 6, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readOverLoadProtection)
        case "4b":
            // 读取负载通知开关
            let resultDic: [String: Any] = [
                "loadStart": hexSubstring(content, 0, 2) == "01",
                "loadStop": hexSubstring(content, 2, 2) == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readLoadStatusNotifications)
        case "4c":
            // 读取P0
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLoadStatusThreshold)
        case "4d":
            // 读取功率指示灯
            let resultDic: [String: Any] = [
                "colorType": decimalString(content, 0, 2),
                "blue": decimalString(content, 2, 4),
                "green": decimalString(content, 6, 4),
                "yellow": decimalString(content, 10, 4),
                "orange": decimalString(content, 14, 4),
                "red": decimalString(content, 18, 4),
                "purple": decimalString(content, 22, 4),
            ]
            return dataParserGetDataSuccess(resultDic, .readPowerIndicatorColor)
        case "4e":
            // 读取时区
            return dataParserGetDataSuccess(["timeZone": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)], .readTimeZone)
        case "4f":
            // 读取倒计时通知间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readCountDownReportInterval)
        case "50":
            // 读取指示灯开关
            let resultDic: [String: Any] = [
                "powerStatus": hexSubstring(content, 0, 2) == "01",
                "networkStatus": hexSubstring(content, 2, 2) == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readLEDIndicatorStatus)
        case "61":
            // 读取开关状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readSwitchStatus)
        case "62":
            // 读取LoRaWAN网络状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readLorawanNetworkStatus)
        case "63":
            // 读取负载状态
            return dataParserGetDataSuccess(["load": content == "01"], .readLoadStatus)
        case "64":
            // 读取电量信息
            let voltage = String(format: "%.1f", Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                                               range: NSRange(location: 0, length: 4))) * 0.1)
            let current = String(format: "%.3f", Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                                               range: NSRange(location: 4, length: 4))) * 0.001)
            let power = String(format: "%.1f", Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                                             range: NSRange(location: 8, length: 8))) * 0.1)
            let frequencyOfCurrent = String(format: "%.3f", Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                                                          range: NSRange(location: 16, length: 4))) * 0.001)
            let resultDic: [String: Any] = [
                "voltage": voltage,
                "current": current,
                "power": power,
                "frequencyOfCurrent": frequencyOfCurrent,
                "powerFactor": decimalString(content, 20, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readElectricityData)
        case "65":
            // 读取电能信息
            let resultDic: [String: Any] = [
                "totalRounds": decimalString(content, 0, 8),
                "lastHourRounds": decimalString(content, 8, 4),
                "EC": decimalString(content, 12, 4),
            ]
            return dataParserGetDataSuccess(resultDic, .readEnergyData)
        case "68":
            // 读取MAC地址
            let macAddress = [
                hexSubstring(content, 0, 2),
                hexSubstring(content, 2, 2),
                hexSubstring(content, 4, 2),
                hexSubstring(content, 6, 2),
                hexSubstring(content, 8, 2),
                hexSubstring(content, 10, 2),
            ].joined(separator: ":")
            return dataParserGetDataSuccess(["macAddress": macAddress.uppercased()], .readMacAddress)
        default:
            return dataParserGetDataSuccess([:], .default)
        }
    }

    /// 解析配置命令返回的数据
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        let success = (content == "01")
        let operationID: MKMPSwiftTaskOperationID
        switch cmd {
        case "01":
            // 配置LoRaWAN入网类型
            operationID = .configModem
        case "02":
            // 配置LoRaWAN DEVEUI
            operationID = .configDEVEUI
        case "03":
            // 配置LoRaWAN APPEUI
            operationID = .configAPPEUI
        case "04":
            // 配置LoRaWAN APPKEY
            operationID = .configAPPKEY
        case "05":
            // 配置LoRaWAN DEVADDR
            operationID = .configDEVADDR
        case "06":
            // 配置LoRaWAN APPSKEY
            operationID = .configAPPSKEY
        case "07":
            // 配置LoRaWAN nwkSkey
            operationID = .configNWKSKEY
        case "08":
            // 配置LoRaWAN频段
            operationID = .configRegion
        case "09":
            // 配置LoRaWAN工作模式
            operationID = .configClassType
        case "0a":
            // 配置LoRaWAN 上行数据类型
            operationID = .configMessageType
        case "0b":
            // 配置LoRaWAN CH
            operationID = .configCHValue
        case "0c":
            // 配置LoRaWAN duty cycle
            operationID = .configDutyCycleStatus
        case "0d":
            // 配置LoRaWAN DR
            operationID = .configDRValue
        case "0e":
            // 配置LoRaWAN 数据发送策略
            operationID = .configUplinkStrategy
        case "0f":
            // 配置LoRaWAN 重传次数
            operationID = .configMaxRetransmissionTimes
        case "10":
            // 配置LoRaWAN devtime指令同步间隔
            operationID = .configTimeSyncInterval
        case "11":
            // 配置LoRaWAN LinkCheckReq指令间隔
            operationID = .configNetworkCheckInterval
        case "21":
            // 配置广播名称
            operationID = .configDeviceName
        case "22":
            // 配置广播间隔
            operationID = .configAdvInterval
        case "23":
            // 配置发射功率
            operationID = .configTxPower
        case "24":
            // 配置可连接状态
            operationID = .configConnectableStatus
        case "25":
            // 配置密码开关
            operationID = .configNeedPassword
        case "26":
            // 配置密码
            operationID = .configPassword
        case "41":
            // 配置默认开关上电状态
            operationID = .configRepoweredDefaultMode
        case "42":
            // 配置开关状态上报间隔
            operationID = .configReportIntervalOfSwitchPayloads
        case "43":
            // 配置电量上报间隔
            operationID = .configReportIntervalOfElectricity
        case "44":
            // 配置电能存储与上报间隔
            operationID = .configEnergyIntervalParams
        case "45":
            // 配置功率变化存储阈值
            operationID = .configPowerChangeValue
        case "47":
            // 配置过压保护信息
            operationID = .configOverVoltage
        case "48":
            // 配置欠压保护信息
            operationID = .configSagVoltage
        case "49":
            // 配置过流保护信息
            operationID = .configOverCurrent
        case "4a":
            // 配置过载保护信息
            operationID = .configOverLoad
        case "4b":
            // 配置负载通知开关
            operationID = .configLoadStatusNotifications
        case "4c":
            // 配置P0
            operationID = .configLoadStatusThreshold
        case "4d":
            // 配置功率指示灯
            operationID = .configPowerIndicatorColor
        case "4e":
            // 配置时区
            operationID = .configTimeZone
        case "4f":
            // 配置倒计时通知间隔
            operationID = .configCountDownReportInterval
        case "50":
            // 配置网络和电源指示灯状态
            operationID = .configLEDIndicator
        case "61":
            // 配置开关状态
            operationID = .configSwitchStatus
        case "66":
            // 配置LoRaWAN 入网
            operationID = .restartDevice
        case "69":
            // 同步时间
            operationID = .configDeviceTime
        case "6a":
            // 恢复出厂设置
            operationID = .factoryReset
        default:
            operationID = .default
        }
        return dataParserGetDataSuccess(["success": success], operationID)
    }

    // MARK: - Private method

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: location, length: length))
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKMPSwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }
}
