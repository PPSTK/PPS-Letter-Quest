import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A child- and desktop-friendly scrollable wrapper that guarantees:
/// 1. An explicit ScrollController attached to an always-visible interactive Scrollbar.
/// 2. Keyboard navigation (ArrowUp, ArrowDown, PageUp, PageDown, Home, End) on web/desktop.
/// 3. Smooth scrolling via mouse wheel, mouse/touch drag, and scrollbar dragging.
class PpsScrollShell extends StatefulWidget {
  final Widget Function(BuildContext context, ScrollController controller) builder;
  final bool enableKeyboard;

  const PpsScrollShell({
    super.key,
    required this.builder,
    this.enableKeyboard = true,
  });

  @override
  State<PpsScrollShell> createState() => _PpsScrollShellState();
}

class _PpsScrollShellState extends State<PpsScrollShell> {
  final ScrollController _controller = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    final target = (_controller.offset + delta).clamp(0.0, pos.maxScrollExtent);
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _scrollTo(double offset) {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    _controller.animateTo(
      offset.clamp(0.0, pos.maxScrollExtent),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _scrollBy(90);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _scrollBy(-90);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.pageDown || key == LogicalKeyboardKey.space) {
      _scrollBy(320);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.pageUp) {
      _scrollBy(-320);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.home) {
      _scrollTo(0);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.end) {
      _scrollTo(_controller.hasClients ? _controller.position.maxScrollExtent : 0);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final child = Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      trackVisibility: true,
      interactive: true,
      child: widget.builder(context, _controller),
    );

    if (!widget.enableKeyboard) return child;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (!_focusNode.hasFocus) {
          _focusNode.requestFocus();
        }
      },
      child: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKey,
        child: child,
      ),
    );
  }
}
