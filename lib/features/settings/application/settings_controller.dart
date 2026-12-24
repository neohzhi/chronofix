import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/features/settings/data/settings_repository.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> save(AppSettings settings) {
    state = settings;
    return ref.read(settingsRepositoryProvider).save(settings);
  }
}
