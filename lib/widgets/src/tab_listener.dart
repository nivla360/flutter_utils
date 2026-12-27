import 'package:flutter/material.dart';

/// Ties the tabs of a [DefaultTabController] above it to the page's own
/// controller, which knows then which one is open and can open one itself, for
/// a notification for example.
class TabListener extends StatefulWidget {
  /// The tab that the page's controller has open. It is gone to when this
  /// changes.
  final int open;

  /// Another tab was opened by a tap, or by sliding there.
  final ValueChanged<int> onOpened;
  final Widget child;

  const TabListener(
      {required this.open,
      required this.onOpened,
      required this.child,
      super.key});

  @override
  State<TabListener> createState() => _TabListenerState();
}

class _TabListenerState extends State<TabListener> {
  TabController? _tabs;

  /// What the page's controller knows of.
  late int _known = widget.open;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabs = DefaultTabController.of(context);
    if (tabs == _tabs) return;
    _tabs?.removeListener(_heard);
    _tabs = tabs..addListener(_heard);
  }

  @override
  void didUpdateWidget(TabListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open == oldWidget.open) return;
    _known = widget.open;
    // The tabs can't be told while they are being drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _tabs!.index != _known) _tabs!.animateTo(_known);
    });
  }

  /// It is heard twice for a tap, at its beginning and at its end.
  void _heard() {
    final open = _tabs!.index;
    if (open == _known) return;
    _known = open;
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
