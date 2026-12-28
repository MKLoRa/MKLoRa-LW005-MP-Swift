//
//  CBPeripheral+MKMPSwiftAdd.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var mk_mp_manufacturerKey: UInt8 = 0
private var mk_mp_deviceModelKey: UInt8 = 0
private var mk_mp_hardwareKey: UInt8 = 0
private var mk_mp_softwareKey: UInt8 = 0
private var mk_mp_firmwareKey: UInt8 = 0

private var mk_mp_passwordKey: UInt8 = 0
private var mk_mp_disconnectTypeKey: UInt8 = 0
private var mk_mp_customKey: UInt8 = 0
private var mk_mp_deviceControlKey: UInt8 = 0

private var mk_mp_passwordNotifySuccessKey: UInt8 = 0
private var mk_mp_disconnectTypeNotifySuccessKey: UInt8 = 0
private var mk_mp_customNotifySuccessKey: UInt8 = 0
private var mk_mp_deviceControlNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral + MP 特征管理

public extension CBPeripheral {

    // MARK: - 系统信息特征（R）

    /// 厂商信息
    var mk_mp_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号
    var mk_mp_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_deviceModelKey) as? CBCharacteristic
    }

    /// 硬件版本
    var mk_mp_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本
    var mk_mp_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_softwareKey) as? CBCharacteristic
    }

    /// 固件版本
    var mk_mp_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_firmwareKey) as? CBCharacteristic
    }

    // MARK: - 自定义特征

    /// 密码特征（W/N）
    var mk_mp_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var mk_mp_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var mk_mp_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_customKey) as? CBCharacteristic
    }

    /// 设备控制（W/N）
    var mk_mp_deviceControl: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_mp_deviceControlKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func mk_mp_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &mk_mp_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &mk_mp_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &mk_mp_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &mk_mp_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &mk_mp_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &mk_mp_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &mk_mp_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &mk_mp_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA03"):
                    objc_setAssociatedObject(self, &mk_mp_deviceControlKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
                setNotifyValue(true, for: characteristic)
            }
            return
        }
    }

    /// 监听通知成功的回调
    func mk_mp_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &mk_mp_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &mk_mp_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &mk_mp_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA03"):
            objc_setAssociatedObject(self, &mk_mp_deviceControlNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func mk_mp_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &mk_mp_customNotifySuccessKey) as? Bool) ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &mk_mp_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &mk_mp_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        let deviceControlSuccess = (objc_getAssociatedObject(self, &mk_mp_deviceControlNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess, deviceControlSuccess else {
            return false
        }
        guard mk_mp_manufacturer != nil,
              mk_mp_deviceModel != nil,
              mk_mp_hardware != nil,
              mk_mp_software != nil,
              mk_mp_firmware != nil else {
            return false
        }
        guard mk_mp_password != nil,
              mk_mp_disconnectType != nil,
              mk_mp_custom != nil,
              mk_mp_deviceControl != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func mk_mp_setNil() {
        objc_setAssociatedObject(self, &mk_mp_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_mp_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_deviceControlKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_mp_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_mp_deviceControlNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
