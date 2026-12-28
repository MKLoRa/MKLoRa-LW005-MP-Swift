//
//  MKMPSwiftSwitchSettingsController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftSwitchSettingsController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// ON/OFF
    private var section0List: [MKSwiftTextSwitchCellModel] = []

    /// Repoert Interval
    private var section1List: [MKSwiftTextFieldCellModel] = []

    /// Power On Default Mode
    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKMPSwiftSwitchSettingsModel()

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
        if indexPath.section == 1 {
            let cellModel = section1List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1 {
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
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }

        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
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
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "ON/OFF"
        cellModel1.isOn = dataModel.isOn
        section0List.append(cellModel1)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Repoert Interval"
        cellModel1.maxLength = 3
        cellModel1.textPlaceholder = "10 - 600"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = "S"
        cellModel1.noteMsg = "*The report interval of switch payloads."
        cellModel1.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel1.textFieldValue = dataModel.interval
        section1List.append(cellModel1)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Power On Default Mode"
        cellModel1.dataList = ["Off", "On", "Restore Last Mode"]
        cellModel1.dataListIndex = dataModel.mode
        section2List.append(cellModel1)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Switch Control"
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

extension MKMPSwiftSwitchSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // ON/OFF
            dataModel.isOn = isOn
            section0List[0].isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate

extension MKMPSwiftSwitchSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Repoert Interval
            dataModel.interval = textValue
            section1List[0].textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate

extension MKMPSwiftSwitchSettingsController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Power On Default Mode
            dataModel.mode = dataListIndex
            section2List[0].dataListIndex = dataListIndex
            return
        }
    }
}
