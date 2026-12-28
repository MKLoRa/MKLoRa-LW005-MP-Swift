//
//  MKMPSwiftModuleNotification.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

/// MP 模块内部使用的通知名（SDK 层的通知名见 `MKMPSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_mp_popToRootViewControllerNotification =
        Notification.Name("mk_mp_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_mp_centralDeallocNotification =
        Notification.Name("mk_mp_centralDeallocNotification")

    /// 需要关闭当前弹窗
    static let mk_mp_needDismissAlert = Notification.Name("mk_mp_needDismissAlert")

    /// DFU 升级开始
    static let mk_mp_startDfuProcessNotification =
        Notification.Name("mk_mp_startDfuProcessNotification")
}
