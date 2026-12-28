//
//  MKMPSwiftLoadStatusCell.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model

public class MKMPSwiftLoadStatusCellModel {

    public var msg: String = ""

    public var icon: UIImage?

    public init() {}
}

// MARK: - Cell

public class MKMPSwiftLoadStatusCell: MKSwiftBaseCell {

    public var dataModel: MKMPSwiftLoadStatusCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMPSwiftLoadStatusCell {
        let identifier = "MKMPSwiftLoadStatusCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMPSwiftLoadStatusCell {
            return cell
        }

        return MKMPSwiftLoadStatusCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Lifecycle

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(rightIcon)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(contentView.snp.centerX).offset(-3)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        rightIcon.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(20)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(20)
        }
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = dataModel.msg
        rightIcon.image = dataModel.icon
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var rightIcon: UIImageView = {
        let rightIcon = UIImageView()
        return rightIcon
    }()
}
