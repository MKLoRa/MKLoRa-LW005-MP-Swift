//
//  MKMPSwiftBleTxPowerCell.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model

public class MKMPSwiftBleTxPowerCellModel {

    /// Tx Power 档位索引
    public var txPower = 0

    public init() {}
}

// MARK: - Cell Delegate

public protocol MKMPSwiftBleTxPowerCellDelegate: AnyObject {

    /// 用户拖动slider改变了Tx Power
    /// - Parameter txPower: 当前Tx Power数值索引
    func mk_mp_txPowerValueChanged(_ txPower: Int)
}

// MARK: - Cell

public class MKMPSwiftBleTxPowerCell: MKSwiftBaseCell {

    public var dataModel: MKMPSwiftBleTxPowerCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKMPSwiftBleTxPowerCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMPSwiftBleTxPowerCell {
        let identifier = "MKMPSwiftBleTxPowerCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMPSwiftBleTxPowerCell {
            return cell
        }

        return MKMPSwiftBleTxPowerCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Lifecycle

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(txPowerMsgLabel)
        contentView.addSubview(txPowerSlider)
        contentView.addSubview(txPowerValueLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        txPowerMsgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(10)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        txPowerSlider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(txPowerValueLabel.snp.left).offset(-5)
            make.top.equalTo(txPowerMsgLabel.snp.bottom).offset(15)
            make.height.equalTo(10)
        }
        txPowerValueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(txPowerSlider)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func txPowerSliderValueChanged() {
        txPowerValueLabel.text = txPowerValueText(txPowerSlider.value)
        delegate?.mk_mp_txPowerValueChanged(Int(txPowerSlider.value))
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        txPowerSlider.value = Float(dataModel.txPower)
        txPowerValueLabel.text = txPowerValueText(txPowerSlider.value)
    }

    // MARK: - private method

    private func txPowerValueText(_ sliderValue: Float) -> String {
        if sliderValue >= 0 && sliderValue < 1 {
            return "-40dBm"
        }
        if sliderValue >= 1 && sliderValue < 2 {
            return "-20dBm"
        }
        if sliderValue >= 2 && sliderValue < 3 {
            return "-16dBm"
        }
        if sliderValue >= 3 && sliderValue < 4 {
            return "-12dBm"
        }
        if sliderValue >= 4 && sliderValue < 5 {
            return "-8dBm"
        }
        if sliderValue >= 5 && sliderValue < 6 {
            return "-4dBm"
        }
        if sliderValue >= 6 && sliderValue < 7 {
            return "0dBm"
        }
        if sliderValue >= 7 && sliderValue < 8 {
            return "3dBm"
        }
        return "4dBm"
    }

    // MARK: - getter

    private lazy var txPowerMsgLabel: UILabel = {
        let txPowerMsgLabel = UILabel()
        txPowerMsgLabel.textAlignment = .left
        let msgFont = MKFont.font(15)
        let noteFont = MKFont.font(13)
        let attributedString = NSMutableAttributedString(string: "Tx Power",
                                                        attributes: [.font: msgFont,
                                                                     .foregroundColor: MKColor.defaultText])
        attributedString.append(NSAttributedString(string: "   (-40,-20,-16,-12,-8,-4,0,+3,+4)",
                                                   attributes: [.font: noteFont,
                                                                .foregroundColor: MKColor.rgb(223, 223, 223)]))
        txPowerMsgLabel.attributedText = attributedString
        return txPowerMsgLabel
    }()

    private lazy var txPowerSlider: MKSwiftSlider = {
        let txPowerSlider = MKSwiftSlider()
        txPowerSlider.maximumValue = 8
        txPowerSlider.minimumValue = 0
        txPowerSlider.value = 0
        txPowerSlider.addTarget(self, action: #selector(txPowerSliderValueChanged), for: .valueChanged)
        return txPowerSlider
    }()

    private lazy var txPowerValueLabel: UILabel = {
        let txPowerValueLabel = UILabel()
        txPowerValueLabel.textColor = MKColor.defaultText
        txPowerValueLabel.textAlignment = .left
        txPowerValueLabel.font = MKFont.font(11)
        txPowerValueLabel.text = "-12dBm"
        return txPowerValueLabel
    }()
}
