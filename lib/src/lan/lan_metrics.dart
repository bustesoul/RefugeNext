import 'dart:math';

typedef Packet = Map<String, dynamic>;
typedef Send = void Function(String type, Packet fields);

/// Counters always describe one authenticated TLS session.
class LanMetrics {
  LanMetrics(this.desktop, this.send);
  final bool desktop;
  final Send send;
  final _clock = Stopwatch()..start();
  final _latencies = <int>[];
  final messages = <String>[];
  int tx = 0, rx = 0, acknowledged = 0, errors = 0;
  int frames = 0, received = 0, frameErrors = 0, elapsedMs = 0;
  int? _pendingPing;
  bool flying = false;
  final _flight = Stopwatch();
  static const total = 6000;
  Packet? sample;

  int get samples => _latencies.length;
  double? get p95 {
    if (samples == 0) return null;
    final sorted = _latencies.toList()..sort();
    return sorted[(samples * .95).ceil() - 1] / 1000;
  }

  void ping() {
    if (_pendingPing != null) return;
    _pendingPing = _clock.elapsedMicroseconds;
    send('ping', {'time': _pendingPing});
  }

  void _log(String text) {
    messages.insert(0, text);
    if (messages.length > 6) messages.removeLast();
  }

  void text(String body) {
    send('text', {
      'id': ++tx,
      'body': body,
      'at': DateTime.now().millisecondsSinceEpoch
    });
    _log('我  ·  $body');
  }

  void burst({bool request = true}) {
    if (request) send('burst', {});
    for (var i = 1; i <= 100; i++) {
      text('避难所 • Flight #$i 🚀');
    }
  }

  void _resetFlight() {
    frames = received = frameErrors = elapsedMs = 0;
    sample = null;
    flying = true;
  }

  void startFlight() {
    if (!desktop || flying) return;
    _resetFlight();
    _flight
      ..reset()
      ..start();
    send('start', {});
  }

  void tick() {
    if (!desktop || !flying || frames >= total) return;
    final n = ++frames;
    elapsedMs = _flight.elapsedMilliseconds;
    sample = {
      'id': n,
      'ms': elapsedMs,
      'speed': (450 + 350 * sin(n / 100)).round(),
      'shield': 100 - n ~/ 120,
      'quantum': 100 - n ~/ 150,
      'hydrogen': 100 - n ~/ 90
    };
    send('frame', sample!);
  }

  void receive(Packet p) {
    switch (p['type']) {
      case 'ping':
        send('pong', {'time': p['time'] as int});
      case 'pong':
        if (_pendingPing == null || _pendingPing != p['time']) return;
        _latencies.add(_clock.elapsedMicroseconds - _pendingPing!);
        if (samples > 1800) _latencies.removeAt(0);
        _pendingPing = null;
      case 'burst':
        burst(request: false);
      case 'text':
        final id = p['id'] as int;
        final body = p['body'] as String;
        if (id != rx + 1) {
          errors++;
          return;
        }
        rx++;
        _log('对方  ·  $body');
        send('ack', {'id': id});
      case 'ack':
        if (p['id'] == acknowledged + 1 && acknowledged < tx) {
          acknowledged++;
        } else {
          errors++;
        }
      case 'start' when !desktop:
        _resetFlight();
      case 'frame' when !desktop && flying:
        final n = p['id'] as int;
        if (n != frames + 1) frameErrors++;
        received++;
        frames = n;
        elapsedMs = p['ms'] as int;
        sample = p;
        if (n >= total) flying = false;
        if (n % 20 == 0 || !flying) {
          send('progress',
              {'received': received, 'errors': frameErrors, 'done': !flying});
        }
      case 'progress' when desktop:
        received = p['received'] as int;
        frameErrors = p['errors'] as int;
        if (p['done'] == true) flying = false;
      default:
        throw const FormatException('未知数据');
    }
  }
}
