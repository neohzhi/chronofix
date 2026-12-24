import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/features/patterns/data/pattern_repository.dart';
import 'package:chronofix/features/patterns/domain/filename_parser.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';

final filenameParserProvider = Provider<FilenameParserService>(
  (ref) => const FilenameParserService(),
);

final patternsProvider =
    NotifierProvider<PatternsController, List<FilenamePattern>>(
      PatternsController.new,
    );

class PatternsController extends Notifier<List<FilenamePattern>> {
  @override
  List<FilenamePattern> build() => ref.watch(patternRepositoryProvider).load();

  Future<void> toggle(String id) => _save([
    for (final p in state) p.id == id ? p.copyWith(enabled: !p.enabled) : p,
  ]);

  Future<void> add(FilenamePattern pattern) => _save([pattern, ...state]);

  Future<void> remove(String id) => _save([
    for (final p in state)
      if (p.id != id) p,
  ]);

  Future<void> _save(List<FilenamePattern> patterns) {
    state = List.unmodifiable(patterns);
    return ref.read(patternRepositoryProvider).save(patterns);
  }
}
