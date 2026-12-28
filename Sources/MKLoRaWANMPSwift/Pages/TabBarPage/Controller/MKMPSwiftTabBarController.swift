//
//  MKMPSwiftTabBarController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

// MARK: - Delegate

/// 对应 OC `MKMPTabBarControllerDelegate`
public protocol MKMPSwiftTabBarControllerDelegate: NSObjectProtocol {

    /// 返回到扫描页面，肯定需要开启扫描，当 dfu 升级之后返回扫描页面，则需要重新设置扫描代理
    /// - Parameter need: true:DFU 升级情况下返回，需要设置扫描代理；false: 不需要重设代理
    func mk_mp_needResetScanDelegate(_ need: Bool)
}

// MARK: - TabBarController

/// TabBar 页面（对应 OC `MKMPTabBarController`）。
///
/// OC 用 `@dynamic delegate` 把 `delegate` 重声明为 `MKMPTabBarControllerDelegate`，
/// Swift 不允许用不同的协议类型覆盖 `UITabBarController.delegate`，
/// 因此业务代理命名为 `mpDelegate`，用法为 `tabBarController.mpDelegate = self`。
public class MKMPSwiftTabBarController: UITabBarController {

    /// 业务代理（替代 OC 中被重声明的 `delegate`）
    public weak var mpDelegate: MKMPSwiftTabBarControllerDelegate?

    /// 当触发
    /// 01:表示连接成功后，1分钟内没有通过密码验证（未输入密码，或者连续输入密码错误）认为超时，返回结果， 然后断开连接
    /// 02:修改密码成功后，返回结果，断开连接
    /// 03:连续三分钟设备没有数据通信断开，返回结果，断开连接
    /// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
    /// 05:设备变为不可连接
    private var disconnectType = false

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        let contained = navigationController?.viewControllers.contains(self) ?? false
        if !contained {
            MKMPSwiftCentralManager.shared.disconnect()
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubPages()
        addNotifications()
    }

    // MARK: - Notification

    private func addNotifications() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(gotoScanPage),
                                               name: .mk_mp_popToRootViewControllerNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(dfuUpdateComplete),
                                               name: .mk_mp_centralDeallocNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(centralManagerStateChanged),
                                               name: .mk_mp_centralManagerStateChangedNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(disconnectTypeNotification(_:)),
                                               name: .mk_mp_deviceDisconnectTypeNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceConnectStateChanged),
                                               name: .mk_mp_peripheralConnectStateChangedNotification,
                                               object: nil)
    }

    // MARK: - notes

    @objc private func gotoScanPage() {
        dismiss(animated: true) { [weak self] in
            self?.mpDelegate?.mk_mp_needResetScanDelegate(false)
        }
    }

    @objc private func dfuUpdateComplete() {
        dismiss(animated: true) { [weak self] in
            self?.mpDelegate?.mk_mp_needResetScanDelegate(true)
        }
    }

    @objc private func disconnectTypeNotification(_ note: Notification) {
        let type = note.userInfo?["type"] as? String ?? ""
        // 02:修改密码成功后，返回结果，断开连接
        // 03:连续两分钟设备没有数据通信断开，返回结果，断开连接
        // 04:重启设备
        // 05:设备变为不可连接状态
        disconnectType = true
        if type == "02" {
            showAlertWithMsg("Password changed successfully! Please reconnect the device.", title: "Change Password")
            return
        }
        if type == "03" {
            showAlertWithMsg("No data communication for 3 minutes, the device is disconnected.", title: "")
            return
        }
        if type == "04" {
            showAlertWithMsg("Reboot successfully!Please reconnect the device.", title: "Dismiss")
            return
        }
        // 异常断开
        let msg = "Device disconnected for unknown reason.(\(type))"
        showAlertWithMsg(msg, title: "Dismiss")
    }

    @objc private func centralManagerStateChanged() {
        if disconnectType {
            return
        }
        if MKMPSwiftCentralManager.shared.centralStatus() != .enable {
            showAlertWithMsg("The current system of bluetooth is not available!", title: "Dismiss")
        }
    }

    @objc private func deviceConnectStateChanged() {
        if disconnectType {
            return
        }
        showAlertWithMsg("The device is disconnected.", title: "Dismiss")
    }

    // MARK: - private method

    private func showAlertWithMsg(_ msg: String, title: String) {
        // 让setting页面推出的alert消失
        NotificationCenter.default.post(name: .mk_mp_needDismissAlert, object: nil)
        // 让所有MKPickView消失
        NotificationCenter.default.post(name: Notification.Name("mk_customUIModule_dismissPickView"), object: nil)

        let confirmAction = MKSwiftAlertViewAction(title: "OK") { [weak self] in
            guard let self = self else { return }
            self.gotoScanPage()
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(confirmAction)
        alertView.showAlert(title: title,
                            message: msg,
                            notificationName: Notification.Name.mk_mp_needDismissAlert.rawValue)
    }

    private func loadSubPages() {
        // LORA 页面
        let loraPage = MKLoRaSwiftController()
        loraPage.pageProtocol = MKMPSwiftLoRaPageModel()
        loraPage.tabBarItem.title = "LORA"
        loraPage.tabBarItem.image = MKMPSwiftResource.icon(name: "mp_lora_tabBarUnselected")
        loraPage.tabBarItem.selectedImage = MKMPSwiftResource.icon(name: "mp_lora_tabBarSelected")
        let advNav = MKSwiftBaseNavigationController(rootViewController: loraPage)

        // GENERAL 页面
        let setting = MKMPSwiftGeneralController()
        setting.tabBarItem.title = "GENERAL"
        setting.tabBarItem.image = MKMPSwiftResource.icon(name: "mp_setting_tabBarUnselected")
        setting.tabBarItem.selectedImage = MKMPSwiftResource.icon(name: "mp_setting_tabBarSelected")
        let settingPage = MKSwiftBaseNavigationController(rootViewController: setting)

        // BLUETOOTH 页面
        let bleSettingPage = MKMPSwiftBleSettingsController()
        bleSettingPage.tabBarItem.title = "BLUETOOTH"
        bleSettingPage.tabBarItem.image = MKMPSwiftResource.icon(name: "mp_bleSettings_tabBarUnselected")
        bleSettingPage.tabBarItem.selectedImage = MKMPSwiftResource.icon(name: "mp_bleSettings_tabBarSelected")
        let bleNav = MKSwiftBaseNavigationController(rootViewController: bleSettingPage)

        // DEVICE 页面
        let deviceInfo = MKMPSwiftDeviceSettingController()
        deviceInfo.tabBarItem.title = "DEVICE"
        deviceInfo.tabBarItem.image = MKMPSwiftResource.icon(name: "mp_device_tabBarUnselected")
        deviceInfo.tabBarItem.selectedImage = MKMPSwiftResource.icon(name: "mp_device_tabBarSelected")
        let deviceInfoPage = MKSwiftBaseNavigationController(rootViewController: deviceInfo)

        viewControllers = [advNav, settingPage, bleNav, deviceInfoPage]
    }
}
