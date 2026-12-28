//
//  MKMPSwiftIndicatorColorController.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKMPSwiftIndicatorColorController: MKSwiftBaseViewController, UITableViewDelegate, UITableViewDataSource {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableHeaderView = tableHeaderView
        return tableView
    }()

    private lazy var tableHeaderView: MKMPSwiftIndicatorColorHeaderView = {
        let tableHeaderView = MKMPSwiftIndicatorColorHeaderView(frame: CGRect(x: 0,
                                                                             y: 0,
                                                                             width: MKScreen.width,
                                                                             height: 200))
        tableHeaderView.delegate = self
        return tableHeaderView
    }()

    private var dataList: [MKMPSwiftIndicatorColorCellModel] = []

    private let dataModel = MKMPSwiftIndicatorColorModel()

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
        70
    }

    // MARK: - UITableViewDataSource

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        (dataModel.colorType == MKMPSwiftLEDColorType.transitionDirectly.rawValue
            || dataModel.colorType == MKMPSwiftLEDColorType.transitionSmoothly.rawValue)
            ? dataList.count
            : 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKMPSwiftIndicatorColorCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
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
        dataModel.b_color = Int(dataList[0].textValue) ?? 0
        dataModel.g_color = Int(dataList[1].textValue) ?? 0
        dataModel.y_color = Int(dataList[2].textValue) ?? 0
        dataModel.o_color = Int(dataList[3].textValue) ?? 0
        dataModel.r_color = Int(dataList[4].textValue) ?? 0
        dataModel.p_color = Int(dataList[5].textValue) ?? 0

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
        tableHeaderView.updateColorType(dataModel.colorType)

        let titles = ["Measured power for blue LED(W)",
                      "Measured power for green LED(W)",
                      "Measured power for yellow LED(W)",
                      "Measured power for orange LED(W)",
                      "Measured power for red LED(W)",
                      "Measured power for purple LED(W)"]
        let values = [dataModel.b_color,
                      dataModel.g_color,
                      dataModel.y_color,
                      dataModel.o_color,
                      dataModel.r_color,
                      dataModel.p_color]
        for (index, title) in titles.enumerated() {
            let cellModel = MKMPSwiftIndicatorColorCellModel()
            cellModel.msg = title
            cellModel.placeholder = ""
            cellModel.index = index
            cellModel.textValue = "\(values[index])"
            dataList.append(cellModel)
        }

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Power Indicator Color"
        rightButton.setImage(MKMPSwiftResource.icon(name: "mp_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - MKMPSwiftIndicatorColorHeaderViewDelegate

extension MKMPSwiftIndicatorColorController: MKMPSwiftIndicatorColorHeaderViewDelegate {

    public func mp_colorSettingPickViewTypeChanged(_ colorType: Int) {
        if dataModel.colorType == colorType {
            return
        }
        dataModel.colorType = colorType
        tableView.reloadData()
    }
}

// MARK: - MKMPSwiftIndicatorColorCellDelegate

extension MKMPSwiftIndicatorColorController: MKMPSwiftIndicatorColorCellDelegate {

    public func mp_ledColorChanged(_ value: String, index: Int) {
        let cellModel = dataList[index]
        cellModel.textValue = value
    }
}
