part of 'flight_page.dart';

/// Resolve once per build. Paint callbacks can keep the immutable palette
/// without depending on a widget context or a global theme setting.
enum _DashboardPalette {
  light,
  dark;

  static _DashboardPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  bool get isDark => this == dark;
  Color get background =>
      isDark ? const Color(0xff10151c) : const Color(0xffeaf5fe);
  Color get surface => isDark ? const Color(0xff1c2530) : Colors.white;
  Color get surfaceEnd =>
      isDark ? const Color(0xff19212b) : const Color(0xfff6fbff);
  Color get shadow =>
      isDark ? const Color(0x30000000) : const Color(0x19295e9b);
  Color get ink => isDark ? const Color(0xffedf4fc) : const Color(0xff102d50);
  Color get muted => isDark ? const Color(0xffacbed2) : const Color(0xff496584);
  Color get disabled =>
      isDark ? const Color(0xff7d90a5) : const Color(0xff95a9bb);
  Color get line => isDark ? const Color(0xff344556) : const Color(0xffcbdff1);
  Color get axis => isDark ? const Color(0xff60778f) : const Color(0xff93b5d4);
  Color get accent =>
      isDark ? const Color(0xff74baff) : const Color(0xff008eff);
  Color get onAccent => isDark ? const Color(0xff082442) : Colors.white;
  Color get highlight =>
      isDark ? const Color(0xff263d55) : const Color(0xffe0f2ff);
  Color get curve => isDark ? const Color(0xff46d8eb) : const Color(0xff00c7ec);
  Color get ready => isDark ? const Color(0xff56dbab) : const Color(0xff008466);
  Color get warning =>
      isDark ? const Color(0xffffba62) : const Color(0xffa95900);
  Color get danger =>
      isDark ? const Color(0xffff8391) : const Color(0xffd42638);
  Color get alert => isDark ? const Color(0xffac253c) : danger;
  Color get success => isDark ? const Color(0xff007557) : ready;
  Color get pulse => isDark ? const Color(0xffff7794) : const Color(0xffec4263);
  Color get boost => isDark ? curve : const Color(0xff008fa9);
  Color get switchOff =>
      isDark ? const Color(0xff526578) : const Color(0xffb5c8dc);
  Color get handle => isDark ? const Color(0xff36516f) : ink;
  Color get navIdle => isDark ? muted : Colors.black87;
  Color get navDisabled => isDark ? disabled : Colors.black38;
  Color get nominalSurface => isDark ? highlight : const Color(0xffeaf5ff);
  Color get warningSurface =>
      isDark ? warning.withValues(alpha: .13) : const Color(0xffffefd8);
  Color get unknownSurface => isDark ? background : const Color(0xffeff2f5);
  Color get unknown => isDark ? disabled : const Color(0xff6c7d90);
  Color get gaugeWarning => isDark ? warning : const Color(0xffc47700);
  Color get gaugeDanger => isDark ? danger : const Color(0xffd53434);
  Color get live => isDark ? ready : const Color(0xff008352);
  Color get liveDot => isDark ? ready : const Color(0xff00c97c);
  Color get resource => isDark ? accent : const Color(0xff00a4f8);
  Color get resourceIcon => isDark ? ink : const Color(0xff23486e);
  Color get unit => isDark ? muted : const Color(0xff6285ad);
  Color get vitalsTrack => isDark ? line : const Color(0xffdceaf6);
  Color get filter => isDark ? highlight : const Color(0xffe5f2ff);

  Color shield(ShieldCondition condition) => switch (condition) {
        ShieldCondition.normal => accent,
        ShieldCondition.damaged => gaugeWarning,
        ShieldCondition.critical => gaugeDanger,
      };

  SystemUiOverlayStyle get overlay =>
      (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: surface,
              systemNavigationBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark);

  TextStyle type(double size,
          {Color? color, FontWeight weight = FontWeight.w600}) =>
      TextStyle(
          color: color ?? ink,
          fontSize: size,
          fontWeight: weight,
          height: 1.2,
          letterSpacing: 0,
          fontFeatures: const [FontFeature.tabularFigures()]);
}
