import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ShellTab {
  home('ChronoFix'),
  files('Files'),
  history('History');

  const ShellTab(this.title);

  final String title;
}

final shellTabProvider = NotifierProvider<ShellTabController, ShellTab>(
  ShellTabController.new,
);

class ShellTabController extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void open(ShellTab tab) => state = tab;
}
