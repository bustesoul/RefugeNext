import AVFoundation
import Flutter
import UIKit
import WebKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RsiCookieBridge") else { return }
    let bridge = RsiCookieBridge()
    let channel = FlutterMethodChannel(name: "vip.kirakira.refuge_next/rsi_cookies",
                                      binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in bridge.handle(call, result: result) }
    let lan = FlutterMethodChannel(name: "refuge/lan", binaryMessenger: registrar.messenger())
    lan.setMethodCallHandler { call, result in
      switch call.method {
      case "awake":
        UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
        result(nil)
      case "scan":
        PairingScanner.open(result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

private final class PairingScanner: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
  private let session = AVCaptureSession()
  private let queue = DispatchQueue(label: "refuge.lan.camera")
  private lazy var preview = AVCaptureVideoPreviewLayer(session: session)
  private var reply: FlutterResult?

  static func open(_ result: @escaping FlutterResult) {
    guard AVCaptureDevice.default(for: .video) != nil else {
      result(FlutterError(code: "camera_unavailable", message: nil, details: nil))
      return
    }
    AVCaptureDevice.requestAccess(for: .video) { allowed in
      DispatchQueue.main.async {
        guard allowed else {
          result(FlutterError(code: "camera_denied", message: nil, details: nil))
          return
        }
        guard let presenter = UIApplication.shared.connectedScenes
          .compactMap({ $0 as? UIWindowScene })
          .flatMap({ $0.windows }).first(where: { $0.isKeyWindow })?.rootViewController,
          presenter.presentedViewController == nil else {
          result(FlutterError(code: "camera_unavailable", message: nil, details: nil))
          return
        }
        let scanner = PairingScanner()
        scanner.reply = result
        scanner.modalPresentationStyle = .fullScreen
        presenter.present(scanner, animated: true)
      }
    }
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    preview.videoGravity = .resizeAspectFill
    view.layer.addSublayer(preview)
    let bar = UINavigationBar()
    bar.overrideUserInterfaceStyle = .dark
    let item = UINavigationItem(title: "扫描电脑二维码")
    item.leftBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .cancel, target: self, action: #selector(cancelScan))
    bar.items = [item]
    bar.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(bar)
    NSLayoutConstraint.activate([
      bar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      bar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
    ])
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    preview.frame = view.bounds
    if let orientation = view.window?.windowScene?.interfaceOrientation,
       let rotation = AVCaptureVideoOrientation(rawValue: orientation.rawValue) {
      preview.connection?.videoOrientation = rotation
    }
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    queue.async { [self] in
      let output = AVCaptureMetadataOutput()
      guard let camera = AVCaptureDevice.default(for: .video),
            let input = try? AVCaptureDeviceInput(device: camera),
            session.canAddInput(input), session.canAddOutput(output) else {
        DispatchQueue.main.async {
          self.finish(FlutterError(code: "camera_unavailable", message: nil, details: nil))
        }
        return
      }
      session.addInput(input)
      session.addOutput(output)
      output.setMetadataObjectsDelegate(self, queue: .main)
      output.metadataObjectTypes = [.qr]
      session.startRunning()
    }
  }

  func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject],
                      from connection: AVCaptureConnection) {
    if let code = (objects.first as? AVMetadataMachineReadableCodeObject)?.stringValue {
      finish(code)
    }
  }

  @objc private func cancelScan() { finish(nil) }

  private func finish(_ value: Any?) {
    guard let result = reply else { return }
    reply = nil
    queue.async { [session] in session.stopRunning() }
    dismiss(animated: true) { result(value) }
  }
}

private final class RsiCookieBridge {
  private let store = WKWebsiteDataStore.default().httpCookieStore

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "clear" {
      store.getAllCookies { cookies in
        let group = DispatchGroup()
        for cookie in cookies {
          group.enter()
          self.store.delete(cookie) { group.leave() }
        }
        group.notify(queue: .main) { result(nil) }
      }
      return
    }
    guard let args = call.arguments as? [String: Any],
          let rawURL = args["url"] as? String,
          let url = URL(string: rawURL), url.scheme == "https",
          url.host == "robertsspaceindustries.com" else {
      result(FlutterError(code: "invalid_url", message: "Unsupported cookie origin", details: nil))
      return
    }
    switch call.method {
    case "read":
      store.getAllCookies { cookies in
        let requestPath = url.path.isEmpty ? "/" : url.path
        let valid = cookies.filter { cookie in
          let domain = cookie.domain.hasPrefix(".") ? String(cookie.domain.dropFirst()) : cookie.domain
          let path = cookie.path
          let matchesPath = requestPath == path ||
            (requestPath.hasPrefix(path) && (path.hasSuffix("/") || requestPath.dropFirst(path.count).hasPrefix("/")))
          return domain == url.host && matchesPath &&
            (cookie.expiresDate == nil || cookie.expiresDate! > Date())
        }.sorted { $0.path.count > $1.path.count }
        result(valid.map { "\($0.name)=\($0.value)" }.joined(separator: "; "))
      }
    case "write":
      let rawCookies = args["cookies"] as? [String] ?? []
      var cookies: [HTTPCookie] = []
      for raw in rawCookies {
        let parsed = HTTPCookie.cookies(withResponseHeaderFields: ["Set-Cookie": raw], for: url)
        guard !parsed.isEmpty else {
          result(FlutterError(code: "cookie_write_failed", message: "Cookie write failed", details: nil))
          return
        }
        cookies.append(contentsOf: parsed)
      }
      func writeNext(_ index: Int) {
        if index == cookies.count { result(nil); return }
        self.store.setCookie(cookies[index]) { writeNext(index + 1) }
      }
      writeNext(0)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
