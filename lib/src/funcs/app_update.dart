import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quickalert/quickalert.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/update/app_update_controller.dart';
import '../services/update/fork_update_channel.dart';
import '../widgets/update/app_update_sheet.dart';
import 'cirno_auth.dart';
import 'toast.dart';

bool _startupChecked = false;

/// Returns true when an update exists or its UI is already open. The caller
/// suppresses the optional Star prompt for this launch in either case.
Future<bool> checkForAppUpdate(BuildContext context) async {
  if (_startupChecked) return true;
  _startupChecked = true;
  if (AppUpdateController.supported) {
    final controller = AppUpdateController.instance;
    await controller.check(refresh: false);
    final hasUpdate = controller.release != null;
    if (hasUpdate &&
        context.mounted &&
        !isUpdateSheetOpen &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        (controller.phase == UpdatePhase.available || controller.hasPackage)) {
      await showAppUpdateSheet(context);
    }
    return hasUpdate || isUpdateSheetOpen;
  }
  // Platforms without the in-app installer get the plain new-version prompt.
  try {
    final auth = await CirnoAuth.getInstance();
    await auth.initialize();
    final property = auth.property!;
    final package = await PackageInfo.fromPlatform();
    final code = int.tryParse(package.buildNumber);
    if (code == null || property.versionCode <= code) return false;
    if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return true;
    }
    await QuickAlert.show(
      context: context,
      type: QuickAlertType.confirm,
      title: '发现新版本(${property.versionName})',
      text: property.updateContent,
      confirmBtnText: '前往下载',
      cancelBtnText: '稍后',
      onConfirmBtnTap: () async {
        Navigator.of(context, rootNavigator: true).pop();
        // Fork builds are only distributed from the fork's own releases. The
        // upstream App Store listing and QQ group hand out the official app.
        try {
          final launched = await launchUrl(Uri.parse(forkReleasePage),
              mode: LaunchMode.externalApplication);
          if (!launched) showToast(message: '无法打开下载页面，请稍后重试');
        } catch (_) {
          showToast(message: '无法打开下载页面，请稍后重试');
        }
      },
    );
    return true;
  } catch (_) {
    return false;
  }
}
