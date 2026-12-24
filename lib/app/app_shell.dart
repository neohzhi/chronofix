import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/job/job_controller.dart';
import 'package:chronofix/app/shell_tab.dart';
import 'package:chronofix/app/widgets/job_overlay.dart';
import 'package:chronofix/features/activity/presentation/activity_log_view.dart';
import 'package:chronofix/features/backups/presentation/history_screen.dart';
import 'package:chronofix/features/home/presentation/home_screen.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/presentation/files_screen.dart';
import 'package:chronofix/features/media/presentation/widgets/date_source_menu.dart';
import 'package:chronofix/features/media/presentation/widgets/ordered_copy_button.dart';
import 'package:chronofix/features/settings/presentation/settings_screen.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(shellTabProvider);
    final count = ref.watch(mediaQueueProvider.select((q) => q.items.length));
    Widget badged(IconData icon) => Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(icon),
    );

    // Android back returns Home before leaving the app.
    return PopScope(
      canPop: tab == ShellTab.home,
      onPopInvokedWithResult: (didPop, _) {
        // A running job blocks Back; do not switch tabs behind its overlay.
        if (didPop || ref.read(jobProvider) != null) return;
        ref.read(shellTabProvider.notifier).open(ShellTab.home);
      },
      child: JobOverlay(
        child: Scaffold(
          appBar: AppBar(
            title: Text(tab.title),
            actions: [
              if (tab == ShellTab.files) const DateSourceMenu(),
              if (tab == ShellTab.history)
                IconButton(
                  tooltip: 'Activity log',
                  icon: const Icon(Icons.receipt_long_outlined),
                  onPressed: () => _push(context, const ActivityLogScreen()),
                ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _push(context, const SettingsScreen()),
              ),
              if (tab == ShellTab.files) const OrderedCopyButton(),
            ],
          ),
          body: SafeArea(
            child: switch (tab) {
              ShellTab.home => const HomeScreen(),
              ShellTab.files => const FilesScreen(),
              ShellTab.history => const HistoryScreen(),
            },
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (index) => ref
                .read(shellTabProvider.notifier)
                .open(ShellTab.values[index]),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: badged(Icons.photo_library_outlined),
                selectedIcon: badged(Icons.photo_library_rounded),
                label: 'Files',
              ),
              const NavigationDestination(
                icon: Icon(Icons.history_outlined),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'History',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
