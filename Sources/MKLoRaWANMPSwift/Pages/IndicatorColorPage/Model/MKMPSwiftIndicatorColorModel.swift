//
//  MKMPSwiftIndicatorColorModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKBaseSwiftModule

/// Power Indicator Color 页面数据模型（对应 OC `MKMPIndicatorColorModel`）
public class MKMPSwiftIndicatorColorModel: MKMPSwiftLEDColorConfigProtocol {

    /// 0:Europe and France,1:America,2:UK
    public var productModel = 0

    /// 0:Active power indicator with color direct transition
    /// 1:Active power indicator with color smooth transition
    /// 2:White,3:Red,4:Green,5:Blue,6:Orange,7:Cyan,8:Purple
    public var colorType = 0

    public var b_color = 0

    public var g_color = 0

    public var y_color = 0

    public var o_color = 0

    public var r_color = 0

    public var p_color = 0

    private let readQueue = DispatchQueue(label: "IndicatorColorQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readSpecification() {
                self.operationFailedBlockWithMsg("Read Product Model Error", block: failedBlock)
                return
            }
            if !self.readColorDatas() {
                self.operationFailedBlockWithMsg("Read Power Indicator Color Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configColorDatas() {
                self.operationFailedBlockWithMsg("Config Power Indicator Color Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readSpecification() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readSpecificationsOfDevice(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.productModel = result.mk_integerValue(forKey: "specification", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readColorDatas() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readPowerIndicatorColor(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.colorType = result.mk_integerValue(forKey: "colorType", default: 0)
            self.b_color = result.mk_integerValue(forKey: "blue", default: 0)
            self.g_color = result.mk_integerValue(forKey: "green", default: 0)
            self.y_color = result.mk_integerValue(forKey: "yellow", default: 0)
            self.o_color = result.mk_integerValue(forKey: "orange", default: 0)
            self.r_color = result.mk_integerValue(forKey: "red", default: 0)
            self.p_color = result.mk_integerValue(forKey: "purple", default: 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configColorDatas() -> Bool {
        var success = false
        let type = MKMPSwiftLEDColorType(rawValue: colorType) ?? .transitionDirectly
        let model = MKMPSwiftProductModel(rawValue: productModel) ?? .fe
        MKMPSwiftInterface.mp_configPowerIndicatorColor(type,
                                                        colorProtocol: self,
                                                        productModel: model,
                                                        sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "IndicatorColorParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if colorType == MKMPSwiftLEDColorType.transitionSmoothly.rawValue
            || colorType == MKMPSwiftLEDColorType.transitionDirectly.rawValue {
            var maxValue = 4416
            if productModel == MKMPSwiftProductModel.america.rawValue {
                maxValue = 2160
            } else if productModel == MKMPSwiftProductModel.uk.rawValue {
                maxValue = 3588
            }
            if b_color < 1 || b_color > (maxValue - 5) {
                return false
            }
            if g_color <= b_color || g_color > (maxValue - 4) {
                return false
            }
            if y_color <= g_color || y_color > (maxValue - 3) {
                return false
            }
            if o_color <= y_color || o_color > (maxValue - 2) {
                return false
            }
            if r_color <= o_color || r_color > (maxValue - 1) {
                return false
            }
            if p_color <= r_color || p_color > maxValue {
                return false
            }
        }
        return true
    }
}
