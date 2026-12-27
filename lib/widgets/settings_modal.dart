import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Exibe uma tela de configurações em modal: full-screen sheet no mobile,
/// dialog em card no web/tablet para UX responsiva.
Future<T?> showSettingsModal<T>(BuildContext context, Widget screen) async {
  final isWide = _isWideScreen(context);

  if (isWide) {
    return showDialog<T>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _SettingsModalDialog(screen: screen),
    );
  } else {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SettingsModalSheet(screen: screen),
    );
  }
}

bool _isWideScreen(BuildContext context) {
  if (kIsWeb) {
    return MediaQuery.sizeOf(context).width >= 720;
  }
  return MediaQuery.sizeOf(context).width >= 600;
}

/// Dialog para web/tablet: card centralizado com sombra e cantos arredondados.
class _SettingsModalDialog extends StatelessWidget {
  final Widget screen;

  const _SettingsModalDialog({required this.screen});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          decoration: BoxDecoration(
            color: isDark ? theme.scaffoldBackgroundColor : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: screen,
        ),
      ),
    );
  }
}

/// Sheet para mobile: ocupa altura total com cantos superiores arredondados.
class _SettingsModalSheet extends StatelessWidget {
  final Widget screen;

  const _SettingsModalSheet({required this.screen});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      child: screen,
    );
  }
}
