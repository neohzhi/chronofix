import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';

final backupSessionsProvider = FutureProvider<List<BackupSessionSummary>>(
  (ref) => ref.watch(backupRepositoryProvider).listSessions(),
);
