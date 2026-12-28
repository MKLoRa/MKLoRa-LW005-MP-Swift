//
//  MKMPSwiftScanPageCell.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Delegate

public protocol MKMPSwiftScanPageCellDelegate: AnyObject {

    /// 连接按钮点击事件
    /// - Parameter index: 当前 cell 的 row
    func mp_scanCellConnectButtonPressed(_ index: Int)
}

// MARK: - Icon View

/// 参数图标 + 文案（对应 OC `MKMPScanPageCellIconView`）
private class MKMPSwiftScanPageCellIconView: UIView {

    lazy var icon: UIImageView = {
        let icon = UIImageView()
        return icon
    }()

    lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textAlignment = .left
        msgLabel.textColor = MKColor.defaultText
        msgLabel.font = MKFont.font(12)
        return msgLabel
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(icon)
        addSubview(msgLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        icon.snp.remakeConstraints { make in
            make.left.equalTo(2)
            make.width.equalTo(20)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(5)
            make.right.equalTo(-2)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }
}

// MARK: - Cell

public class MKMPSwiftScanPageCell: MKSwiftBaseCell {

    private let offset_X: CGFloat = 15
    private let rssiIconWidth: CGFloat = 20
    private let rssiIconHeight: CGFloat = 14
    private let connectButtonWidth: CGFloat = 80
    private let connectButtonHeight: CGFloat = 30

    public var dataModel: MKMPSwiftScanPageModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKMPSwiftScanPageCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> Self {
        let identifier = "MKMPSwiftScanPageCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? Self {
            return cell
        }

        return Self(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Lifecycle

    public required override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(rssiIcon)
        contentView.addSubview(rssiLabel)
        contentView.addSubview(deviceNameLabel)
        contentView.addSubview(macLabel)
        contentView.addSubview(connectButton)
        contentView.addSubview(txPowerLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(voltageView)
        contentView.addSubview(currentView)
        contentView.addSubview(powerView)
        contentView.addSubview(powerFactorView)
        contentView.addSubview(frequencyOfCurrentView)
        contentView.addSubview(stateLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        rssiIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(10)
            make.width.equalTo(rssiIconWidth)
            make.height.equalTo(rssiIconHeight)
        }
        rssiLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(rssiIcon)
            make.width.equalTo(40)
            make.top.equalTo(rssiIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        connectButton.snp.remakeConstraints { make in
            make.right.equalTo(-offset_X)
            make.width.equalTo(connectButtonWidth)
            make.top.equalTo(5)
            make.height.equalTo(connectButtonHeight)
        }
        let nameWidth = (MKScreen.width - 2 * offset_X - rssiIconWidth - 10 - 8 - connectButtonWidth)
        let nameSize = String.size(with: deviceNameLabel.text ?? "",
                                   font: deviceNameLabel.font,
                                   maxSize: CGSize(width: nameWidth, height: CGFloat.greatestFiniteMagnitude))
        deviceNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(rssiIcon.snp.right).offset(15)
            make.centerY.equalTo(rssiIcon)
            make.right.equalTo(connectButton.snp.left).offset(-8)
            make.height.equalTo(nameSize.height)
        }
        macLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(connectButton.snp.left).offset(-5)
            make.top.equalTo(deviceNameLabel.snp.bottom).offset(3)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        txPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(connectButton.snp.left).offset(-5)
            make.top.equalTo(macLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        timeLabel.snp.remakeConstraints { make in
            make.left.equalTo(connectButton)
            make.width.equalTo(connectButton)
            make.centerY.equalTo(txPowerLabel)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }

        let viewWidth = (contentView.frame.size.width - 4 * offset_X) / 3
        let viewHeight: CGFloat = 30

        voltageView.snp.remakeConstraints { make in
            make.left.equalTo(offset_X)
            make.width.equalTo(viewWidth)
            make.top.equalTo(txPowerLabel.snp.bottom).offset(5)
            make.height.equalTo(viewHeight)
        }
        currentView.snp.remakeConstraints { make in
            make.centerX.equalTo(contentView)
            make.width.equalTo(viewWidth)
            make.centerY.equalTo(voltageView)
            make.height.equalTo(viewHeight)
        }
        powerView.snp.remakeConstraints { make in
            make.right.equalTo(-offset_X)
            make.width.equalTo(viewWidth)
            make.centerY.equalTo(voltageView)
            make.height.equalTo(viewHeight)
        }

        powerFactorView.snp.remakeConstraints { make in
            make.left.equalTo(offset_X)
            make.width.equalTo(viewWidth)
            make.top.equalTo(voltageView.snp.bottom).offset(5)
            make.height.equalTo(viewHeight)
        }
        frequencyOfCurrentView.snp.remakeConstraints { make in
            make.centerX.equalTo(contentView)
            make.width.equalTo(viewWidth)
            make.centerY.equalTo(powerFactorView)
            make.height.equalTo(viewHeight)
        }
        stateLabel.snp.remakeConstraints { make in
            make.right.equalTo(-offset_X)
            make.width.equalTo(viewWidth)
            make.centerY.equalTo(powerFactorView)
            make.height.equalTo(viewHeight)
        }
    }

    // MARK: - event method

    @objc private func connectButtonPressed() {
        delegate?.mp_scanCellConnectButtonPressed(dataModel?.index ?? 0)
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else {
            return
        }
        // 顶部
        rssiLabel.text = "\(dataModel.rssi)dBm"
        deviceNameLabel.text = (MKValid.isStringValid(dataModel.deviceName) ? dataModel.deviceName : "N/A")
        macLabel.text = "MAC: " + (MKValid.isStringValid(dataModel.macAddress) ? dataModel.macAddress : "N/A")
        timeLabel.text = dataModel.scanTime
        txPowerLabel.text = "Tx Power:  " + "\(dataModel.txPower)dBm"
        connectButton.isHidden = !dataModel.connectable

        // 下面的参数
        voltageView.msgLabel.text = dataModel.voltage + " V"
        currentView.msgLabel.text = dataModel.current + " A"
        powerView.msgLabel.text = dataModel.power + " W"
        powerFactorView.msgLabel.text = dataModel.powerFactor + " %"
        frequencyOfCurrentView.msgLabel.text = dataModel.frequencyOfCurrent + " HZ"
        if dataModel.overLoad {
            stateLabel.icon.image = MKMPSwiftResource.icon(name: "mp_scan_overStateIcon")
            stateLabel.msgLabel.text = "OverLoad"
            return
        }
        if dataModel.overCurrent {
            stateLabel.icon.image = MKMPSwiftResource.icon(name: "mp_scan_overStateIcon")
            stateLabel.msgLabel.text = "OverCurrent"
            return
        }
        if dataModel.overPressure {
            stateLabel.icon.image = MKMPSwiftResource.icon(name: "mp_scan_overStateIcon")
            stateLabel.msgLabel.text = "OverVoltage"
            return
        }
        if dataModel.underVoltage {
            stateLabel.icon.image = MKMPSwiftResource.icon(name: "mp_scan_overStateIcon")
            stateLabel.msgLabel.text = "SagVoltage"
            return
        }
        if !dataModel.switchStatus {
            stateLabel.icon.image = MKMPSwiftResource.icon(name: "mp_scan_stateOffIcon")
            stateLabel.msgLabel.text = "OFF"
            return
        }
        if dataModel.switchStatus {
            stateLabel.icon.image = MKMPSwiftResource.icon(name: "mp_scan_stateOnIcon")
            stateLabel.msgLabel.text = "ON"
            return
        }
    }

    // MARK: - getter

    private lazy var rssiIcon: UIImageView = {
        let rssiIcon = UIImageView()
        rssiIcon.image = MKMPSwiftResource.icon(name: "mp_scan_rssiIcon")
        return rssiIcon
    }()

    private lazy var rssiLabel: UILabel = {
        let rssiLabel = UILabel()
        rssiLabel.textColor = MKColor.rgb(102, 102, 102)
        rssiLabel.textAlignment = .center
        rssiLabel.font = MKFont.font(10)
        return rssiLabel
    }()

    private lazy var deviceNameLabel: UILabel = {
        let deviceNameLabel = UILabel()
        deviceNameLabel.textAlignment = .left
        deviceNameLabel.font = MKFont.font(15)
        deviceNameLabel.textColor = MKColor.defaultText
        return deviceNameLabel
    }()

    private lazy var macLabel: UILabel = createLabel(with: MKFont.font(12))

    private lazy var connectButton: UIButton = {
        let connectButton = UIButton(type: .custom)
        connectButton.backgroundColor = MKColor.navBar
        connectButton.setTitle("CONNECT", for: .normal)
        connectButton.setTitleColor(.white, for: .normal)
        connectButton.titleLabel?.font = MKFont.font(15)
        connectButton.layer.masksToBounds = true
        connectButton.layer.cornerRadius = 10
        connectButton.addTarget(self, action: #selector(connectButtonPressed), for: .touchUpInside)
        return connectButton
    }()

    private lazy var timeLabel: UILabel = {
        let timeLabel = UILabel()
        timeLabel.textColor = MKColor.defaultText
        timeLabel.textAlignment = .center
        timeLabel.font = MKFont.font(10)
        timeLabel.text = "N/A"
        return timeLabel
    }()

    private lazy var txPowerLabel: UILabel = {
        let txPowerLabel = UILabel()
        txPowerLabel.textColor = MKColor.defaultText
        txPowerLabel.font = MKFont.font(12)
        txPowerLabel.textAlignment = .left
        return txPowerLabel
    }()

    private lazy var voltageView: MKMPSwiftScanPageCellIconView = {
        let voltageView = MKMPSwiftScanPageCellIconView()
        voltageView.icon.image = MKMPSwiftResource.icon(name: "mp_scan_voltageIcon")
        return voltageView
    }()

    private lazy var currentView: MKMPSwiftScanPageCellIconView = {
        let currentView = MKMPSwiftScanPageCellIconView()
        currentView.icon.image = MKMPSwiftResource.icon(name: "mp_scan_currentIcon")
        return currentView
    }()

    private lazy var powerView: MKMPSwiftScanPageCellIconView = {
        let powerView = MKMPSwiftScanPageCellIconView()
        powerView.icon.image = MKMPSwiftResource.icon(name: "mp_scan_powerIcon")
        return powerView
    }()

    private lazy var powerFactorView: MKMPSwiftScanPageCellIconView = {
        let powerFactorView = MKMPSwiftScanPageCellIconView()
        powerFactorView.icon.image = MKMPSwiftResource.icon(name: "mp_scan_powerFactorIcon")
        return powerFactorView
    }()

    private lazy var frequencyOfCurrentView: MKMPSwiftScanPageCellIconView = {
        let frequencyOfCurrentView = MKMPSwiftScanPageCellIconView()
        frequencyOfCurrentView.icon.image = MKMPSwiftResource.icon(name: "mp_scan_frequencyOfCurrentcon")
        return frequencyOfCurrentView
    }()

    private lazy var stateLabel: MKMPSwiftScanPageCellIconView = {
        let stateLabel = MKMPSwiftScanPageCellIconView()
        return stateLabel
    }()

    private func createLabel(with font: UIFont) -> UILabel {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.rgb(102, 102, 102)
        msgLabel.textAlignment = .left
        msgLabel.font = font
        return msgLabel
    }
}
