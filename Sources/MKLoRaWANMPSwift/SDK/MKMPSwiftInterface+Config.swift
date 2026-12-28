//
//  MKMPSwiftInterface+Config.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - 设备配置接口（对应 OC `MKMPInterface (MKMPConfig)`）

public extension MKMPSwiftInterface {

    // MARK: - 设备lorawan信息设置

    /// Configure LoRaWAN network access type.
    /// - Parameters:
    ///   - modem: modem
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configModem(_ modem: MKMPSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed01010101" : "ed01010102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - devEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if devEUI.isEmpty || devEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010208" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - appEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appEUI.isEmpty || appEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010308" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - appKey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appKey.isEmpty || appKey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010410" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - devAddr: Hexadecimal characters, length must be 8.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if devAddr.isEmpty || devAddr.count != 8 || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010504" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - appSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if appSkey.isEmpty || appSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010610" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - nwkSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if nwkSkey.isEmpty || nwkSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010710" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the region information of LoRaWAN.
    /// - Parameters:
    ///   - region: region
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configRegion(_ region: MKMPSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed010801" + MKMPSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN class type.
    /// - Parameters:
    ///   - classType: classType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configClassType(_ classType: MKMPSwiftLoRaWANClassType,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (classType == .classC) ? "ed01090102" : "ed01090100"
        configData(withTaskID: .configClassType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the message type of LoRaWAN.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configMessageType(_ messageType: MKMPSwiftLoRaWANMessageType,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (messageType == .unconfirmMessage) ? "ed010a0100" : "ed010a0101"
        configData(withTaskID: .configMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the CH of LoRaWAN.It is only used for US915,AU915,CN470.
    /// - Parameters:
    ///   - chlValue: Minimum value of CH.0 ~ 95
    ///   - chhValue: Maximum value of CH. chlValue ~ 95
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed010b02" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// It is only used for EU868,CN779, EU433 and RU864.
    /// Off: The uplink report interval will not be limit by region freqency.
    /// On:The uplink report interval will be limit by region freqency.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed010c0101" : "ed010c0100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DR of LoRaWAN.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// - Parameters:
    ///   - drValue: 0~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed010d01" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN uplink data sending strategy.
    /// - Parameters:
    ///   - isOn: ADR is on.
    ///   - DRL: When the ADR switch is off, the range is 0~6.
    ///   - DRH: When the ADR switch is off, the range is DRL~6
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configUplinkStrategy(_ isOn: Bool,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let commandString = "ed010e04" + (isOn ? "01" : "00") + "01" + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure The Max retransmission times Of Lorawan.(Only for the message type is confirmed.)
    /// - Parameters:
    ///   - times: 1~8
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configLorawanMaxRetransmissionTimes(_ times: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 8 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed010f01" + value
        configData(withTaskID: .configMaxRetransmissionTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time Sync Interval.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed011001" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Network Check Interval Of Lorawan.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed011101" + value
        configData(withTaskID: .configNetworkCheckInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - BLE Params

    /// Configure the broadcast name of the device.
    /// - Parameters:
    ///   - deviceName: 0~16 ascii characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.count > 16 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName {
            tempString += String(format: "%1lx", char.asciiValue ?? 0)
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed0121" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure beacon broadcast time interval.
    /// - Parameters:
    ///   - interval: 1 x 100ms ~ 100 x 100ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed012201" + value
        configData(withTaskID: .configAdvInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the txPower of device.
    /// - Parameters:
    ///   - txPower: txPower
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configTxPower(_ txPower: MKMPSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed012301" + MKMPSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connectable status of the device.
    /// - Parameters:
    ///   - connectable: connectable
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configConnectableStatus(_ connectable: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (connectable ? "ed01240101" : "ed01240100")
        configData(withTaskID: .configConnectableStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Do you need a password when configuring the device connection.
    /// - Parameters:
    ///   - need: need
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed01250101" : "ed01250100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connection password of device.
    /// - Parameters:
    ///   - password: 8-character ascii code
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if password.isEmpty || password.count != 8 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for char in password {
            commandData += String(format: "%1lx", char.asciiValue ?? 0)
        }
        let commandString = "ed012608" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 功能参数

    /// Default Operating mode after the device is repowered.
    /// - Parameters:
    ///   - mode: mode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configRepoweredDefaultMode(_ mode: MKMPSwiftRepoweredDefaultMode,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        var modeString = "00"
        if mode == .onMode {
            modeString = "01"
        } else if mode == .revertToLastMode {
            modeString = "02"
        }
        let commandString = "ed014101" + modeString
        configData(withTaskID: .configRepoweredDefaultMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The report interval of switch payloads.
    /// - Parameters:
    ///   - interval: 10s~600s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configReportIntervalOfSwitchPayloads(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed014202" + value
        configData(withTaskID: .configReportIntervalOfSwitchPayloads,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The report interval of electricity payloads.
    /// - Parameters:
    ///   - interval: 5s~600s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configReportIntervalOfElectricity(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 5 || interval > 600 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed014302" + value
        configData(withTaskID: .configReportIntervalOfElectricity,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the energy storage and reporting interval.
    /// - Parameters:
    ///   - reportInterval: 1min~60mins
    ///   - saveInterval: 1min~60mins
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configEnergyReportInterval(_ reportInterval: Int,
                                              saveInterval: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if reportInterval < 1 || reportInterval > 60 || saveInterval < 1 || saveInterval > 60 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let reportValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(reportInterval), byteLen: 1)
        let saveValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(saveInterval), byteLen: 1)
        let commandString = "ed014402" + saveValue + reportValue
        configData(withTaskID: .configEnergyIntervalParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// When the percentage change in power exceeds power change value, device will immediately store the energy data.
    /// - Parameters:
    ///   - value: 1%~100%
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configPowerChangeValue(_ value: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 100 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed014501" + valueString
        configData(withTaskID: .configPowerChangeValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure device overvoltage protection information.
    /// - Parameters:
    ///   - isOn: Open function
    ///   - productModel: Specification and model of the equipment
    ///   - overThreshold: Overvoltage protection value, Europe and France: 231~264V, U.K: 231~264V, America: 121~138V.
    ///   - timeThreshold: 1s~30s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configOverVoltage(_ isOn: Bool,
                                     productModel: MKMPSwiftProductModel,
                                     overThreshold: Int,
                                     timeThreshold: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        var minValue = 231
        var maxValue = 264
        if productModel == .america {
            // 美规
            minValue = 121
            maxValue = 138
        }
        if overThreshold < minValue || overThreshold > maxValue || timeThreshold < 1 || timeThreshold > 30 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let status = (isOn ? "01" : "00")
        let overValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(overThreshold), byteLen: 2)
        let timeValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeThreshold), byteLen: 1)
        let commandString = "ed014704" + status + overValueString + timeValueString
        configData(withTaskID: .configOverVoltage,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure device sagvoltage protection information.
    /// - Parameters:
    ///   - isOn: Open function
    ///   - productModel: Specification and model of the equipment
    ///   - overThreshold: Sagvoltage protection value, Europe and France: 196~229V, U.K: 196~229V, America: 102~119V.
    ///   - timeThreshold: 1s~30s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configSagVoltage(_ isOn: Bool,
                                    productModel: MKMPSwiftProductModel,
                                    overThreshold: Int,
                                    timeThreshold: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        var minValue = 196
        var maxValue = 229
        if productModel == .america {
            // 美规
            minValue = 102
            maxValue = 119
        }
        if overThreshold < minValue || overThreshold > maxValue || timeThreshold < 1 || timeThreshold > 30 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let status = (isOn ? "01" : "00")
        let overValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(overThreshold), byteLen: 1)
        let timeValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeThreshold), byteLen: 1)
        let commandString = "ed014803" + status + overValueString + timeValueString
        configData(withTaskID: .configSagVoltage,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure device overcurrent protection information.
    /// - Parameters:
    ///   - isOn: Open function
    ///   - productModel: Specification and model of the equipment
    ///   - overThreshold: Overcurrent protection value, Europe and France: 1~192(0.1A), U.K: 1~156(0.1A), America: 1~180(0.1A).
    ///   - timeThreshold: 1s~30s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configOverCurrent(_ isOn: Bool,
                                     productModel: MKMPSwiftProductModel,
                                     overThreshold: Int,
                                     timeThreshold: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        var minValue = 1
        var maxValue = 192
        if productModel == .america {
            // 美规
            minValue = 1
            maxValue = 180
        } else if productModel == .uk {
            // 英规
            minValue = 1
            maxValue = 156
        }
        if overThreshold < minValue || overThreshold > maxValue || timeThreshold < 1 || timeThreshold > 30 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let status = (isOn ? "01" : "00")
        let overValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(overThreshold), byteLen: 1)
        let timeValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeThreshold), byteLen: 1)
        let commandString = "ed014903" + status + overValueString + timeValueString
        configData(withTaskID: .configOverCurrent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure device overload protection information.
    /// - Parameters:
    ///   - isOn: Open function
    ///   - productModel: Specification and model of the equipment
    ///   - overThreshold: Overload protection value, Europe and France: 10~4416W, U.K: 10~3558W, America: 10~2160W.
    ///   - timeThreshold: 1s~30s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configOverLoad(_ isOn: Bool,
                                  productModel: MKMPSwiftProductModel,
                                  overThreshold: Int,
                                  timeThreshold: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        var minValue = 10
        var maxValue = 4416
        if productModel == .america {
            // 美规
            minValue = 10
            maxValue = 2160
        } else if productModel == .uk {
            // 英规
            minValue = 10
            maxValue = 3588
        }
        if overThreshold < minValue || overThreshold > maxValue || timeThreshold < 1 || timeThreshold > 30 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let status = (isOn ? "01" : "00")
        let overValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(overThreshold), byteLen: 2)
        let timeValueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeThreshold), byteLen: 1)
        let commandString = "ed014a04" + status + overValueString + timeValueString
        configData(withTaskID: .configOverLoad,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the notification status when the device load status changes.
    /// - Parameters:
    ///   - startIsOn: Load Start Notification Is On.
    ///   - stopIsOn: Load Stop Notification Is On.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configLoadStatusNotifications(_ startIsOn: Bool,
                                                 stopIsOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let startValue = (startIsOn ? "01" : "00")
        let stopValue = (stopIsOn ? "01" : "00")
        let commandString = "ed014b02" + startValue + stopValue
        configData(withTaskID: .configLoadStatusNotifications,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the negative number P0 of the socket when the socket is not included in the load.
    /// - Parameters:
    ///   - threshold: 1~10(0.1W)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configLoadStatusThreshold(_ threshold: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 10 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed014c01" + value
        configData(withTaskID: .configLoadStatusThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Power Indicator Color
    /// - Parameters:
    ///   - colorType: colorType
    ///   - colorProtocol: MKMPSwiftLEDColorConfigProtocol,Note: When colorType is one of transitionSmoothly
    ///     and transitionDirectly, it cannot be empty, other types are not checked.
    ///   - productModel: Product model of the device.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configPowerIndicatorColor(_ colorType: MKMPSwiftLEDColorType,
                                             colorProtocol: MKMPSwiftLEDColorConfigProtocol?,
                                             productModel: MKMPSwiftProductModel,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if !MKMPSwiftSDKDataAdopter.checkLEDColorParams(colorType,
                                                       colorProtocol: colorProtocol,
                                                       productModel: productModel) {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let typeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorType.rawValue), byteLen: 1)
        let blue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorProtocol?.b_color ?? 0), byteLen: 2)
        let green = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorProtocol?.g_color ?? 0), byteLen: 2)
        let yellow = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorProtocol?.y_color ?? 0), byteLen: 2)
        let orange = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorProtocol?.o_color ?? 0), byteLen: 2)
        let red = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorProtocol?.r_color ?? 0), byteLen: 2)
        let purple = MKSwiftBleSDKAdopter.fetchHexValue(UInt(colorProtocol?.p_color ?? 0), byteLen: 2)
        let commandString = "ed014d0d" + typeString + blue + green + yellow + orange + red + purple
        configData(withTaskID: .configPowerIndicatorColor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameters:
    ///   - timeZone: -24~28  //(The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00.eg:timeZone = -23 ,--> UTC-11:30)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed014e01" + zoneString
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The report interval of countdown payloads.
    /// - Parameters:
    ///   - interval: 10s~60s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configCountDownReportInterval(_ interval: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 60 {
            failedBlock(MKMPSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed014f01" + valueString
        configData(withTaskID: .configCountDownReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Network Indicator Status/Power Indicator Status
    /// - Parameters:
    ///   - network: isOn
    ///   - power: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configNetworkIndicatorStatus(_ network: Bool,
                                               powerIndicatorStatus power: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let powerValue = (power ? "01" : "00")
        let networkValue = (network ? "01" : "00")
        let commandString = "ed015002" + powerValue + networkValue
        configData(withTaskID: .configLEDIndicator,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Device Control

    /// Configure the switch status of device.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configSwitchStatus(_ isOn: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01610101" : "ed01610100")
        configDeviceControlData(withTaskID: .configSwitchStatus,
                                data: commandString,
                                sucBlock: sucBlock,
                                failedBlock: failedBlock)
    }

    /// Restart the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configDeviceControlData(withTaskID: .restartDevice,
                                data: "ed016600",
                                sucBlock: sucBlock,
                                failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameters:
    ///   - timestamp: UTC
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed016904" + value
        configDeviceControlData(withTaskID: .configDeviceTime,
                                data: commandString,
                                sucBlock: sucBlock,
                                failedBlock: failedBlock)
    }

    /// Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configDeviceControlData(withTaskID: .factoryReset,
                                data: "ed016a00",
                                sucBlock: sucBlock,
                                failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKMPSwiftInterface {

    /// 通过自定义特征下发配置命令
    static func configData(withTaskID taskID: MKMPSwiftTaskOperationID,
                           data: String,
                           sucBlock: (() -> Void)?,
                           failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_custom
        MKMPSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            guard successValue(returnData) else {
                failedBlock(MKMPSwiftError.operation("Set parameter error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }

    /// 通过设备控制特征下发配置命令
    static func configDeviceControlData(withTaskID taskID: MKMPSwiftTaskOperationID,
                                        data: String,
                                        sucBlock: (() -> Void)?,
                                        failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_deviceControl
        MKMPSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            guard successValue(returnData) else {
                failedBlock(MKMPSwiftError.operation("Set parameter error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }

    /// 兼容字典中 Bool / NSNumber / 字符串形式的成功标识取值
    private static func successValue(_ returnData: [String: Any]) -> Bool {
        let result = returnData["result"] as? [String: Any]
        let successValue = result?["success"]
        if let flag = successValue as? Bool {
            return flag
        }
        if let flag = successValue as? NSNumber {
            return flag.boolValue
        }
        if let flag = successValue as? String {
            return (flag == "1" || flag == "01" || flag.lowercased() == "true")
        }
        return false
    }
}
