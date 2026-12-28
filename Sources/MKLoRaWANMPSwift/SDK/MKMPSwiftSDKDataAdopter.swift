//
//  MKMPSwiftSDKDataAdopter.swift
//  MKLoRaWANMPSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKSwiftBleModule

/// 数据转换工具（对应 OC `MKMPSDKDataAdopter`）
public enum MKMPSwiftSDKDataAdopter {

    /// LoRaWAN 频段对应的指令值
    public static func lorawanRegionString(_ region: MKMPSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .cn470:
            return "02"
        case .cn779:
            return "03"
        case .eu433:
            return "04"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        }
    }

    /// 蓝牙发射功率对应的指令值
    public static func fetchTxPower(_ txPower: MKMPSwiftTxPower) -> String {
        switch txPower {
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .zero0dBm:
            return "00"
        case .neg4dBm:
            return "fc"
        case .neg8dBm:
            return "f8"
        case .neg12dBm:
            return "f4"
        case .neg16dBm:
            return "f0"
        case .neg20dBm:
            return "ec"
        case .neg40dBm:
            return "d8"
        }
    }

    /// 实际值转换为 0dBm、4dBm 等
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "08":
            return "8dBm"
        case "07":
            return "7dBm"
        case "06":
            return "6dBm"
        case "05":
            return "5dBm"
        case "04":
            return "4dBm"
        case "03":
            return "3dBm"
        case "02":
            return "2dBm"
        case "00":
            return "0dBm"
        case "fc":
            return "-4dBm"
        case "f8":
            return "-8dBm"
        case "f4":
            return "-12dBm"
        case "f0":
            return "-16dBm"
        case "ec":
            return "-20dBm"
        case "d8":
            return "-40dBm"
        default:
            return "0dBm"
        }
    }

    /// 校验功率指示灯颜色参数
    public static func checkLEDColorParams(_ colorType: MKMPSwiftLEDColorType,
                                           colorProtocol: MKMPSwiftLEDColorConfigProtocol?,
                                           productModel: MKMPSwiftProductModel) -> Bool {
        if colorType == .transitionSmoothly || colorType == .transitionDirectly {
            guard let colorProtocol = colorProtocol else {
                return false
            }
            var maxValue = 4416
            if productModel == .america {
                maxValue = 2160
            } else if productModel == .uk {
                maxValue = 3588
            }
            if colorProtocol.b_color < 1 || colorProtocol.b_color > (maxValue - 5) {
                return false
            }
            if colorProtocol.g_color <= colorProtocol.b_color || colorProtocol.g_color > (maxValue - 4) {
                return false
            }
            if colorProtocol.y_color <= colorProtocol.g_color || colorProtocol.y_color > (maxValue - 3) {
                return false
            }
            if colorProtocol.o_color <= colorProtocol.y_color || colorProtocol.o_color > (maxValue - 2) {
                return false
            }
            if colorProtocol.r_color <= colorProtocol.o_color || colorProtocol.r_color > (maxValue - 1) {
                return false
            }
            if colorProtocol.p_color <= colorProtocol.r_color || colorProtocol.p_color > maxValue {
                return false
            }
        }
        return true
    }
}
