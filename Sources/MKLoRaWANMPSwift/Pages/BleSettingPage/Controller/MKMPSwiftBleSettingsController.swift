//
//  MKMPSwiftBleSettingsController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftBleSettingsController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        return tableView
    }()

    /// ADV Name、ADV Interval
    private var section0List: [MKSwiftTextFieldCellModel] = []

    /// Connectable、Login Password
    private var section1List: [MKSwiftTextSwitchCellModel] = []

    /// Change Password
    private var section2List: [MKSwiftNormalTextCellModel] = []

    /// Tx Power
    private var section3List: [MKMPSwiftBleTxPowerCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKMPSwiftBleSettingsModel()

    private var passwordAsciiStr: String = ""

    private var confirmAsciiStr: String = ""

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDatasFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_mp_popToRootViewControllerNotification, object: nil)
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 3 {
            return 70
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1 || section == 3 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 2 && indexPath.row == 0 {
            if MKMPSwiftConnectModel.shared.hasPassword {
                // 有登录密码进来的才能修改密码，无登录密码进来的点击修改密码不响应
                configPassword()
            }
            return
        }
    }

    // MARK: - UITableViewDataSource

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return dataModel.needPassword ? section2List.count : 0
        }
        if section == 3 {
            return section3List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        let cell = MKMPSwiftBleTxPowerCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        cell.delegate = self
        return cell
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 设置密码

    private func configPassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {

        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.setPasswordToDevice()
        })
        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
            guard let self = self else { return }
            self.passwordAsciiStr = text
        })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
            guard let self = self else { return }
            self.confirmAsciiStr = text
        })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password",
                            message: msg,
                            notificationName: Notification.Name.mk_mp_needDismissAlert.rawValue)
    }

    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmpassword = confirmAsciiStr
        if !MKValid.isStringValid(password) || !MKValid.isStringValid(confirmpassword)
            || password.count != 8 || confirmpassword.count != 8 {
            view.showCentralToast("The password should be 8 characters.Please try again.")
            return
        }
        if password != confirmpassword {
            view.showCentralToast("Password do not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKMPSwiftInterface.mp_configPassword(password, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private method

    private func updateCellDatas() {
        let nameModel = section0List[0]
        nameModel.textFieldValue = dataModel.advName

        let intervalModel = section0List[1]
        intervalModel.textFieldValue = dataModel.advInterval

        let connectModel = section1List[0]
        connectModel.isOn = dataModel.connectable

        let passwordModel = section1List[1]
        passwordModel.isOn = dataModel.needPassword

        let txPowerModel = section3List[0]
        txPowerModel.txPower = dataModel.txPower

        tableView.reloadData()
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()

        for _ in 0 ..< 4 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "ADV Name"
        cellModel1.maxLength = 16
        cellModel1.textPlaceholder = "0 ~ 16Characters"
        cellModel1.textFieldType = .normal
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "ADV Interval"
        cellModel2.maxLength = 3
        cellModel2.unit = "x 100ms"
        cellModel2.textPlaceholder = "1 ~ 100"
        cellModel2.textFieldType = .realNumberOnly
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Connectable"
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Login Password"
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Change Password"
        cellModel.showRightIcon = true
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKMPSwiftBleTxPowerCellModel()
        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Bluetooth Settings"
        rightButton.setImage(MKMPSwiftResource.icon(name: "mp_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate

extension MKMPSwiftBleSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // adv name
            dataModel.advName = textValue
            section0List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            // interval
            dataModel.advInterval = textValue
            section0List[1].textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate

extension MKMPSwiftBleSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Connectable
            dataModel.connectable = isOn
            section1List[0].isOn = isOn
            return
        }
        if index == 1 {
            // Login Password
            dataModel.needPassword = isOn
            section1List[1].isOn = isOn
            tableView.reloadSections(IndexSet(integer: 2), with: .none)
            return
        }
    }
}

// MARK: - MKMPSwiftBleTxPowerCellDelegate

extension MKMPSwiftBleSettingsController: MKMPSwiftBleTxPowerCellDelegate {

    public func mk_mp_txPowerValueChanged(_ txPower: Int) {
        // Tx Power
        dataModel.txPower = txPower
    }
}
