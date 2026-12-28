//
//  MKMPSwiftDefines.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_mp_peripheralConnectStateChangedNotification =
        Notification.Name("mk_mp_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_mp_centralManagerStateChangedNotification =
        Notification.Name("mk_mp_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    ///
    /// After connecting the device, if no password is entered within one minute, it returns 0x01.
    /// After successful password change, it returns 0x02, the device has no data communication
    /// for three consecutive minutes, it returns 0x03, and the shutdown protocol is sent to make
    /// the device shut down and return 0x04. When the connectable state of the device becomes
    /// unconnectable, return 0x05.
    static let mk_mp_deviceDisconnectTypeNotification =
        Notification.Name("mk_mp_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_mp_centralConnectStatus`）
public enum MKMPSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_mp_centralManagerStatus`）
public enum MKMPSwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// LoRaWAN 频段（对应 OC `mk_mp_loraWanRegion`）
public enum MKMPSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case cn470
    case cn779
    case eu433
    case eu868
    case kr920
    case in865
    case us915
    case ru864
}

/// LoRaWAN 入网方式（对应 OC `mk_mp_loraWanModem`）
public enum MKMPSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_mp_loraWanMessageType`）
public enum MKMPSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// LoRaWAN Class 类型（对应 OC `mk_mp_loraWanClassType`）
public enum MKMPSwiftLoRaWANClassType: Int, Sendable {
    case classA = 0
    case classC
}

/// 设备上电后默认模式（对应 OC `mk_mp_repoweredDefaultMode`）
public enum MKMPSwiftRepoweredDefaultMode: Int, Sendable {
    /// Off mode
    case offMode = 0
    /// On mode
    case onMode
    /// Revert To Last Mode
    case revertToLastMode
}

/// 蓝牙发射功率（对应 OC `mk_mp_txPower`）
public enum MKMPSwiftTxPower: Int, Sendable {
    /// RadioTxPower:-40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
}

/// 设备规格（对应 OC `mk_mp_productModel`）
public enum MKMPSwiftProductModel: Int, Sendable {
    /// Europe and France
    case fe = 0
    /// America
    case america
    /// UK
    case uk
}

/// 功率指示灯颜色类型（对应 OC `mk_mp_ledColorType`）
public enum MKMPSwiftLEDColorType: Int, Sendable {
    case transitionDirectly = 0
    case transitionSmoothly
    case white
    case red
    case green
    case blue
    case orange
    case cyan
    case purple
}

// MARK: - 协议

/// 功率指示灯颜色配置（对应 OC `mk_mp_ledColorConfigProtocol`）
public protocol MKMPSwiftLEDColorConfigProtocol: AnyObject {

    /// Blue.
    /// European and French specifications:1 <=  b_color <= 4411.
    /// American specifications:1 <=  b_color <= 2155.
    /// British specifications:1 <=  b_color <= 3584.
    var b_color: Int { get set }

    /// Green.
    /// European and French specifications:b_color < g_color <= 4412.
    /// American specifications:b_color < g_color <= 2156.
    /// British specifications:b_color < g_color <= 3584.
    var g_color: Int { get set }

    /// Yellow.
    /// European and French specifications:g_color < y_color <= 4413.
    /// American specifications:g_color < y_color <= 2157.
    /// British specifications:g_color < y_color <= 3585.
    var y_color: Int { get set }

    /// Orange.
    /// European and French specifications:y_color < o_color <= 4414.
    /// American specifications:y_color < o_color <= 2158.
    /// British specifications:y_color < o_color <= 3586.
    var o_color: Int { get set }

    /// Red.
    /// European and French specifications:o_color < r_color <= 4415.
    /// American specifications:o_color < r_color <= 2159.
    /// British specifications:o_color < r_color <= 3587.
    var r_color: Int { get set }

    /// Purple.
    /// European and French specifications:r_color < p_color <=  4416.
    /// American specifications:r_color < p_color <=  2160.
    /// British specifications:r_color < p_color <=  3588.
    var p_color: Int { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_mp_centralManagerScanDelegate`）
public protocol MKMPSwiftCentralManagerScanDelegate: AnyObject {

    /// Scan to new device.
    ///
    /// ```
    /// [
    ///   "rssi": rssi,
    ///   "peripheral": peripheral,
    ///   "deviceName": "MOKO",
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "voltage": "3.3",            // V
    ///   "current": "0.001",          // A
    ///   "power": "1.1",              // W
    ///   "powerFactor": "1",          // %
    ///   "frequencyOfCurrent": "1.1", // Hz
    ///   "energy": "100",
    ///   "switchStatus": false,
    ///   "load": false,
    ///   "overPressure": false,
    ///   "underVoltage": false,
    ///   "overCurrent": false,
    ///   "overLoad": false,
    ///   "needPassword": false,
    ///   "connectable": true,
    ///   "txPower": 0
    /// ]
    /// ```
    func mk_mp_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKMPSwiftCentralManagerScanDelegate {

    /// Starts scanning equipment.
    func mk_mp_startScan() {}

    /// Stops scanning equipment.
    func mk_mp_stopScan() {}
}

// MARK: - 错误构造

public enum MKMPSwiftError {

    /// 中心管理器错误（domain: com.moko.MPCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.MPCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}
