import Flutter
import UIKit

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
    // Native Liquid Glass behind the bottom tab bar (see lib/app/glass.dart).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LiquidGlassView") {
      registrar.register(LiquidGlassViewFactory(), withId: "vip/liquid_glass")
    }
  }
}

/// Creates the native glass views that Flutter embeds with `UiKitView`.
final class LiquidGlassViewFactory: NSObject, FlutterPlatformViewFactory {
  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    LiquidGlassPlatformView(frame: frame, arguments: args as? [String: Any])
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }
}

/// A rounded pane of Liquid Glass (iOS 26 and later) or of the thin system
/// blur on older versions. Flutter draws the tab icons on top of it, so the
/// pane itself takes no touches.
///
/// Arguments: `radius` (corner radius in points) and `dark` (render for the
/// app's dark mode rather than the phone's).
final class LiquidGlassPlatformView: NSObject, FlutterPlatformView {
  private let effectView: UIVisualEffectView

  init(frame: CGRect, arguments: [String: Any]?) {
    let radius = CGFloat((arguments?["radius"] as? NSNumber)?.doubleValue ?? 0)
    let dark = (arguments?["dark"] as? Bool) ?? true

    if #available(iOS 26.0, *) {
      effectView = UIVisualEffectView(effect: UIGlassEffect(style: .regular))
      effectView.cornerConfiguration = .corners(radius: .fixed(radius))
    } else {
      effectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
      effectView.layer.cornerRadius = radius
      effectView.layer.cornerCurve = .continuous
      effectView.clipsToBounds = true
    }
    effectView.frame = frame
    effectView.overrideUserInterfaceStyle = dark ? .dark : .light
    effectView.isUserInteractionEnabled = false
    super.init()
  }

  func view() -> UIView { effectView }
}
