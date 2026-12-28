//
//  MKMPSwiftOperationID.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

/// 通信任务 ID（对应 OC `mk_mp_taskOperationID`）
public enum MKMPSwiftTaskOperationID: Int, CaseIterable, Sendable {
    case `default` = 0

    // MARK: - Read
    /// 读取产品型号
    case readDeviceModel = 1
    /// 读取固件版本
    case readFirmware = 2
    /// 读取硬件类型
    case readHardware = 3
    /// 读取软件版本
    case readSoftware = 4
    /// 读取厂商信息
    case readManufacturer = 5
    /// 读取产品类型
    case readDeviceType = 6

    // MARK: - 密码特征
    /// 连接设备时候发送密码
    case connectPassword = 7

    // MARK: - 设备LoRa参数读取
    /// 读取LoRaWAN入网类型
    case readLorawanModem = 8
    /// 读取LoRaWAN DEVEUI
    case readLorawanDEVEUI = 9
    /// 读取LoRaWAN APPEUI
    case readLorawanAPPEUI = 10
    /// 读取LoRaWAN APPKEY
    case readLorawanAPPKEY = 11
    /// 读取LoRaWAN DEVADDR
    case readLorawanDEVADDR = 12
    /// 读取LoRaWAN APPSKEY
    case readLorawanAPPSKEY = 13
    /// 读取LoRaWAN NWKSKEY
    case readLorawanNWKSKEY = 14
    /// 读取LoRaWAN频段
    case readLorawanRegion = 15
    /// 读取LoRaWAN工作模式
    case readLorawanClassType = 16
    /// 读取上行数据类型
    case readLorawanMessageType = 17
    /// 读取LoRaWAN CH
    case readLorawanCH = 18
    /// 读取dutycyle
    case readLorawanDutyCycleStatus = 19
    /// 读取LoRaWAN DR
    case readLorawanDR = 20
    /// 读取LoRaWAN数据发送策略
    case readLorawanUplinkStrategy = 21
    /// 读取LoRaWAN重传次数
    case readLorawanMaxRetransmissionTimes = 22
    /// 读取同步时间同步间隔
    case readLorawanDevTimeSyncInterval = 23
    /// 读取网络确认间隔
    case readLorawanNetworkCheckInterval = 24

    // MARK: - 蓝牙参数读取
    /// 读取设备广播名称
    case readDeviceName = 25
    /// 读取广播间隔
    case readAdvInterval = 26
    /// 读取发射功率
    case readTxPower = 27
    /// 读取可连接状态
    case readDeviceConnectable = 28
    /// 读取密码开关
    case readConnectationNeedPassword = 29
    /// 读取设备连接密码
    case readPassword = 30

    // MARK: - 功能参数读取
    /// 读取设备开关默认上电状态
    case readRepoweredDefaultMode = 31
    /// 读取开关状态上报间隔
    case readReportIntervalOfSwitchPayloads = 32
    /// 读取电量上报间隔
    case readReportIntervalOfElectricity = 33
    /// 读取电能存储与上报间隔
    case readEnergyIntervalParams = 34
    /// 读取功率变化存储阈值
    case readPowerChangeValue = 35
    /// 读取设备规格
    case readSpecificationsOfDevice = 36
    /// 读取过压保护信息
    case readOverVoltageProtection = 37
    /// 读取欠压保护信息
    case readSagVoltageProtection = 38
    /// 读取过流保护信息
    case readOverCurrentProtection = 39
    /// 读取过载保护信息
    case readOverLoadProtection = 40
    /// 读取负载通知开关
    case readLoadStatusNotifications = 41
    /// 读取P0状态
    case readLoadStatusThreshold = 42
    /// 读取功率指示灯
    case readPowerIndicatorColor = 43
    /// 读取设备时区
    case readTimeZone = 44
    /// 读取倒计时通知间隔
    case readCountDownReportInterval = 45
    /// 读取网络和电源指示灯开关状态
    case readLEDIndicatorStatus = 46

    // MARK: - 设备控制参数读取
    /// 读取设备开关状态
    case readSwitchStatus = 47
    /// 读取LoRaWAN网络状态
    case readLorawanNetworkStatus = 48
    /// 读取负载状态
    case readLoadStatus = 49
    /// 读取电量信息
    case readElectricityData = 50
    /// 读取电能信息
    case readEnergyData = 51
    /// 读取mac地址
    case readMacAddress = 52

    // MARK: - 设备LoRa参数配置
    /// 配置LoRaWAN的入网类型
    case configModem = 53
    /// 配置LoRaWAN的devEUI
    case configDEVEUI = 54
    /// 配置LoRaWAN的appEUI
    case configAPPEUI = 55
    /// 配置LoRaWAN的appKey
    case configAPPKEY = 56
    /// 配置LoRaWAN的DevAddr
    case configDEVADDR = 57
    /// 配置LoRaWAN的APPSKEY
    case configAPPSKEY = 58
    /// 配置LoRaWAN的NwkSKey
    case configNWKSKEY = 59
    /// 配置LoRaWAN的region
    case configRegion = 60
    /// 配置LoRaWAN的Class type
    case configClassType = 61
    /// 配置LoRaWAN的message type
    case configMessageType = 62
    /// 配置LoRaWAN的CH值
    case configCHValue = 63
    /// 配置LoRaWAN的duty cycle
    case configDutyCycleStatus = 64
    /// 配置LoRaWAN的DR值
    case configDRValue = 65
    /// 配置LoRaWAN数据发送策略
    case configUplinkStrategy = 66
    /// 配置LoRaWAN的重传次数
    case configMaxRetransmissionTimes = 67
    /// 配置LoRaWAN的同步指令间隔
    case configTimeSyncInterval = 68
    /// 配置LoRaWAN的LinkCheckReq间隔
    case configNetworkCheckInterval = 69

    // MARK: - 蓝牙参数
    /// 配置设备广播名称
    case configDeviceName = 70
    /// 配置广播间隔
    case configAdvInterval = 71
    /// 配置txPower
    case configTxPower = 72
    /// 配置可连接状态
    case configConnectableStatus = 73
    /// 配置密码开关
    case configNeedPassword = 74
    /// 配置密码
    case configPassword = 75

    // MARK: - 功能参数
    /// 配置设备开关默认上电状态
    case configRepoweredDefaultMode = 76
    /// 配置开关状态上报间隔
    case configReportIntervalOfSwitchPayloads = 77
    /// 配置电量上报间隔
    case configReportIntervalOfElectricity = 78
    /// 配置电能存储与上报间隔
    case configEnergyIntervalParams = 79
    /// 配置功率变化存储阈值
    case configPowerChangeValue = 80
    /// 配置过压保护信息
    case configOverVoltage = 81
    /// 配置欠压保护信息
    case configSagVoltage = 82
    /// 配置过流保护信息
    case configOverCurrent = 83
    /// 配置过载保护信息
    case configOverLoad = 84
    /// 配置负载通知开关
    case configLoadStatusNotifications = 85
    /// 配置P0
    case configLoadStatusThreshold = 86
    /// 配置功率指示灯
    case configPowerIndicatorColor = 87
    /// 配置时区
    case configTimeZone = 88
    /// 配置倒计时通知间隔
    case configCountDownReportInterval = 89
    /// 配置网络和电源指示灯状态
    case configLEDIndicator = 90

    // MARK: - 设备控制参数配置
    /// 配置设备开关状态
    case configSwitchStatus = 91
    /// 配置设备重新入网
    case restartDevice = 92
    /// 同步时间
    case configDeviceTime = 93
    /// 设备恢复出厂设置
    case factoryReset = 94
}
