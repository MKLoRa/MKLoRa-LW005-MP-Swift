//
//  MKMPSwiftInterface+Read.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 读接口（对应 OC `MKMPInterface.h` 中的全部 `+ mp_readXxxWithSucBlock:failedBlock:`）

public extension MKMPSwiftInterface {

    // MARK: - Device Service Information

    /// Read product model
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKMPSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_deviceModel,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device firmware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readFirmware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKMPSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_firmware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device hardware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readHardware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKMPSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_hardware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device software information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readSoftware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKMPSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_software,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKMPSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_manufacturer,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    // MARK: - LoRaWAN

    /// Read LoRaWAN network access type.
    ///
    /// 1:ABP  2:OTAA
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanModem(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem,
                 cmdFlag: "01",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanDEVEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI,
                 cmdFlag: "02",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanAPPEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI,
                 cmdFlag: "03",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanAPPKEY(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY,
                 cmdFlag: "04",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanDEVADDR(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR,
                 cmdFlag: "05",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanAPPSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY,
                 cmdFlag: "06",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanNWKSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY,
                 cmdFlag: "07",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the region information of LoRaWAN.
    ///
    /// 0:AS923 1:AU915 2:CN470 3:CN779 4:EU433 5:EU868 6:KR920 7:IN865 8:US915 9:RU864
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanRegion(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion,
                 cmdFlag: "08",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the work mode of LoRaWAN.
    ///
    /// 0:Class A.  2:Class C.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanClassType(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanClassType,
                 cmdFlag: "09",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan upstream data type.
    ///
    /// 0:Non-acknowledgement frame. 1:Confirm the frame.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanMessageType(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanMessageType,
                 cmdFlag: "0a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan CH.It is only used for US915,AU915,CN470.
    ///
    /// ```
    /// [
    ///   "CHL": "0",
    ///   "CHH": "2"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanCH(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH,
                 cmdFlag: "0b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.It is only used for EU868,CN779, EU433 and RU864.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanDutyCycleStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus,
                 cmdFlag: "0c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan DR.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    ///
    /// ```
    /// [
    ///   "DR": "1"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanDR(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR,
                 cmdFlag: "0d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Uplink Strategy Of Lorawan.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "transmissions": "1",
    ///   "DRL": "0",         // DR For Payload Low.
    ///   "DRH": "1"          // DR For Payload High.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanUplinkStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy,
                 cmdFlag: "0e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The Max retransmission times Of Lorawan.(Only for the message type is confirmed.)
    ///
    /// ```
    /// [
    ///   "number": "2"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanMaxRetransmissionTimes(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanMaxRetransmissionTimes,
                 cmdFlag: "0f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanTimeSyncInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval,
                 cmdFlag: "10",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Network Check Interval Of Lorawan.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanNetworkCheckInterval(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkCheckInterval,
                 cmdFlag: "11",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - BLE Params

    /// Read the broadcast name of the device.
    ///
    /// ```
    /// [
    ///   "deviceName": "MOKO"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readDeviceName(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName,
                 cmdFlag: "21",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read device broadcast time interval.(Unit:100ms)
    ///
    /// ```
    /// [
    ///   "interval": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readAdvInterval(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAdvInterval,
                 cmdFlag: "22",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    ///
    /// ```
    /// [
    ///   "txPower": "0dBm"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readTxPower(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower,
                 cmdFlag: "23",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Bluetooth connection status of the device.
    ///
    /// ```
    /// [
    ///   "connectable": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readDeviceConnectable(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceConnectable,
                 cmdFlag: "24",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Is a password required when the device is connected.
    ///
    /// ```
    /// [
    ///   "need": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readConnectationNeedPassword(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readConnectationNeedPassword,
                 cmdFlag: "25",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the connected device requires a password, read the current connection password.
    ///
    /// ```
    /// [
    ///   "password": "xxxxxxxxx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readPassword(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword,
                 cmdFlag: "25",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 功能参数

    /// Default Operating mode after the device is repowered.
    ///
    /// ```
    /// [
    ///   "mode": "1"    // 0: Off mode  1:On mode  2:Revert to last mode
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readRepoweredDefaultMode(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readRepoweredDefaultMode,
                 cmdFlag: "41",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The report interval of switch payloads.
    ///
    /// ```
    /// [
    ///   "interval": "66"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readReportIntervalOfSwitchPayloads(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReportIntervalOfSwitchPayloads,
                 cmdFlag: "42",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The report interval of electricity payloads.
    ///
    /// ```
    /// [
    ///   "interval": "66"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readReportIntervalOfElectricity(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReportIntervalOfElectricity,
                 cmdFlag: "43",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the energy storage and reporting interval.
    ///
    /// ```
    /// [
    ///   "saveInterval": "60",
    ///   "repoertInterval": "60"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readEnergyIntervalParams(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readEnergyIntervalParams,
                 cmdFlag: "44",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the percentage change in power exceeds power change value, device will immediately store the energy data.
    ///
    /// ```
    /// [
    ///   "value": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readPowerChangeValue(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPowerChangeValue,
                 cmdFlag: "45",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the specifications of the device.
    ///
    /// ```
    /// [
    ///   "specification": "0"   // 0:European and French  1:U.S.  2:U.K
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readSpecificationsOfDevice(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSpecificationsOfDevice,
                 cmdFlag: "46",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read device overvoltage protection information.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "overThreshold": "100",   // V
    ///   "timeThreshold": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readOverVoltageProtection(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOverVoltageProtection,
                 cmdFlag: "47",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read device sagvoltage protection information.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "overThreshold": "10",    // V
    ///   "timeThreshold": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readSagVoltageProtection(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSagVoltageProtection,
                 cmdFlag: "48",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read device overcurrent protection information.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "overThreshold": "10",    // Unit:0.1A
    ///   "timeThreshold": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readOverCurrentProtection(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOverCurrentProtection,
                 cmdFlag: "49",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read device overload protection information.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "overThreshold": "100",   // W
    ///   "timeThreshold": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readOverLoadProtection(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOverLoadProtection,
                 cmdFlag: "4a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the notification status when the device load status changes.
    ///
    /// ```
    /// [
    ///   "loadStart": false,
    ///   "loadStop": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLoadStatusNotifications(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLoadStatusNotifications,
                 cmdFlag: "4b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the negative number P0 of the socket when the socket is not included in the load.
    ///
    /// ```
    /// [
    ///   "value": "6"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLoadStatusThreshold(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLoadStatusThreshold,
                 cmdFlag: "4c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Power Indicator Color
    ///
    /// ```
    /// [
    ///   "colorType": "0",
    ///   "blue": "66",
    ///   "green": "77",
    ///   "yellow": "88",
    ///   "orange": "99",
    ///   "red": "100",
    ///   "purple": "110"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readPowerIndicatorColor(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPowerIndicatorColor,
                 cmdFlag: "4d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the time zone of the device.
    ///
    /// ```
    /// [
    ///   "timeZone": -23       // UTC-11:30
    /// ]
    /// ```
    /// -24~28((The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00))
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readTimeZone(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone,
                 cmdFlag: "4e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The report interval of countdown payloads.
    ///
    /// ```
    /// [
    ///   "interval": "15"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readCountDownReportInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readCountDownReportInterval,
                 cmdFlag: "4f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Network Indicator Status/Power Indicator Status
    ///
    /// ```
    /// [
    ///   "powerStatus": true,
    ///   "networkStatus": false
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLEDIndicatorStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLEDIndicatorStatus,
                 cmdFlag: "50",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Device Control

    /// Read the switch status of device.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readSwitchStatus(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readDeviceControlData(withTaskID: .readSwitchStatus,
                              cmdFlag: "61",
                              sucBlock: sucBlock,
                              failedBlock: failedBlock)
    }

    /// Read the current network status of LoRaWAN.
    ///
    /// 0:Connecting  1:OTAA network access or ABP mode.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLorawanNetworkStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readDeviceControlData(withTaskID: .readLorawanNetworkStatus,
                              cmdFlag: "62",
                              sucBlock: sucBlock,
                              failedBlock: failedBlock)
    }

    /// Read device load status.
    ///
    /// ```
    /// [
    ///   "load": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readLoadStatus(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readDeviceControlData(withTaskID: .readLoadStatus,
                              cmdFlag: "63",
                              sucBlock: sucBlock,
                              failedBlock: failedBlock)
    }

    /// Read the Electricity of the device.
    ///
    /// ```
    /// [
    ///   "voltage": "110.2",            // (V)
    ///   "current": "0.001",            // (A)
    ///   "power": "1.1",                // (W)
    ///   "frequencyOfCurrent": "1.111", // Frequency of current(Hz)
    ///   "powerFactor": "1"             // Power factor(%)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readElectricityData(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readDeviceControlData(withTaskID: .readElectricityData,
                              cmdFlag: "64",
                              sucBlock: sucBlock,
                              failedBlock: failedBlock)
    }

    /// Read the Energy of the device.
    ///
    /// ```
    /// [
    ///   "totalRounds": "10000",
    ///   "lastHourRounds": "100",
    ///   "EC": "50"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readEnergyData(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readDeviceControlData(withTaskID: .readEnergyData,
                              cmdFlag: "65",
                              sucBlock: sucBlock,
                              failedBlock: failedBlock)
    }

    /// Read the mac address of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mp_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readDeviceControlData(withTaskID: .readMacAddress,
                              cmdFlag: "68",
                              sucBlock: sucBlock,
                              failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKMPSwiftInterface {

    /// 通过自定义特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readData(withTaskID taskID: MKMPSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKMPSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_custom,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }

    /// 通过设备控制特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readDeviceControlData(withTaskID taskID: MKMPSwiftTaskOperationID,
                                              cmdFlag: String,
                                              sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKMPSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKMPSwiftCentralManager.shared.peripheral()?.mk_mp_deviceControl,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }
}
