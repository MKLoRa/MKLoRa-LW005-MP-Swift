//
//  MKMPSwiftScanPageModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKBaseSwiftModule

/// 扫描到的设备模型（对应 OC `MKMPScanPageModel`）
public class MKMPSwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    public var macAddress: String = ""

    /// 电压，v
    public var voltage: String = ""

    /// 电流，A
    public var current: String = ""

    /// 有功功率，w
    public var power: String = ""

    /// 功率因数，单位1%
    public var powerFactor: String = ""

    /// 当前电流频率，单位Hz
    public var frequencyOfCurrent: String = ""

    /// 设备总累计电能
    public var energy: String = ""

    /// 开关状态
    public var switchStatus: Bool = false

    /// 有无负载
    public var load: Bool = false

    /// 是否过压
    public var overPressure: Bool = false

    /// 是否欠压
    public var underVoltage: Bool = false

    /// 是否过流
    public var overCurrent: Bool = false

    /// 是否过载
    public var overLoad: Bool = false

    /// 是否需要密码连接
    public var needPassword: Bool = false

    /// 是否可连接
    public var connectable: Bool = false

    public var txPower: Int = 0

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 扫描到的设备字典转 model（对应 OC `mk_modelWithJSON:`）
    public class func mk_modelWithJSON(_ dictionary: [String: Any]) -> MKMPSwiftScanPageModel {
        let dataModel = MKMPSwiftScanPageModel()
        dataModel.rssi = dictionary.mk_integerValue(forKey: "rssi", default: 0)
        dataModel.peripheral = dictionary["peripheral"] as? CBPeripheral
        dataModel.deviceName = dictionary.mk_stringValue(forKey: "deviceName", default: "") ?? ""
        dataModel.macAddress = dictionary.mk_stringValue(forKey: "macAddress", default: "") ?? ""
        dataModel.voltage = dictionary.mk_stringValue(forKey: "voltage", default: "") ?? ""
        dataModel.current = dictionary.mk_stringValue(forKey: "current", default: "") ?? ""
        dataModel.power = dictionary.mk_stringValue(forKey: "power", default: "") ?? ""
        dataModel.powerFactor = dictionary.mk_stringValue(forKey: "powerFactor", default: "") ?? ""
        dataModel.frequencyOfCurrent = dictionary.mk_stringValue(forKey: "frequencyOfCurrent", default: "") ?? ""
        dataModel.energy = dictionary.mk_stringValue(forKey: "energy", default: "") ?? ""
        dataModel.switchStatus = dictionary.mk_boolValue(forKey: "switchStatus", default: false)
        dataModel.load = dictionary.mk_boolValue(forKey: "load", default: false)
        dataModel.overPressure = dictionary.mk_boolValue(forKey: "overPressure", default: false)
        dataModel.underVoltage = dictionary.mk_boolValue(forKey: "underVoltage", default: false)
        dataModel.overCurrent = dictionary.mk_boolValue(forKey: "overCurrent", default: false)
        dataModel.overLoad = dictionary.mk_boolValue(forKey: "overLoad", default: false)
        dataModel.needPassword = dictionary.mk_boolValue(forKey: "needPassword", default: false)
        dataModel.connectable = dictionary.mk_boolValue(forKey: "connectable", default: false)
        dataModel.txPower = dictionary.mk_integerValue(forKey: "txPower", default: 0)
        return dataModel
    }
}
