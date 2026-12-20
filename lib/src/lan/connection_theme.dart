import 'package:babstrap_settings_screen/babstrap_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Use the current app theme, including its custom accent and system mode.
extension ConnectionStyles on ThemeData {
  TextStyle? get connectionHint => textTheme.bodyMedium
      ?.copyWith(color: colorScheme.onSurface.withValues(alpha: .70));

  InputDecoration connectionField({required String hint}) {
    final colors = colorScheme;
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none);
    return InputDecoration(
      isDense: true,
      hintText: hint,
      filled: true,
      fillColor: colors.onSurface.withValues(alpha: .05),
      hintStyle: textTheme.bodyMedium
          ?.copyWith(color: colors.onSurface.withValues(alpha: .65)),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2)),
    );
  }
}

class ConnectionScaffold extends StatelessWidget {
  const ConnectionScaffold(
      {super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = Color.alphaBlend(
        colors.inverseSurface.withValues(alpha: .05),
        theme.scaffoldBackgroundColor);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        foregroundColor: colors.onSurface,
        iconTheme: IconThemeData(color: colors.onSurface),
        systemOverlayStyle: (theme.brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(padding: const EdgeInsets.all(10), child: child),
          ),
        ),
      ),
    );
  }
}

class ConnectionGroup extends StatelessWidget {
  const ConnectionGroup(
      {super.key, this.title, this.note, required this.items});
  final String? title, note;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTileTheme.merge(
          iconColor: theme.colorScheme.primary,
          child: SettingsGroup(
            settingsGroupTitle: title,
            margin: EdgeInsets.zero,
            backgroundColor: dark
                ? Color.alphaBlend(
                    theme.colorScheme.onSurface.withValues(alpha: .10),
                    theme.cardColor)
                : theme.cardColor,
            items: items,
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 7, 12, 0),
            child: Text(note!, style: theme.connectionHint),
          ),
      ]),
    );
  }
}

SettingsItem connectionRow(BuildContext context, IconData icon, String title,
    {String? subtitle, VoidCallback? onTap, Widget? trailing}) {
  final theme = Theme.of(context);
  return SettingsItem(
    icons: icon,
    title: title,
    subtitle: subtitle,
    subtitleStyle: theme.connectionHint,
    onTap: onTap,
    trailing: trailing ??
        (onTap == null
            ? const SizedBox.shrink()
            : Icon(Icons.navigate_next,
                color: theme.colorScheme.onSurface.withValues(alpha: .46))),
  );
}
