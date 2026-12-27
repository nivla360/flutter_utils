import 'package:flutter/material.dart';

/// Says which tab was opened, by a tap or by sliding there. Below a
/// [DefaultTabController], for pages that load a tab when it is opened and have
/// no controller of the tabs themselves.
class TabListener extends StatefulWidget {
  final ValueChanged<int> onOpened;
  final Widget child;

  const TabListener({required this.onOpened, required this.child, super.key});

  @override
  State<TabListener> createState() => _TabListenerState();
}

class _TabListenerState extends State<TabListener> {
  TabController? _tabs;
  int? _open;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabs = DefaultTabController.of(context);
    if (tabs == _tabs) return;
    _tabs?.removeListener(_heard);
    _tabs = tabs..addListener(_heard);
    _open = tabs.index;
  }

  /// It is heard twice for a tap, at its beginning and at its end.
  void _heard() {
    final open = _tabs!.index;
    if (open == _open) return;
    _open = open;
    widget.onOpened(open);
  }

  @override
  void dispose() {
    _tabs?.removeListener(_heard);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
