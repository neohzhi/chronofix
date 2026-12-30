import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/data/media_scanner.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/media/domain/scan_key.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

void main() {
  late Directory dir;
  final rules = FilenamePattern.builtInDefaults();

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('chronofix_scan_');
  });

  tearDown(() async => dir.delete(recursive: true));

  Future<MediaItem> scan(
    String name, {
    AppSettings settings = const AppSettings(),
    DateTime? modified,
  }) async {
    final file = await File('${dir.path}/$name').writeAsString('x');
    if (modified != null) await file.setLastModified(modified);
    final items = await MediaScanner().scanFiles(
      [file.path],
      strategy: FixStrategy.filenameOnly,
      settings: settings,
      patterns: rules,
    );
    return items.single;
  }

  Future<void> expectCheck(String name) async {
    final item = await scan(name);
    expect(item.status, ItemStatus.warning, reason: name);
    expect(item.selected, isFalse, reason: name);
  }

  Future<void> expectReady(String name) async {
    final item = await scan(name);
    expect(item.status, ItemStatus.ready, reason: name);
    expect(item.selected, isTrue, reason: name);
  }

  test('a date-only name is to be checked', () async {
    await expectCheck('Screenshot_20240815.png');
  });

  test('a WhatsApp media name stays ready and ticked', () async {
    await expectReady('IMG-20230512-WA0001.jpg');
  });

  test('only a whole-name 10-digit time is ticked', () async {
    await expectCheck('document_1234567890.jpg');
    await expectReady('1723732222.jpg');
  });

  test('a guess that changes nothing is not flagged', () async {
    final item = await scan(
      'Screenshot_20240815.png',
      modified: DateTime(2024, 8, 15, 12),
    );
    expect(item.status, ItemStatus.alreadyMatched);
  });

  test('the UTC camera setting shifts a name time', () async {
    final item = await scan(
      'IMG_20240815_143022.jpg',
      settings: const AppSettings(timezoneMode: TimezoneMode.utc),
    );
    expect(item.proposedDate, DateTime.utc(2024, 8, 15, 14, 30, 22).toLocal());
  });

  group('scanKeyFor', () {
    String key({
      AppSettings settings = const AppSettings(),
      List<FilenamePattern>? patterns,
      FixStrategy strategy = FixStrategy.filenameOnly,
    }) => scanKeyFor(settings, patterns ?? rules, strategy);

    test('changes with what a scan reads', () {
      for (final settings in const [
        AppSettings(timezoneMode: TimezoneMode.utc),
        AppSettings(minValidYear: 2000),
        AppSettings(maxFutureYears: 2),
        AppSettings(fallbackHour: 9),
        AppSettings(matchToleranceSeconds: 60),
        AppSettings(ignorePatterns: []),
      ]) {
        expect(key(settings: settings), isNot(key()));
      }
      expect(key(patterns: rules.sublist(1)), isNot(key()));
    });

    test('ignores settings that only affect saving or looks', () {
      expect(
        key(
          settings: const AppSettings(
            writeExif: false,
            createBackupBeforeApply: false,
          ),
        ),
        key(),
      );
    });

    test('ignores name rules for sources that do not read names', () {
      expect(
        key(strategy: FixStrategy.googleTakeout, patterns: const []),
        key(strategy: FixStrategy.googleTakeout),
      );
    });
  });
}
