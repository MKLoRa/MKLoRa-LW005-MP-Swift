# LW005-MP iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW005-MP.
* It is the Swift version of the Objective-C module `MKLoRaWAN-MP`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANMPSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANMPSwift/Common` | Shared objects: bundle resource, connect model, cloud service injection point, notification names |
| `Sources/MKLoRaWANMPSwift/Pages` | UI layer: scan page, tab bar page, general/device/LoRa settings pages |
| `Sources/MKLoRaWANMPSwift/Assets` | Image resources (`mp_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKMPSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKMPSwiftInterface` (Read): when the device is successfully connected, the device data can be read through the interfaces in `MKMPSwiftInterface+Read.swift`;

`MKMPSwiftInterface` (Config): when the device is successfully connected, you can configure the device through the interfaces in `MKMPSwiftInterface+Config.swift`.

## Scanning Stage

In this stage, `MKMPSwiftCentralManager` will scan and analyze the advertisement data of LW005-MP devices.
Each scanned device is reported as a dictionary, all the keys and the parsing rules are documented in `MKMPSwiftCentralManager+BLE.swift`.

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANMPSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLoRa-LW005-MP-Swift.git", branch: "main")
```

Or add it via Xcode: File -> Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANMPSwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `MKSwiftBleModule` | BLE base central manager |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `SnapKit` | Auto layout |
| `IQKeyboardManagerSwift` | Keyboard avoiding |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKMPSwiftCentralManager.shared
```

#### 1. Start scanning task to find devices around you

```swift
manager.delegate = self
manager.startScan()
```

```swift
extension ViewController: MKMPSwiftCentralManagerScanDelegate {

    func mk_mp_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel keys are documented in MKMPSwiftCentralManager+BLE.swift
    }
}
```

#### 2. Connect to device

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKMPSwiftCentralManager.shared.connectPeripheral(peripheral,
                                            password: "12345678",
                                            sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // (error as NSError).userInfo["errorInfo"]
})
```

Disconnect the device:

```swift
MKMPSwiftCentralManager.shared.disconnect()
```

#### 3. Get state

```swift
let status = MKMPSwiftCentralManager.shared.centralStatus()
let connectStatus = MKMPSwiftCentralManager.shared.connectStatus
```

Notifications:

* `mk_mp_centralManagerStateChangedNotification` - the bluetooth status of the phone changes.
* `mk_mp_peripheralConnectStateChangedNotification` - the device connection status changes.
* `mk_mp_deviceDisconnectTypeNotification` - the disconnect reason, read `userInfo["type"]`.

#### 4. Read data from the device

All read interfaces are declared in `MKMPSwiftInterface+Read.swift`, every interface uses the same callback style:

```swift
MKMPSwiftInterface.mp_readDeviceModel(sucBlock: { returnData in
    if let result = returnData as? [String: Any],
       let data = result["result"] as? [String: Any] {
        print(data)
    }
}, failedBlock: { error in
    // handle error
})
```

#### 5. Configure the device

All configuration interfaces are declared in `MKMPSwiftInterface+Config.swift`:

```swift
MKMPSwiftInterface.mp_configDeviceName("LW005-MP", sucBlock: {
    // success
}, failedBlock: { error in
    // failure
})
```

## Start Developing (UI)

### Entry point

`MKMPSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
let scanController = MKMPSwiftModuleRouter.scanController()
let aboutController = MKMPSwiftModuleRouter.aboutController()
```

Or create it directly:

```swift
let controller = MKMPSwiftScanController()
let navController = MKSwiftBaseNavigationController(rootViewController: controller)
window?.rootViewController = navController
```

### Pages implemented in this package

| Page | Controller |
| --- | --- |
| BleSettingPage | `MKMPSwiftBleSettingsController` |
| CountDownSettingsPage | `MKMPSwiftCountDownSettingsController` |
| DeviceInfoPage | `MKMPSwiftDeviceInfoController` |
| DeviceSettingPage | `MKMPSwiftDeviceSettingController` |
| ElectricitySettingsPage | `MKMPSwiftElectricitySettingsController` |
| EnergySettingsPage | `MKMPSwiftEnergySettingsController` |
| GeneralPage | `MKMPSwiftGeneralController` |
| IndicatorColorPage | `MKMPSwiftIndicatorColorController` |
| LEDSettingsPage | `MKMPSwiftLEDSettingsController` |
| LoadStatusPage | `MKMPSwiftLoadStatusController` |
| OverProtectionPage | `MKMPSwiftOverProtectionController` |
| ProtectionSettingsPage | `MKMPSwiftProtectionSettingsController` |
| ScanPage | `MKMPSwiftScanController` |
| SwitchSettingsPage | `MKMPSwiftSwitchSettingsController` |
| TabBarPage | `MKMPSwiftTabBarController` |

Pages shared with other LoRa products come from `MKLoRaSwiftCommonModule` (for example `MKLoRaSwiftController`,
`MKLoRaSwiftFullSettingController`, `MKLoRaSwiftBleSettingsController`, `MKLoRaSwiftDeviceInfoController`,
`MKLoRaSwiftDebuggerController`, `MKLoRaSwiftUpdateController` and the `MKLoRaSwiftFilterBy*` pages).
Each of them accepts a `pageProtocol` object that is implemented by this package.

### Cloud service (MOKO IoT DM)

The Objective-C module depends on `MKIoTDM_iOS` for login and for creating devices on the cloud.
The Swift package does not bundle that module; instead the capability is injected:

```swift
MKMPSwiftCloudService.shared.service = MyCloudService()
```

When no implementation is injected, the LoRa settings page works in "not logged in" mode.

### Keyboard handling

`MLInputDodger` is replaced by `IQKeyboardManagerSwift`. Pages that contain text fields call
`MKLoRaSwiftKeyboardManager.registerDodgeView(view)` in `viewDidLoad`.

## Migration notes (Objective-C -> Swift)

| Objective-C | Swift |
| --- | --- |
| `MKMPCentralManager` | `MKMPSwiftCentralManager` |
| `MKMPInterface` / `MKMPInterface+MKMPConfig` | `MKMPSwiftInterface` / `MKMPSwiftInterface+Config` |
| `MKMPXxxController` / `Model` / `Cell` | `MKMPSwiftXxxController` / `Model` / `Cell` |
| `protocol` property of a controller | `pageProtocol` |
| `LOADICON(@"MKLoRaWAN-MP", ..., @"mp_xxxIcon.png")` | `MKMPSwiftResource.icon(name: "mp_xxxIcon")` |
| `CTMediator` target `Target_LoRaWANMP_Module` | `MKMPSwiftModuleRouter` |
| `MKIoTDM_iOS` | `MKMPSwiftCloudService` injection point |
| `MLInputDodger` | `IQKeyboardManagerSwift` |
| Masonry | SnapKit |

## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-MP`.
* SDK layer and UI layer are both included, the behavior is aligned with the Objective-C implementation.
