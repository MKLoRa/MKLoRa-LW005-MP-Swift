//
//  MKMPSwiftInterface.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

/// MP SDK 对外接口（对应 OC `MKMPInterface`）
///
/// - 读接口（对应 OC `MKMPInterface.h` 中的 `+ mp_readXxxWithSucBlock:failedBlock:`）：
///   全部在 `MKMPSwiftInterface+Read.swift`
/// - 配置写入接口（对应 OC `MKMPInterface+MKMPConfig`）：`MKMPSwiftInterface+Config.swift`
///
/// 读接口调用方式：
/// `MKMPSwiftInterface.mp_readXxx(sucBlock:failedBlock:)`
///
/// 写接口调用方式：
/// `MKMPSwiftInterface.mp_configXxx(...sucBlock:failedBlock:)`
///
/// 成功回调返回 `[String: Any]`（`msg` / `code` / `result`），其中 `result` 为解析后的数据字典，
/// 具体字段见各方法注释（与 OC 头文件保持一致）。
public enum MKMPSwiftInterface {}
