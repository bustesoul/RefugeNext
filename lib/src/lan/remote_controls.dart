import 'dart:async';

import 'lan_metrics.dart';
import 'system_controls.dart';
import 'tactical_telemetry.dart';

String _id(Enum action) => switch (action) {
      QuickAction a => 'quick.${a.name}',
      WeaponSetting a => 'weapon.${a.name}',
      SystemControl a => 'system.${a.name}',
      _ => throw ArgumentError(),
    };

final _actions = {
  for (final a in <Enum>[
    ...SystemControl.values,
    ...WeaponSetting.values,
    ...QuickAction.values
  ])
    _id(a): a
};

/// Only offer commands accepted by the running SDK and the current seat.
/// An offered toggle carries the observed value, never an SDK command string.
Packet capabilities(SystemControls c) => {
      for (final current in [false, true]) ...{
        for (final a in SystemControl.values)
          if (!c.busy(a) && c.available(a, current)) _id(a): current,
        for (final a in WeaponSetting.values)
          if (!c.busy(a) && c.canToggle(a, current)) _id(a): current,
      },
      for (final a in QuickAction.values)
        if (!c.busy(a) && c.canRun(a))
          _id(a): a == QuickAction.power ? c.powerState : null,
    };

Future<String?> executeRemote(SystemControls c, Packet p) async {
  final key = p['action'];
  final a = _actions[key];
  final current = p['current'];
  if (a == null || p['epoch'] != c.epoch || c.busy(a)) return '操作已失效';
  final allowed = capabilities(c);
  if (!allowed.containsKey(key) || current != allowed[key]) return '游戏状态已变化';
  final epoch = c.epoch;
  final error = await switch (a) {
    QuickAction q => c.run(q),
    WeaponSetting w => c.toggleWeapon(w, current),
    SystemControl s => c.request(s, current),
    _ => Future<String?>.value('不支持的操作')
  };
  return epoch == c.epoch ? error : '席位或连接已变化';
}

class RemoteControls extends SystemControls {
  RemoteControls(this._send);
  final void Function(Packet) _send;
  Packet _allowed = {};
  int _seat = -1, _seq = 0;
  final _outstanding = <Enum, ({int seq, Completer<String?> reply})>{};

  void refresh(int epoch, Packet allowed) {
    if (_seat != epoch) cancel();
    _seat = epoch;
    _allowed = allowed;
  }

  void cancel() {
    _allowed = {};
    for (final item in _outstanding.values) {
      if (!item.reply.isCompleted) item.reply.complete('连接或席位已变化');
    }
    _outstanding.clear();
  }

  void result(Packet p) {
    final reply = _outstanding[_actions[p['action']]];
    if (reply != null && reply.seq == p['seq'] && !reply.reply.isCompleted) {
      reply.reply.complete(p['error']);
    }
  }

  @override
  bool busy(Enum c) => _outstanding.containsKey(c);
  @override
  bool available(SystemControl c, bool current) => _allowed[_id(c)] == current;
  @override
  bool canRun(QuickAction action) => _allowed.containsKey(_id(action));
  @override
  bool canToggle(WeaponSetting setting, bool current) =>
      _allowed[_id(setting)] == current;
  @override
  Future<String?> run(QuickAction action) =>
      _request(action, _allowed[_id(action)]);
  @override
  Future<String?> request(SystemControl c, bool current) =>
      _request(c, current);
  @override
  Future<String?> toggleWeapon(WeaponSetting setting, bool current) =>
      _request(setting, current);

  Future<String?> _request(Enum a, bool? current) async {
    final key = _id(a);
    if (busy(a) || !_allowed.containsKey(key) || current != _allowed[key]) {
      return '当前状态不支持此操作';
    }
    final id = ++_seq;
    final reply = Completer<String?>();
    _outstanding[a] = (seq: id, reply: reply);
    _send({
      'kind': 'command',
      'epoch': _seat,
      'seq': id,
      'action': key,
      'current': current
    });
    notifyListeners();
    try {
      return await reply.future.timeout(const Duration(seconds: 6),
          onTimeout: () => '电脑未响应，请核对游戏状态');
    } finally {
      if (_outstanding[a]?.seq == id) {
        _outstanding.remove(a);
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }
}
