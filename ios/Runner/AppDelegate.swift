import Flutter
import UIKit
import MessageUI

@main
@objc class AppDelegate: FlutterAppDelegate, MFMessageComposeViewControllerDelegate {

  private var smsResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // SOS MethodChannel：短信 + 电话
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.tranquil_retirement/sos",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "sendSMS":
          guard let args = call.arguments as? [String: Any],
                let phone = args["phoneNumber"] as? String,
                let body = args["message"] as? String else {
            result(false)
            return
          }
          self?.sendSMS(phone: phone, body: body, result: result)

        case "makeCall":
          guard let args = call.arguments as? [String: Any],
                let phone = args["phoneNumber"] as? String else {
            result(false)
            return
          }
          self?.makeCall(phone: phone, result: result)

        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - SMS via MFMessageComposeViewController
  private func sendSMS(phone: String, body: String, result: @escaping FlutterResult) {
    guard MFMessageComposeViewController.canSendText() else {
      // 设备不支持发短信，回退到 sms: URL
      if let url = URL(string: "sms:\(phone)&body=\(body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") {
        UIApplication.shared.open(url, options: [:]) { success in
          result(success)
        }
      } else {
        result(false)
      }
      return
    }

    smsResult = result
    let composeVC = MFMessageComposeViewController()
    composeVC.messageComposeDelegate = self
    composeVC.recipients = [phone]
    composeVC.body = body

    DispatchQueue.main.async {
      self.window?.rootViewController?.present(composeVC, animated: true)
    }
  }

  func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
    controller.dismiss(animated: true)
    switch result {
    case .sent:
      smsResult?(true)
    default:
      smsResult?(false)
    }
    smsResult = nil
  }

  // MARK: - Call via telprompt
  private func makeCall(phone: String, result: @escaping FlutterResult) {
    // telprompt: 直接拨号（不经拨号界面），部分 iOS 版本可能不支持则降级到 tel:
    let cleanPhone = phone.replacingOccurrences(of: " ", with: "")
    if let url = URL(string: "telprompt://\(cleanPhone)") {
      UIApplication.shared.open(url, options: [:]) { success in
        if success {
          result(true)
        } else {
          // 降级到 tel:
          if let telUrl = URL(string: "tel://\(cleanPhone)") {
            UIApplication.shared.open(telUrl, options: [:]) { fallbackSuccess in
              result(fallbackSuccess)
            }
          } else {
            result(false)
          }
        }
      }
    } else {
      result(false)
    }
  }
}
