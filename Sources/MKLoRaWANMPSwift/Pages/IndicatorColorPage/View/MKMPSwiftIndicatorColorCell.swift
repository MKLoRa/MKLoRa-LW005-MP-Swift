//
//  MKMPSwiftIndicatorColorCell.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model

public class MKMPSwiftIndicatorColorCellModel {

    /// cell 唯一识别号
    public var index: Int = 0

    public var msg: String = ""

    public var placeholder: String = ""

    public var textValue: String = ""

    public init() {}
}

// MARK: - Cell Delegate

public protocol MKMPSwiftIndicatorColorCellDelegate: AnyObject {

    /// 输入框内容改变
    /// - Parameters:
    ///   - value: 当前输入框内容
    ///   - index: 当前 cell 所在序列号
    func mp_ledColorChanged(_ value: String, index: Int)
}

// MARK: - Cell

public class MKMPSwiftIndicatorColorCell: MKSwiftBaseCell {

    public var dataModel: MKMPSwiftIndicatorColorCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKMPSwiftIndicatorColorCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMPSwiftIndicatorColorCell {
        let identifier = "MKMPSwiftIndicatorColorCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMPSwiftIndicatorColorCell {
            return cell
        }

        return MKMPSwiftIndicatorColorCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Lifecycle

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = MKColor.rgb(242, 242, 242)
        contentView.addSubview(msgLabel)
        contentView.addSubview(textField)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(5)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        textField.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(3)
            make.bottom.equalTo(-5)
        }
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = dataModel.msg
        textField.placeholder = dataModel.placeholder
        textField.text = dataModel.textValue
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
        textField.textColor = MKColor.defaultText
        textField.textAlignment = .left
        textField.font = MKFont.font(14)
        textField.layer.masksToBounds = true
        textField.layer.borderColor = MKColor.rgb(223, 223, 223).cgColor
        textField.layer.borderWidth = 0.5
        textField.layer.cornerRadius = 5
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.mp_ledColorChanged(text, index: self.dataModel?.index ?? 0)
        }
        return textField
    }()
}
