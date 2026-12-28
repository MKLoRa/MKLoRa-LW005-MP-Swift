//
//  MKMPSwiftElectricitySettingsController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftElectricitySettingsController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Report Interval
    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        readDataFromDevice()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        let cellModel = section0List[0]
        let interval = Int(cellModel.textFieldValue) ?? 0
        if !MKValid.isStringValid(cellModel.textFieldValue) || interval < 5 || interval > 600 {
            view.showCentralToast("Opps！Save failed. Please check the input characters and try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKMPSwiftInterface.mp_configReportIntervalOfElectricity(interval, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellModel = section0List[indexPath.row]
        return cellModel.cellHeightWithContentWidth(MKScreen.width)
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
        section0List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section0List[indexPath.row]
        cell.delegate = self
        return cell
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        MKMPSwiftInterface.mp_readReportIntervalOfElectricity(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            let cellModel1 = self.section0List[0]
            cellModel1.textFieldValue = result.mk_stringValue(forKey: "interval", default: "") ?? ""
            self.tableView.reloadData()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()

        for _ in 0 ..< 1 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Report Interval"
        cellModel1.maxLength = 3
        cellModel1.textPlaceholder = "5 - 600"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = "S"
        cellModel1.noteMsg = "*The report interval of electricity payloads."
        cellModel1.noteMsgColor = MKColor.rgb(102, 102, 102)
        section0List.append(cellModel1)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Electricity Settings"
        rightButton.setImage(MKMPSwiftResource.icon(name: "mp_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate

extension MKMPSwiftElectricitySettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Report Interval
            section0List[0].textFieldValue = textValue
            return
        }
    }
}
