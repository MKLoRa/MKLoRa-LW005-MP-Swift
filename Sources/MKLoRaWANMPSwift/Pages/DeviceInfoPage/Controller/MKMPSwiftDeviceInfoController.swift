//
//  MKMPSwiftDeviceInfoController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftDeviceInfoController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Software Version
    private var section0List: [MKSwiftNormalTextCellModel] = []

    /// Firmware Version
    private var section1List: [MKLoRaSwiftTextButtonCellModel] = []

    /// Hardware Version
    private var section2List: [MKSwiftNormalTextCellModel] = []

    /// MAC Address、Product Model、Manufacturer
    private var section3List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKMPSwiftDeviceInfoModel()

    private var onlyBattery = false

    /// 用户进入dfu页面开启升级模式，返回该页面，不需要读取任何的数据
    private var isDfuModel = false

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !isDfuModel {
            // 用户进入dfu页面开启升级模式，返回该页面，不需要读取任何的数据
            readDataFromDevice()
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceStartDFUProcess),
                                               name: Notification.Name("mk_mp_startDfuProcessNotification"),
                                               object: nil)
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 3 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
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
            return section2List.count
        }
        return section3List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKLoRaSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        return cell
    }

    // MARK: - 升级

    private func pushDfuPage() {
        let vc = MKLoRaSwiftUpdateController()
        vc.pageProtocol = MKMPSwiftUpdateModel()
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - note

    @objc private func deviceStartDFUProcess() {
        isDfuModel = true
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            if !self.onlyBattery {
                self.onlyBattery = true
            }
            self.updateCellDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellDatas() {
        if MKValid.isStringValid(dataModel.software) {
            let softwareModel = section0List[0]
            softwareModel.rightMsg = dataModel.software
        }
        if MKValid.isStringValid(dataModel.firmware) {
            let firmwareModel = section1List[0]
            firmwareModel.rightMsg = dataModel.firmware
        }
        if MKValid.isStringValid(dataModel.hardware) {
            let hardware = section2List[0]
            hardware.rightMsg = dataModel.hardware
        }

        if MKValid.isStringValid(dataModel.macAddress) {
            let mac = section3List[0]
            mac.rightMsg = dataModel.macAddress
        }
        if MKValid.isStringValid(dataModel.productMode) {
            let produceModel = section3List[1]
            produceModel.rightMsg = dataModel.productMode
        }

        if MKValid.isStringValid(dataModel.manu) {
            let manuModel = section3List[2]
            manuModel.rightMsg = dataModel.manu
        }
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
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Software Version"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.leftMsg = "Firmware Version"
        cellModel.rightButtonTitle = "DFU"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Hardware Version"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "MAC Address"
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "Product Model"
        section3List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.leftMsg = "Manufacturer"
        section3List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Information"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - MKLoRaSwiftTextButtonCellDelegate

extension MKMPSwiftDeviceInfoController: MKLoRaSwiftTextButtonCellDelegate {

    public func mk_lora_textButtonCellButtonAction(_ index: Int) {
        if index == 0 {
            // DFU
            let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {

            })

            let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
                guard let self = self else { return }
                self.pushDfuPage()
            })
            let msg = "Please disconnect the load device before DFU, otherwise there may be security risks."
            let alertView = MKSwiftAlertView()
            alertView.addAction(cancelAction)
            alertView.addAction(confirmAction)
            alertView.showAlert(title: "Warning!",
                                message: msg,
                                notificationName: Notification.Name.mk_mp_needDismissAlert.rawValue)
        }
    }
}
