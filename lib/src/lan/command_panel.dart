part of 'flight_page.dart';

// The ripple acknowledges the tap. Only errors need a separate message.
WidgetStateProperty<Color?> _commandOverlay(Color color) =>
    WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return color.withValues(alpha: .22);
      }
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused)) {
        return color.withValues(alpha: .09);
      }
      return null;
    });

Future<void> _showCommandResult(
    BuildContext context, Future<String?> reply) async {
  final result = await reply;
  if (result == null ||
      !context.mounted ||
      ModalRoute.of(context)?.isCurrent == false) {
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        content: Text(result),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2)));
}

class _QuickCommands extends StatefulWidget {
  const _QuickCommands(this.controls);
  final SystemControls? controls;
  @override
  State<_QuickCommands> createState() => _QuickCommandsState();
}

class _QuickCommandsState extends State<_QuickCommands> {
  static const _key = 'refuge.lan.quick.v1';
  static const _default = [
    QuickAction.ping,
    QuickAction.reset,
    QuickAction.power
  ];
  List<QuickAction> _items = _default;
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final names = (await SharedPreferences.getInstance()).getStringList(_key);
      if (!mounted || _edited || names == null) return;
      final saved = names
          .map((n) => QuickAction.values.asNameMap()[n])
          .whereType<QuickAction>()
          .toSet()
          .take(6)
          .toList();
      if (saved.isNotEmpty) setState(() => _items = saved);
    } catch (_) {/* Defaults are usable when preferences are unavailable. */}
  }

  Future<void> _edit() async {
    _edited = true;
    final draft = _items.toList();
    final choices = await showModalBottomSheet<List<QuickAction>>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (context) => StatefulBuilder(builder: (context, update) {
              final palette = _DashboardPalette.of(context);
              return FractionallySizedBox(
                  heightFactor: .75,
                  child: Column(children: [
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(children: [
                          Expanded(
                              child: Text('快捷操作  ${draft.length}/6',
                                  style: palette.type(18))),
                          TextButton(
                              onPressed: () => update(() {
                                    draft
                                      ..clear()
                                      ..addAll(_default);
                                  }),
                              child: const Text('重置')),
                          FilledButton(
                              onPressed: draft.isEmpty
                                  ? null
                                  : () => Navigator.pop(context, draft),
                              child: const Text('完成'))
                        ])),
                    const SizedBox(height: 8),
                    Expanded(
                        child: ListView(children: [
                      for (final item in QuickAction.values)
                        CheckboxListTile(
                            title: Text(item.label),
                            secondary: Text(
                                draft.contains(item)
                                    ? '${draft.indexOf(item) + 1}'
                                    : '',
                                style: palette.type(16, color: palette.accent)),
                            value: draft.contains(item),
                            onChanged:
                                (!draft.contains(item) && draft.length >= 6)
                                    ? null
                                    : (checked) => update(() {
                                          if (checked == true) {
                                            draft.add(item);
                                          } else {
                                            draft.remove(item);
                                          }
                                        }))
                    ]))
                  ]));
            }));
    if (!mounted || choices == null) return;
    setState(() => _items = choices);
    try {
      final saved = await (await SharedPreferences.getInstance())
          .setStringList(_key, choices.map((item) => item.name).toList());
      if (saved) return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('快捷操作保存失败')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    if (MediaQuery.sizeOf(context).height < 650 && _items.length <= 3) {
      return _Panel(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: Row(children: [
            for (final item in _items)
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.all(2), child: _button(item))),
            IconButton(
                tooltip: '编辑快捷操作',
                onPressed: _edit,
                icon:
                    Icon(Icons.edit_outlined, size: 19, color: palette.accent))
          ]));
    }
    return _Panel(
        child: Column(children: [
      Row(children: [
        Icon(Icons.bolt_rounded, color: palette.accent, size: 20),
        const SizedBox(width: 6),
        Expanded(child: Text('快捷操作', style: palette.type(16))),
        TextButton(
            onPressed: _edit,
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            child: Text('编辑', style: palette.type(14, color: palette.accent)))
      ]),
      const SizedBox(height: 4),
      for (int i = 0; i < _items.length; i += 3)
        Row(children: [
          for (final item in _items.skip(i).take(3))
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.all(3), child: _button(item)))
        ])
    ]));
  }

  Widget _button(QuickAction item) {
    final palette = _DashboardPalette.of(context);
    final c = widget.controls;
    final busy = c?.busy(item) ?? false;
    final enabled = c != null && c.canRun(item) && !busy;
    final color = item == QuickAction.power ? palette.danger : palette.accent;
    final label =
        Text(item.label, style: const TextStyle(fontWeight: FontWeight.w600));
    return FilledButton.tonal(
        key: ValueKey(item),
        onPressed:
            enabled ? () => _showCommandResult(context, c.run(item)) : null,
        style: FilledButton.styleFrom(
                splashFactory: InkRipple.splashFactory,
                foregroundColor: color,
                backgroundColor: color.withValues(alpha: .09),
                disabledForegroundColor: palette.muted,
                disabledBackgroundColor: palette.line.withValues(alpha: .25),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)))
            .copyWith(overlayColor: _commandOverlay(color)),
        child: busy
            ? const _Working()
            : FittedBox(fit: BoxFit.scaleDown, child: label));
  }
}

class _WeaponSettings extends StatelessWidget {
  const _WeaponSettings(this.data, this.controls);
  final TacticalTelemetry data;
  final SystemControls? controls;

  @override
  Widget build(BuildContext context) => controls == null
      ? _card(context)
      : ListenableBuilder(
          listenable: controls!, builder: (context, _) => _card(context));

  Widget _card(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final turret = data.turretNightVision;
    return _Panel(
        child: Column(children: [
      Row(children: [
        Icon(Icons.tune_rounded, color: palette.accent, size: 20),
        const SizedBox(width: 7),
        Expanded(child: Text('武器设置', style: palette.type(16))),
        if (turret != null)
          Text('炮塔夜视  ${turret ? '开启' : '关闭'}',
              style: palette.type(14,
                  color: turret ? palette.ready : palette.muted))
      ]),
      if (data.settings.isNotEmpty) ...[
        Divider(height: 16, color: palette.line),
        for (int i = 0; i < WeaponSetting.values.length; i += 2)
          Row(children: [
            Expanded(child: _setting(context, WeaponSetting.values[i])),
            const SizedBox(width: 20),
            Expanded(
                child: i + 1 < WeaponSetting.values.length
                    ? _setting(context, WeaponSetting.values[i + 1])
                    : data.fallbackConvergence == null
                        ? const SizedBox.shrink()
                        : Tooltip(
                            message: '未锁定目标时使用备用武器交汇距离',
                            child: _SystemPanel._reading(palette, '备用交汇距离',
                                data.fallbackConvergence! ? '开启' : '关闭',
                                color: data.fallbackConvergence!
                                    ? palette.ready
                                    : palette.muted)))
          ])
      ]
    ]));
  }

  Widget _setting(BuildContext context, WeaponSetting item) {
    final palette = _DashboardPalette.of(context);
    final current = data.settings[item];
    final c = controls;
    final busy = c?.busy(item) ?? false;
    final canTap =
        current != null && c != null && c.canToggle(item, current) && !busy;
    return Material(
        type: MaterialType.transparency,
        child: InkWell(
            key: ValueKey(item),
            onTap: canTap
                ? () =>
                    _showCommandResult(context, c.toggleWeapon(item, current))
                : null,
            child: _SystemPanel._reading(
                palette,
                item.label,
                current == null
                    ? '—'
                    : current
                        ? '开启'
                        : '关闭',
                color: current == true ? palette.ready : palette.muted,
                trailing: busy
                    ? const _Working()
                    : canTap
                        ? _ControlSwitch(current)
                        : null)));
  }
}
