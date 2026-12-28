//
//  MKMPSwiftLoadStatusController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftLoadStatusController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Load Status
    private var section0List: [MKMPSwiftLoadStatusCellModel] = []

    /// Load Start Notification、Load Stop Notification
    private var section1List: [MKSwiftTextSwitchCellModel] = []

    /// Load Status Threshold
    private var section2List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKMPSwiftLoadStatusModel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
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
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKMPSwiftLoadStatusCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        return cell
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        for _ in 0 ..< 3 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKMPSwiftLoadStatusCellModel()
        cellModel.msg = "Load Status"
        cellModel.icon = dataModel.loadStatus
            ? MKMPSwiftResource.icon(name: "mp_loadStatusPage_loaded")
            : MKMPSwiftResource.icon(name: "mp_loadStatusPage_unLoad")
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Load Start Notification"
        cellModel1.isOn = dataModel.loadStart
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Load Stop Notification"
        cellModel2.isOn = dataModel.loadStop
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Load Status Threshold"
        cellModel1.maxLength = 2
        cellModel1.textPlaceholder = "1 - 10"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = "×0.1 W"
        cellModel1.textFieldValue = dataModel.threshold
        section2List.append(cellModel1)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Load Status Notification"
        rightButton.setImage(MKMPSwiftResource.icon(name: "mp_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate

extension MKMPSwiftLoadStatusController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Load Start Notification
            dataModel.loadStart = isOn
            section1List[0].isOn = isOn
            return
        }
        if index == 1 {
            // Load Stop Notification
            dataModel.loadStop = isOn
            section1List[1].isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate

extension MKMPSwiftLoadStatusController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Load Status Threshold
            dataModel.threshold = textValue
            section2List[0].textFieldValue = textValue
            return
        }
    }
}
