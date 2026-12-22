import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/platform/storage_access.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';

/// Explains why access is needed before sending the user to system settings.
Future<bool> ensureStorageAccess(BuildContext context, WidgetRef ref) async {
  final service = ref.read(storageAccessProvider);
  final access = await service.check();
  if (access == StorageAccess.granted) return true;
  if (!context.mounted) return false;
  if (access == StorageAccess.needsAllFilesAccess) {
    final agreed = await showConfirmDialog(
      context,
      title: 'Allow file access',
      message:
          'To change file dates, Android requires "All files access". '
          'ChronoFix works offline and only opens the folders you pick.',
      confirmLabel: 'Continue',
    );
    if (!agreed) return false;
    if (await service.requestAllFilesAccess()) return true;
  }
  if (context.mounted) {
    showMessage(context, 'Storage access was not granted.');
  }
  return false;
}
