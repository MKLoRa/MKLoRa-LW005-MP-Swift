//
//  MKMPSwiftOverProtectionController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftOverProtectionController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    public let pageType: MKMPSwiftOverProtectionType

    /// Protection
    private var section0List: [MKSwiftTextSwitchCellModel] = []

    /// Over Threshold
    private var section1List: [MKSwiftTextFieldCellModel] = []

    /// Time Threshold
    private var section2List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel: MKMPSwiftOverProtectionModel = {
        MKMPSwiftOverProtectionModel(type: pageType)
    }()

    public init(pageType: MKMPSwiftOverProtectionType) {
        self.pageType = pageType
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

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
        for _ in 0 ..< 3 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }
        if pageType == .load {
            loadOverLoadDatas()
        } else if pageType == .voltage {
            loadOverVoltageDatas()
        } else if pageType == .sagVoltage {
            loadSagVoltageDatas()
        } else {
            loadOverCurrentDatas()
        }
        tableView.reloadData()
    }

    private func loadOverLoadDatas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Over-Load Protection"
        cellModel1.isOn = dataModel.isOn
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 0
        cellModel2.msg = "Over-Load Threshold"
        cellModel2.maxLength = 4
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = "W"
        cellModel2.textFieldValue = dataModel.overThreshold
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 1
        cellModel3.msg = "Time Threshold"
        cellModel3.maxLength = 2
        cellModel3.textPlaceholder = "1 - 30"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.unit = "S"
        cellModel3.textFieldValue = dataModel.timeThreshold
        section2List.append(cellModel3)
    }

    private func loadOverVoltageDatas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Over-Voltage Protection"
        cellModel1.isOn = dataModel.isOn
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 0
        cellModel2.msg = "Over-Voltage Threshold"
        cellModel2.maxLength = 3
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = "V"
        cellModel2.textFieldValue = dataModel.overThreshold
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 1
        cellModel3.msg = "Time Threshold"
        cellModel3.maxLength = 2
        cellModel3.textPlaceholder = "1 - 30"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.unit = "S"
        cellModel3.textFieldValue = dataModel.timeThreshold
        section2List.append(cellModel3)
    }

    private func loadSagVoltageDatas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Sag-Voltage Protection"
        cellModel1.isOn = dataModel.isOn
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 0
        cellModel2.msg = "Sag-Voltage Threshold"
        cellModel2.maxLength = 3
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = "V"
        cellModel2.textFieldValue = dataModel.overThreshold
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 1
        cellModel3.msg = "Time Threshold"
        cellModel3.maxLength = 2
        cellModel3.textPlaceholder = "1 - 30"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.unit = "S"
        cellModel3.textFieldValue = dataModel.timeThreshold
        section2List.append(cellModel3)
    }

    private func loadOverCurrentDatas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Over-Current Protection"
        cellModel1.isOn = dataModel.isOn
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 0
        cellModel2.msg = "Over-Current Threshold"
        cellModel2.maxLength = 3
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = " x0.1 A"
        cellModel2.textFieldValue = dataModel.overThreshold
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 1
        cellModel3.msg = "Time Threshold"
        cellModel3.maxLength = 2
        cellModel3.textPlaceholder = "1 - 30"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.unit = "S"
        cellModel3.textFieldValue = dataModel.timeThreshold
        section2List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = currentTitle
        rightButton.setImage(MKMPSwiftResource.icon(name: "mp_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private var currentTitle: String {
        switch pageType {
        case .load:
            return "Over-Load Protection"
        case .voltage:
            return "Over-Voltage Protection"
        case .sagVoltage:
            return "Sag-Voltage Protection"
        case .current:
            return "Over-Current Protection"
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate

extension MKMPSwiftOverProtectionController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Protection
            dataModel.isOn = isOn
            section0List[0].isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate

extension MKMPSwiftOverProtectionController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Over Threshold
            dataModel.overThreshold = textValue
            section1List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            // Time Threshold
            dataModel.timeThreshold = textValue
            section2List[0].textFieldValue = textValue
            return
        }
    }
}
