//
//  MKMPSwiftLoRaPageModel.swift
//  MKLoRaWANMPSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa 页面数据模型（对应 OC `MKMPLoRaPageModel`）
public class MKMPSwiftLoRaPageModel: MKLoRaSwiftPageProtocol {

    public var modem = ""

    public var region = ""

    public var classType = ""

    /// 网络连接状态
    public var networkStatus = ""

    private let readQueue = DispatchQueue(label: "LoRaQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readClassType() {
                self.operationFailedBlockWithMsg("Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readNetworkStatus() {
                self.operationFailedBlockWithMsg("Read Network Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// OC 使用 `MKLoRaFullSettingController`，对应 Swift 的全功能设置页
    public func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftFullSettingController(pageProtocol: MKMPSwiftLoRaSettingModel())
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftApplicationController()
            vc.pageProtocol = MKMPSwiftLoRaAppSettingModel()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool {
        NotificationCenter.default.post(name: .mk_mp_popToRootViewControllerNotification, object: nil)
        return true
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            self.modem = (result.mk_integerValue(forKey: "modem", default: 0) == 1) ? "ABP" : "OTAA"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            let regionDic = self.regionDic()
            self.region = regionDic["\(result.mk_integerValue(forKey: "region", default: 0))"] ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanClassType(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            let type = result.mk_integerValue(forKey: "classType", default: 0)
            if type == 0 {
                self.classType = "ClassA"
            } else {
                self.classType = "ClassC"
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNetworkStatus() -> Bool {
        var success = false
        MKMPSwiftInterface.mp_readLorawanNetworkStatus(sucBlock: { returnData in
            success = true
            let result = Self.resultDictionary(returnData)
            let type = result.mk_integerValue(forKey: "status", default: 0)
            if type == 0 {
                self.networkStatus = "Connecting"
            } else {
                self.networkStatus = "Connected"
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private static func resultDictionary(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func regionDic() -> [String: String] {
        [
            "0": "AS923",
            "1": "AU915",
            "2": "CN470",
            "3": "CN779",
            "4": "EU433",
            "5": "EU868",
            "6": "KR920",
            "7": "IN865",
            "8": "US915",
            "9": "RU864"
        ]
    }
}
