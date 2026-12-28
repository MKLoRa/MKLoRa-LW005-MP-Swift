//
//  MKMPSwiftIndicatorColorHeaderView.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule

// MARK: - Header Model

public class MKMPSwiftIndicatorColorHeaderViewModel {

    public var colorType = 0

    public var colorMsg = ""

    public init() {}
}

// MARK: - Header Delegate

public protocol MKMPSwiftIndicatorColorHeaderViewDelegate: AnyObject {

    /// pickerView 选中项改变
    /// - Parameter colorType: 当前选中的颜色类型
    func mp_colorSettingPickViewTypeChanged(_ colorType: Int)
}

// MARK: - Header View

public class MKMPSwiftIndicatorColorHeaderView: UIView {

    public weak var delegate: MKMPSwiftIndicatorColorHeaderViewDelegate?

    private var dataList: [MKMPSwiftIndicatorColorHeaderViewModel] = []

    private var currentColorType = 0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = MKColor.rgb(242, 242, 242)
        addSubview(msgLabel)
        addSubview(pickerView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        pickerView.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(15)
            make.bottom.equalTo(-15)
        }
    }

    // MARK: - public method

    public func updateColorType(_ colorType: Int) {
        loadPickViewDatas()
        pickerView.reloadAllComponents()
        currentColorType = colorType
        var selectedRow = 0
        for (i, model) in dataList.enumerated() where model.colorType == colorType {
            selectedRow = i
            break
        }
        pickerView.selectRow(selectedRow, inComponent: 0, animated: true)
    }

    // MARK: - private method

    private func loadPickViewDatas() {
        let titles = ["Active power indicator with color direct transition",
                      "Active power indicator with color smooth transition",
                      "White",
                      "Red",
                      "Green",
                      "Blue",
                      "Orange",
                      "Cyan",
                      "Purple"]
        for (index, title) in titles.enumerated() {
            let model = MKMPSwiftIndicatorColorHeaderViewModel()
            model.colorMsg = title
            model.colorType = index
            dataList.append(model)
        }
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(14)
        msgLabel.text = "Select power indicator with color when device is on"
        return msgLabel
    }()

    private lazy var pickerView: UIPickerView = {
        let pickerView = UIPickerView()
        pickerView.dataSource = self
        pickerView.delegate = self
        pickerView.layer.masksToBounds = true
        pickerView.layer.borderColor = MKColor.rgb(0x2F, 0x84, 0xD0).cgColor
        pickerView.layer.borderWidth = 0.5
        pickerView.layer.cornerRadius = 4
        return pickerView
    }()
}

// MARK: - UIPickerViewDelegate

extension MKMPSwiftIndicatorColorHeaderView: UIPickerViewDelegate {

    public func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
        44
    }

    public func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        let titleLabel: UILabel
        if let view = view as? UILabel {
            titleLabel = view
        } else {
            titleLabel = UILabel()
            titleLabel.textColor = MKColor.defaultText
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.textAlignment = .center
            titleLabel.font = MKFont.font(14)
        }
        let model = dataList[row]
        if model.colorType == currentColorType {
            // 选中后的 row 的字体颜色
            titleLabel.attributedText = NSAttributedString(string: model.colorMsg,
                                                           attributes: [.font: MKFont.font(14),
                                                                        .foregroundColor: MKColor.rgb(0x2F, 0x84, 0xD0)])
        } else {
            titleLabel.text = model.colorMsg
        }
        return titleLabel
    }

    public func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let model = dataList[row]
        currentColorType = model.colorType
        pickerView.reloadAllComponents()
        delegate?.mp_colorSettingPickViewTypeChanged(model.colorType)
    }
}

// MARK: - UIPickerViewDataSource

extension MKMPSwiftIndicatorColorHeaderView: UIPickerViewDataSource {

    public func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    public func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        dataList.count
    }
}
