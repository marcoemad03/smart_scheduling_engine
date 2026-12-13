import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';

/// Short app messages ("Saved", "Copied"…) drop in from the top of the screen
/// and leave on their own after [TopToast.duration]. Swipe up or tap the
/// close button to dismiss sooner.
///
/// Call sites keep building a [SnackBar] and pass it to
/// [ScaffoldMessengerState.showTop]; only its content and action are used.
abstract final class TopToast {
  static const duration = Duration(seconds: 3);

  /// The overlay to draw in; set once by the app (the router's navigator).
  static OverlayState? Function()? overlay;

  static _ToastEntry? _current;

  static void show(BuildContext context, SnackBar bar,
      {ScaffoldMessengerState? fallback}) {
    final state = overlay?.call();
    if (state == null || !state.mounted) {
      fallback?.showSnackBar(bar);
      return;
    }
    _current?.remove();
    final entry = _ToastEntry();
    entry.overlay = OverlayEntry(
      builder: (_) => _Toast(
        key: entry.key,
        content: bar.content,
        action: bar.action,
        onGone: () {
          entry.remove();
          if (identical(_current, entry)) _current = null;
        },
      ),
    );
    _current = entry;
    state.insert(entry.overlay!);
    final text = bar.content is Text ? (bar.content as Text).data : null;
    if (text != null) {
      SemanticsService.sendAnnouncement(
          View.of(context), text, Directionality.of(context));
    }
  }

  static void clear() => _current?.remove();
}

class _ToastEntry {
  final key = GlobalKey<_ToastState>();
  OverlayEntry? overlay;
  bool _removed = false;

  void remove() {
    if (_removed) return;
    _removed = true;
    overlay?.remove();
  }
}

extension TopToastMessenger on ScaffoldMessengerState {
  /// Shows [bar] as a top message for three seconds.
  void showTop(SnackBar bar) {
    TopToast.clear();
    TopToast.show(context, bar, fallback: this);
  }
}

class _Toast extends StatefulWidget {
  const _Toast({
    super.key,
    required this.content,
    required this.action,
    required this.onGone,
  });

  final Widget content;
  final SnackBarAction? action;
  final VoidCallback onGone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 160),
  );
  Timer? _timer;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _anim.forward();
    _timer = Timer(TopToast.duration, _leave);
  }

  Future<void> _leave() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onGone();
      return;
    }
    await _anim.reverse();
    widget.onGone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) _anim.value = _leaving ? 0 : 1;
    final curved = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    final action = widget.action;

    final card = Material(
      color: scheme.inverseSurface,
      elevation: 6,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: DefaultTextStyle.merge(
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onInverseSurface),
                child: widget.content,
              ),
            ),
            if (action != null)
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: scheme.inversePrimary),
                onPressed: () {
                  action.onPressed();
                  _leave();
                },
                child: Text(action.label),
              ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              color: scheme.onInverseSurface,
              icon: const Icon(Icons.close, size: 18),
              onPressed: _leave,
            ),
          ],
        ),
      ),
    );

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position:
                      Tween(begin: const Offset(0, -0.6), end: Offset.zero)
                          .animate(curved),
                  child: Dismissible(
                    key: const ValueKey('toast'),
                    direction: DismissDirection.up,
                    onDismissed: (_) {
                      _leaving = true;
                      widget.onGone();
                    },
                    child: card,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
