//
//  MKMPSwiftCentralManager+BLE.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKMPSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        let dataModel = parseModel(with: advertisementData, peripheral: peripheral)
        guard !dataModel.isEmpty else {
            return
        }
        if Thread.isMainThread {
            delegate?.mk_mp_receiveDevice(dataModel)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.mk_mp_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_mp_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_mp_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127, let manufacturerData = advertisementData.manufacturerData else {
            return [:]
        }
        if manufacturerData.count != 25 {
            return [:]
        }
        let hexString = MKSwiftBleSDKAdopter.hexStringFromData(manufacturerData)
        let header = hexSubstring(hexString, 0, 4).uppercased()
        if header != "04AA" {
            return [:]
        }
        let content = String(hexString.dropFirst(4))

        let tempMac = hexSubstring(content, 0, 12).uppercased()
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                hexSubstring(tempMac, 0, 2),
                                hexSubstring(tempMac, 2, 2),
                                hexSubstring(tempMac, 4, 2),
                                hexSubstring(tempMac, 6, 2),
                                hexSubstring(tempMac, 8, 2),
                                hexSubstring(tempMac, 10, 2))

        let voltage = String(format: "%.1f",
                             Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                           range: NSRange(location: 12, length: 4))) * 0.1)
        let currentInt = MKSwiftBleSDKAdopter.signedHexTurnToInt(hexSubstring(content, 16, 4))
        let current = String(format: "%.3f", Double(currentInt) * 0.001)
        let powerInt = MKSwiftBleSDKAdopter.signedHexTurnToInt(hexSubstring(content, 20, 8))
        let power = String(format: "%.1f", Double(powerInt) * 0.1)

        let powerFactor = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                       range: NSRange(location: 28, length: 2))

        let frequencyOfCurrent = String(format: "%.1f",
                                        Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                                      range: NSRange(location: 30, length: 4))) * 0.001)

        let energy = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                  range: NSRange(location: 34, length: 8))

        let state = hexSubstring(content, 42, 2)
        let binary = MKSwiftBleSDKAdopter.binaryByhex(state)

        let switchStatus = hexSubstring(binary, 0, 1) == "1"
        let load = hexSubstring(binary, 1, 1) == "1"
        let overPressure = hexSubstring(binary, 2, 1) == "1"
        let underVoltage = hexSubstring(binary, 3, 1) == "1"
        let overCurrent = hexSubstring(binary, 4, 1) == "1"
        let overLoad = hexSubstring(binary, 5, 1) == "1"
        let needPassword = hexSubstring(binary, 6, 1) == "1"

        let txPower = MKSwiftBleSDKAdopter.signedHexTurnToInt(hexSubstring(content, 44, 2))

        logToLocal("扫描到设备:" + content)

        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "macAddress": macAddress,
            "voltage": voltage,
            "current": current,
            "power": power,
            "powerFactor": powerFactor,
            "frequencyOfCurrent": frequencyOfCurrent,
            "energy": energy,
            "switchStatus": switchStatus,
            "load": load,
            "overPressure": overPressure,
            "underVoltage": underVoltage,
            "overCurrent": overCurrent,
            "overLoad": overLoad,
            "needPassword": needPassword,
            "txPower": txPower,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        } else {
            model["connectable"] = nil
        }
        return model
    }

    /// 取字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKMPSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_mp_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_mp_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKMPSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            guard let value = characteristic.value else { return }
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            saveToLogData(content, appToDevice: false)
            guard content.count >= 10 else { return }
            let index = content.index(content.startIndex, offsetBy: 8)
            let endIndex = content.index(index, offsetBy: 2)
            NotificationCenter.default.post(name: .mk_mp_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": String(content[index..<endIndex])])
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
