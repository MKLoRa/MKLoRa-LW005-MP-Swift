//
//  MKMPSwiftGeneralController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftGeneralController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSections()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_mp_popToRootViewControllerNotification, object: nil)
    }

    // MARK: - loadSections

    private func loadSections() {
        let titles = ["Switch Control",
                      "Electricity Settings",
                      "Energy Settings",
                      "Protection Settings",
                      "Load Status Notification",
                      "Countdown Settings",
                      "LED Settings"]
        for title in titles {
            let cellModel = MKSwiftNormalTextCellModel()
            cellModel.leftMsg = title
            cellModel.showRightIcon = true
            dataList.append(cellModel)
        }

        for _ in 0 ..< 7 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "General Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate

extension MKMPSwiftGeneralController: UITableViewDelegate {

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

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Switch Control
            let vc = MKMPSwiftSwitchSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            // Electricity Settings
            let vc = MKMPSwiftElectricitySettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 0 {
            // Energy Settings
            let vc = MKMPSwiftEnergySettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 3 && indexPath.row == 0 {
            // Protection Settings
            let vc = MKMPSwiftProtectionSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 4 && indexPath.row == 0 {
            // Load Status Notification
            let vc = MKMPSwiftLoadStatusController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 5 && indexPath.row == 0 {
            // Countdown Setting
            let vc = MKMPSwiftCountDownSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            // LED Settings
            let vc = MKMPSwiftLEDSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource

extension MKMPSwiftGeneralController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.section]
        return cell
    }
}
