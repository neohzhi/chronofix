import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/media/presentation/widgets/pickers.dart';

({String label, Color color}) statusStyle(
  BuildContext context,
  ItemStatus status,
) {
  final c = context.statusColors;
  return switch (status) {
    ItemStatus.ready => (label: 'Ready', color: c.success),
    ItemStatus.alreadyMatched => (label: 'OK', color: c.info),
    ItemStatus.warning => (label: 'Check', color: c.warning),
    ItemStatus.missingSource => (label: 'No new date', color: c.neutral),
    ItemStatus.ignored => (label: 'Ignored', color: c.special),
    ItemStatus.error => (label: 'Error', color: c.danger),
  };
}

/// Compact row: thumbnail, name, the date and a one-word status.
class MediaTile extends StatelessWidget {
  const MediaTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onOpen,
  });

  final MediaItem item;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = statusStyle(context, item.status);
    final changed =
        item.proposedDate != null && item.status != ItemStatus.alreadyMatched;
    final date = changed ? item.proposedDate! : item.fileModified;
    final fallback = ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        item.kind == MediaKind.video
            ? Icons.videocam_rounded
            : Icons.image_rounded,
      ),
    );

    return ListTile(
      onTap: onOpen,
      contentPadding: const EdgeInsets.only(right: AppSpacing.sm),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: SizedBox.square(
          dimension: 52,
          child: item.kind == MediaKind.image
              ? Image.file(
                  File(item.path),
                  fit: BoxFit.cover,
                  cacheWidth: 156,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => fallback,
                )
              : fallback,
        ),
      ),
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${changed ? '→ ' : ''}${shortDateTime.format(date)}  ',
              semanticsLabel:
                  '${changed ? 'New date ' : ''}${shortDateTime.format(date)}, ',
            ),
            TextSpan(
              text: status.label,
              style: TextStyle(
                color: status.color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      trailing: Checkbox(
        value: item.selected,
        semanticLabel: 'Select ${item.name}',
        onChanged: item.isSelectable ? (_) => onToggle() : null,
      ),
    );
  }
}
