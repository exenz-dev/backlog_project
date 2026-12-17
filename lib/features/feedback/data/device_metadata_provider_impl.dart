import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../domain/feedback_models.dart';
import '../domain/feedback_repository.dart';

class PlatformDeviceMetadataProvider implements DeviceMetadataProvider {
  const PlatformDeviceMetadataProvider();

  @override
  Future<FeedbackDeviceMetadata> loadMetadata() async {
    var appVersion = 'Desconocida';
    try {
      final info = await PackageInfo.fromPlatform();
      final build = info.buildNumber.trim();
      appVersion = build.isNotEmpty
          ? '${info.version}+$build'
          : info.version;
    } catch (_) {
      // Mantener valor seguro por defecto.
    }

    var os = defaultTargetPlatform.name;
    var device = 'Desconocido';

    try {
      final plugin = DeviceInfoPlugin();
      if (kIsWeb) {
        final web = await plugin.webBrowserInfo;
        os = 'Web (${web.platform ?? 'desconocida'})';
        device = web.browserName.name;
      } else {
        switch (defaultTargetPlatform) {
          case TargetPlatform.android:
            final android = await plugin.androidInfo;
            os = 'Android ${android.version.release} (API ${android.version.sdkInt})';
            final brand = android.brand.trim();
            final model = android.model.trim();
            device = brand.isNotEmpty && !model.toLowerCase().startsWith(brand.toLowerCase())
                ? '$brand $model'
                : model;
          case TargetPlatform.iOS:
            final ios = await plugin.iosInfo;
            os = '${ios.systemName} ${ios.systemVersion}';
            device = ios.utsname.machine.isNotEmpty
                ? ios.utsname.machine
                : ios.model;
          case TargetPlatform.linux:
            final linux = await plugin.linuxInfo;
            os = linux.prettyName;
            device = linux.machineId ?? 'Linux';
          case TargetPlatform.macOS:
            final mac = await plugin.macOsInfo;
            os = 'macOS ${mac.osRelease}';
            device = mac.model;
          case TargetPlatform.windows:
            final win = await plugin.windowsInfo;
            os = 'Windows ${win.productName}';
            device = win.computerName;
          case TargetPlatform.fuchsia:
            os = 'Fuchsia';
            device = 'Fuchsia';
        }
      }
    } catch (_) {
      // Mantener valores seguros por defecto.
    }

    return FeedbackDeviceMetadata(
      appVersion: appVersion,
      os: os,
      device: device,
    );
  }
}
