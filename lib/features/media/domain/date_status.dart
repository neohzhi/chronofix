import 'package:chronofix/core/date/date_validator.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

/// The one place that decides an item's status from its proposed date.
({ItemStatus status, List<String> warnings}) evaluateDate(
  DateTime proposed,
  DateTime fileModified,
  AppSettings settings,
) {
  final warnings = DateValidator.inspectRange(
    proposed,
    minValidYear: settings.minValidYear,
    maxValidYear: settings.maxValidYear,
  ).warnings;
  final difference = proposed.difference(fileModified).abs().inSeconds;
  final status = warnings.isNotEmpty
      ? ItemStatus.warning
      : difference <= settings.matchToleranceSeconds
      ? ItemStatus.alreadyMatched
      : ItemStatus.ready;
  return (status: status, warnings: warnings);
}
