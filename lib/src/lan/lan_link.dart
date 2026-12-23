import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:basic_utils/basic_utils.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'config.dart';
import 'lan_metrics.dart';

final _random = Random.secure();
String _secret() =>
    base64UrlEncode(List.generate(32, (_) => _random.nextInt(256)));
String _digest(String s) => sha256.convert(utf8.encode(s)).toString();

bool privateV4(String ip) {
  final a = InternetAddress.tryParse(ip);
  if (a == null || a.type != InternetAddressType.IPv4) return false;
  final b = a.rawAddress;
  return b[0] == 10 ||
      b[0] == 192 && b[1] == 168 ||
      b[0] == 172 && b[1] >= 16 && b[1] <= 31;
}

Map<String, String> _identity() {
  final pair = CryptoUtils.generateEcKeyPair();
  final key = pair.privateKey as ECPrivateKey;
  final csr = X509Utils.generateEccCsrPem(
      {'CN': 'Refuge LAN'}, key, pair.publicKey as ECPublicKey);
  return {
    'cert': X509Utils.generateSelfSignedCertificate(key, csr, 3650),
    'key': CryptoUtils.encodeEcPrivateKeyToPem(key)
  };
}

class LanLink extends ChangeNotifier {
  LanLink({required this.desktop, this.loopback = false});
  final bool desktop;
  @visibleForTesting
  final bool loopback;
  static const _store = FlutterSecureStorage();
  // Concurrent Flutter test isolates must not discover or occupy real devices.
  static final _testPort = 40000 + _random.nextInt(6000) * 3;
  static const _protocol = gameCandidate ? 3 : 2;
  static const _prefix = 'RefugeLAN/$_protocol';
  static const storagePrefix =
      gameCandidate ? 'refuge_dashboard_v3' : 'refuge_lan_v2';
  int get _phonePort => loopback ? _testPort : (gameCandidate ? 39881 : 39871);
  int get _pcPort => _phonePort + 1;
  int get _tlsPort => _phonePort + 2;
  String get _key => '${storagePrefix}_${desktop ? "pc" : "phone"}';
  final _clock = Stopwatch()..start();
  final _seen = <String, ({String host, int time})>{};
  List<String> get devices {
    // One machine can advertise on Ethernet and Wi-Fi simultaneously.
    final byHost = <String, String>{};
    for (final entry in _seen.entries) {
      if (entry.key == remembered || !byHost.containsKey(entry.value.host)) {
        byHost[entry.value.host] = entry.key;
      }
    }
    return byHost.values.toList();
  }

  List<String> routes(String ip) => [
        for (final entry in _seen.entries)
          if (entry.value.host == _seen[ip]?.host) entry.key
      ];
  void connectDevice(String ip) {
    final candidates = routes(ip);
    select(ip);
    if (candidates.length > 1 && _socket == null) {
      _targets = [ip, ...candidates.where((other) => other != ip)];
      _cursor = 1;
      _auto = false;
    }
  }

  int _priority(String ip) {
    if (_seen.containsKey(ip)) return 0;
    final prefix = ip.substring(0, ip.lastIndexOf('.') + 1);
    return addresses.any((a) => a.startsWith(prefix)) ? 1 : 2;
  }

  List<String> addresses = [];
  String status = '准备中', peer = '', code = '', target = '';
  bool active = false, accepted = false, connected = false;
  int? discoveryMs, reconnectMs;
  int _start = 0;
  int? _lost;
  String _pin = '', _token = '', _nonce = '', _commit = '';
  bool _paused = false;
  bool _approved = false, _dialing = false, _closed = false;
  // A saved pair may belong to a different peer than this socket.
  bool _resuming = false;
  Packet? _pair;
  bool get paired => _pair != null;
  ValueChanged<Packet>? onData;
  String _hostId = '', _ticket = '', _invite = '';
  int _expires = 0, _cursor = 0;
  List<String> _targets = [];
  bool _auto = true;

  void sendData(Packet data) {
    if (connected) _send('dashboard', {'data': data});
  }

  int get _utc => DateTime.now().millisecondsSinceEpoch;
  String get invitation {
    if (!desktop || !active || _socket != null || addresses.isEmpty) return '';
    if (_utc >= _expires) {
      _invite = _secret().substring(0, 22);
      _expires = _utc + 120000;
    }
    return jsonEncode({
      'refuge': _protocol,
      'pc': _hostId,
      'ips': addresses.take(12).toList(),
      'until': _expires,
      'invite': _invite
    });
  }

  String? scan(String data) {
    if (desktop || !active || _socket != null || data.length > 1024) {
      return '当前无法扫码连接';
    }
    try {
      final q = jsonDecode(data) as Packet;
      if (q['refuge'] != _protocol) return '请扫描相同版本的避难所配对码';
      final until = q['until'] as int;
      if (until < _utc || until > _utc + 180000) return '二维码已过期';
      final ips = List<String>.from(q['ips']);
      if (ips.isEmpty ||
          ips.length > 12 ||
          !ips.every(_allowed) ||
          (q['invite'] as String).length != 22 ||
          (q['pc'] as String).length != 16) {
        return '无效的配对地址';
      }
      _targets = ips..sort((a, b) => _priority(a).compareTo(_priority(b)));
      _cursor = 0;
      _ticket = q['invite'];
      _expires = until;
      _auto = false;
      _paused = false;
      _beacon();
      return null;
    } catch (_) {
      return '无效的避难所配对码';
    }
  }

  String get remembered => _pair?['ip'] ?? '';
  SecureServerSocket? _server;
  SecureSocket? _socket;
  final _udp = <RawDatagramSocket>[];
  Timer? _advertise, _timeout, _heartbeat, _flight, _refresh;
  late LanMetrics metrics = LanMetrics(desktop, _send);
  int _lastPacket = 0;
  int get _now => _clock.elapsedMilliseconds;

  void _update() {
    if (!_closed) notifyListeners();
  }

  Timer? _networkWatch;
  Future<List<InternetAddress>> _interfaces() async => loopback
      ? [InternetAddress.loopbackIPv4]
      : (await NetworkInterface.list(type: InternetAddressType.IPv4))
          .expand((i) => i.addresses)
          .where((a) => privateV4(a.address))
          .toList();

  // Windows discovery sockets are bound to specific interfaces. A DHCP
  // change needs fresh bindings even when the app lives only in the tray.
  Future<void> _checkInterfaces() async {
    if (_closed || _socket != null || _dialing) return;
    final ips = await _interfaces();
    if (_closed ||
        _socket != null ||
        _dialing ||
        (active && _advertise == null)) {
      return;
    }
    final next = ips.map((e) => e.address).toList();
    if (setEquals(next.toSet(), addresses.toSet())) return;
    if (!desktop && active) {
      addresses = next;
      _update();
      return;
    }
    _shutdown();
    await start();
  }

  Future<void> start() async {
    if (_closed || active) return;
    active = true;
    _start = _now;
    discoveryMs = null;
    status = '正在启动';
    _update();
    try {
      final saved = await _store.read(key: _key);
      if (_closed) return;
      _pair = saved == null ? null : jsonDecode(saved);
      if (desktop) {
        final idKey = '${_key}_id';
        final id = await _store.read(key: idKey);
        _hostId = id ?? _secret().substring(0, 16);
        if (id == null) await _store.write(key: idKey, value: _hostId);
      } else if (paired && _allowed(remembered)) {
        target = remembered;
      }
      if (_closed) return;
      if (!loopback) {
        _networkWatch ??= Timer.periodic(
            const Duration(seconds: 5), (_) => _checkInterfaces().ignore());
      }
      final ips = await _interfaces();
      if (_closed) return;
      addresses = ips.map((a) => a.address).toList();
      if (ips.isEmpty) throw const SocketException('no LAN');
      if (!desktop) {
        final identityKey = '${_key}_identity';
        final pem = await _store.read(key: identityKey);
        final data = pem == null
            ? await compute((_) => _identity(), null)
            : jsonDecode(pem);
        if (pem == null) {
          await _store.write(key: identityKey, value: jsonEncode(data));
        }
        final cert = data['cert'] as String;
        _pin =
            sha256.convert(CryptoUtils.getBytesFromPEMString(cert)).toString();
        final ctx = SecurityContext()
          ..useCertificateChainBytes(utf8.encode(cert))
          ..usePrivateKeyBytes(utf8.encode(data['key']));
        final server = await SecureServerSocket.bind(
            loopback ? ips.first : InternetAddress.anyIPv4, _tlsPort, ctx);
        if (_closed) {
          await server.close();
          return;
        }
        _server = server;
        server.listen((s) {
          if (_closed || _socket != null || s.remoteAddress.address != target) {
            s.destroy();
            return;
          }
          _attach(s);
        }, onError: (Object _) {});
      }
      for (final bind
          in desktop || loopback ? ips : [InternetAddress.anyIPv4]) {
        try {
          final udp = await RawDatagramSocket.bind(
              bind, desktop ? _pcPort : _phonePort);
          if (_closed) {
            udp.close();
            return;
          }
          // Only the PC advertises. iOS pairs by QR and sends unicast joins.
          if (desktop) udp.broadcastEnabled = true;
          _udp.add(udp);
          udp.listen((event) {
            if (event != RawSocketEvent.read) return;
            final datagram = udp.receive();
            if (datagram != null) _discover(udp, datagram);
          }, onError: (Object _) {});
        } on SocketException {
          continue;
        }
      }
      if (_closed) return;
      if (_udp.isEmpty) throw const SocketException('no UDP');
      status = desktop ? '等待手机连接' : '手机互联';
      _advertise = Timer.periodic(const Duration(seconds: 1), (_) => _beacon());
      _beacon();
      _update();
    } catch (_) {
      _shutdown();
      status = '互联启动失败';
      _update();
    }
  }

  void _udpSend(RawDatagramSocket udp, String type, String ip) {
    try {
      udp.send(ascii.encode('$_prefix $type'), InternetAddress(ip),
          desktop ? _phonePort : _pcPort);
    } on SocketException {/* Retry on next beacon. */}
  }

  void _beacon() {
    if (_socket != null || _closed) return;
    if (_ticket.isNotEmpty && _utc > _expires) {
      _clearInvite();
      target = '';
      status = '二维码已过期';
    }
    if (_targets.isNotEmpty) {
      target = _targets[_cursor++ % _targets.length];
      status = '正在连接 $target';
    }
    _seen.removeWhere((ip, t) => _now - t.time > 5000);
    for (final udp in _udp) {
      if (desktop) {
        _udpSend(
            udp, 'pc $_hostId', loopback ? '127.0.0.1' : '255.255.255.255');
        if (target.isNotEmpty) _dial(target);
      } else if (target.isNotEmpty) {
        _udpSend(udp, 'join', target);
      }
    }
    _update();
  }

  bool _allowed(String ip) => loopback ? ip == '127.0.0.1' : privateV4(ip);

  void _discover(RawDatagramSocket udp, Datagram d) {
    final ip = d.address.address;
    if (!_allowed(ip) || d.data.length > 64 || _socket != null) return;
    final msg = latin1.decode(d.data);
    if (msg.startsWith('RefugeLAN/') && !msg.startsWith('$_prefix ')) {
      status = '互联版本不匹配，请更新两端应用';
      _update();
      return;
    }
    if (desktop && msg == '$_prefix join' && d.port == _phonePort) {
      if (target.isEmpty || ip == target) _dial(ip, source: udp.address);
    } else if (!desktop &&
        msg.startsWith('$_prefix pc ') &&
        d.port == _pcPort) {
      final host = msg.substring('$_prefix pc '.length);
      if (!RegExp(r'^[A-Za-z0-9_-]{16}$').hasMatch(host)) return;
      discoveryMs ??= _now - _start;
      if (_seen.length < 16 || _seen.containsKey(ip)) {
        _seen[ip] = (host: host, time: _now);
      }
      // The host ID is a routing hint for DHCP changes, not a login check.
      if (!_paused &&
          _auto &&
          paired &&
          host == _pair!['pc'] &&
          _seen[target]?.host != host) {
        target = ip;
      }
      if (ip == target) _udpSend(udp, 'join', ip);
      _update();
    }
  }

  void select(String ip) {
    if (!_allowed(ip) || !active || _socket != null) return;
    _paused = false;
    _auto = false;
    _clearInvite();
    target = ip;
    status = '正在连接 $ip';
    _beacon();
  }

  Future<void> _dial(String ip, {InternetAddress? source}) async {
    if (_dialing || _socket != null || _closed) return;
    _dialing = true;
    try {
      // A PC can advertise Ethernet and Wi-Fi on the same LAN. The phone
      // accepts only the address the user selected, even if Windows would
      // otherwise route this connection over its other interface.
      const limit = Duration(seconds: 3);
      final tcp = await Socket.connect(ip, _tlsPort,
          sourceAddress: source, timeout: limit);
      // Phones use self-signed certificates. An unknown certificate can
      // enter the pairing screen, but cannot resume the saved session.
      final tls = SecureSocket.secure(tcp,
          host: ip,
          context: SecurityContext(withTrustedRoots: false),
          onBadCertificate: (_) => _allowed(ip));
      final s = await tls.timeout(limit, onTimeout: () {
        tls.then((lateSocket) => lateSocket.destroy()).ignore();
        throw TimeoutException('TLS');
      });
      if (_closed || _socket != null) {
        s.destroy();
        return;
      }
      _pin = sha256.convert(s.peerCertificate!.der).toString();
      _attach(s);
    } catch (_) {
      status = '连接失败';
      _update();
    } finally {
      _dialing = false;
    }
  }

  void _attach(SecureSocket socket) {
    _socket = socket;
    socket.done
        .ignore(); // Stream and heartbeat handle disconnects, including RST.
    socket.setOption(SocketOption.tcpNoDelay, true);
    peer = socket.remoteAddress.address;
    _lastPacket = _now;
    _timeout = Timer(const Duration(seconds: 60), reject);
    final bytes = <int>[];
    socket.listen((chunk) {
      try {
        for (final byte in chunk) {
          if (_socket != socket) return;
          if (byte == 10) {
            _receive(jsonDecode(utf8.decode(bytes)) as Packet);
            bytes.clear();
          } else {
            if (bytes.length >= 131072) throw const FormatException();
            bytes.add(byte);
          }
        }
      } catch (_) {
        _drop('收到无效数据');
      }
    }, onDone: () {
      if (_socket == socket) _drop('正在重连');
    }, onError: (Object _) {
      if (_socket == socket) _drop('正在重连');
    });
    if (desktop) _hello(resume: _pair?['pin'] == _pin);
  }

  void _hello({required bool resume}) {
    _resuming = resume;
    _token = resume ? _pair!['token'] as String : _secret();
    _send('hello', {
      'v': _protocol,
      'pc': _hostId,
      'commit': _digest(_token),
      'resume': resume
    });
  }

  void _send(String type, Packet fields) {
    _socket?.add(utf8.encode('${jsonEncode({'type': type, ...fields})}\n'));
  }

  String _proof() => Hmac(sha256, utf8.encode(_token))
      .convert(utf8.encode('$_pin/$_nonce'))
      .toString();

  void _receive(Packet p) {
    _lastPacket = _now;
    final kind = p['type'];
    if (kind == 'reject' || kind == 'leave') {
      _paused = true;
      target = '';
      _drop(kind == 'reject' ? '配对失败' : '对方已断开');
      return;
    }
    if (connected) {
      if (kind == 'dashboard') {
        onData?.call(p['data'] as Packet);
      } else if (lanTest || loopback || kind == 'ping' || kind == 'pong') {
        metrics.receive(p);
      }
      return;
    }
    if (kind == 'hello' && !desktop && _nonce.isEmpty) {
      if (p['v'] != _protocol) {
        reject();
        status = '互联版本不匹配，请更新两端应用';
        _update();
        return;
      }
      _hostId = p['pc'] as String;
      _resuming = p['resume'] as bool;
      _commit = p['commit'] as String;
      if (_resuming && (!paired || _digest(_pair!['token']) != _commit)) {
        // The phone may have forgotten this PC or paired with another one.
        // Ask for a fresh commitment before sending our challenge.
        _send('pair', {});
        return;
      }
      _nonce = _secret();
      _send('challenge', {'nonce': _nonce, 'v': _protocol, 'invite': _ticket});
    } else if (kind == 'pair' && desktop && _resuming && _nonce.isEmpty) {
      _hello(resume: false);
    } else if (kind == 'challenge' && desktop && _nonce.isEmpty) {
      if (p['v'] != _protocol ||
          p['invite'] != '' && (p['invite'] != _invite || _utc >= _expires)) {
        reject();
        return;
      }
      _nonce = p['nonce'] as String;
      if (_resuming) {
        _send('auth', {'proof': _proof()});
      } else {
        _send('reveal', {'token': _token});
        _showCode();
      }
    } else if (kind == 'auth' && !desktop && _resuming && _nonce.isNotEmpty) {
      _token = _pair!['token'];
      if (p['proof'] != _proof()) {
        reject();
        return;
      }
      _send('ready', {});
      _online();
    } else if (kind == 'ready' && desktop && _resuming && _nonce.isNotEmpty) {
      _online();
    } else if (kind == 'reveal' &&
        !desktop &&
        !_resuming &&
        _nonce.isNotEmpty &&
        code.isEmpty) {
      _token = p['token'] as String;
      if (_digest(_token) != _commit) {
        reject();
        return;
      }
      _showCode();
    } else if (kind == 'accept' && code.isNotEmpty) {
      _approved = true;
      if (accepted) _remember();
    } else {
      reject();
    }
  }

  // Commit before the random challenge so neither side can choose the code.
  void _showCode() {
    final hash = _digest('$_pin/$_nonce/$_token');
    code = (int.parse(hash.substring(0, 12), radix: 16) % 1000000)
        .toString()
        .padLeft(6, '0');
    status = '请核对两端配对码';
    _update();
  }

  void confirm() {
    if (code.isEmpty || accepted) return;
    accepted = true;
    _send('accept', {});
    if (_approved) _remember();
    _update();
  }

  void _clearInvite() {
    _targets = [];
    _ticket = '';
    _expires = 0;
  }

  void _remember() {
    _pair = {'pin': _pin, 'token': _token, 'ip': peer, 'pc': _hostId};
    _online();
    _save();
  }

  void _save() {
    _store.write(key: _key, value: jsonEncode(_pair)).catchError((_) {
      status = '已连接，但无法保存配对';
      _update();
    });
  }

  void _online() {
    _timeout?.cancel();
    _paused = false;
    _clearInvite();
    _seen.clear();
    _auto = true;
    if (desktop) target = '';
    if (_pair!['ip'] != peer || _pair!['pc'] != _hostId) {
      _pair!['ip'] = peer;
      _pair!['pc'] = _hostId;
      _save();
    }
    connected = true;
    code = '';
    status = '已连接';
    if (_lost != null) reconnectMs = _now - _lost!;
    _lost = null;
    metrics = LanMetrics(desktop, _send);
    _heartbeat = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_now - _lastPacket > 5000) {
        _drop('正在重连');
        return;
      }
      metrics.ping();
    });
    _refresh =
        Timer.periodic(const Duration(milliseconds: 250), (_) => _update());
    _update();
  }

  void simulate() {
    if (!connected || !desktop || metrics.flying) return;
    metrics.startFlight();
    _flight = Timer.periodic(const Duration(milliseconds: 50), (t) {
      metrics.tick();
      if (metrics.frames >= LanMetrics.total) t.cancel();
    });
  }

  void interrupt() => _drop('正在重连');

  void reject() {
    _paused = true;
    target = '';
    _send(connected ? 'leave' : 'reject', {});
    _drop(connected ? '已断开' : '已拒绝配对', flush: true);
  }

  Future<void> forget() async {
    reject();
    try {
      await _store.delete(key: _key);
    } catch (_) {
      status = '解除配对失败';
      _update();
      return;
    }
    _pair = null;
    status = '已解除本机配对';
    _update();
  }

  void _drop(String reason, {bool flush = false}) {
    // A deliberate disconnect can be followed by minutes of user input.
    // Only time recovery from an interrupted session.
    if (_paused || flush) {
      _lost = reconnectMs = null;
    } else if (connected) {
      _lost = _now;
    }
    if (_paused || connected || !active) _clearInvite();
    _heartbeat?.cancel();
    _refresh?.cancel();
    _timeout?.cancel();
    _flight?.cancel();
    final s = _socket;
    _socket = null;
    if (flush && s != null) {
      s.flush().then((_) => s.close()).whenComplete(s.destroy).ignore();
    } else {
      s?.destroy();
    }
    connected = accepted = _approved = _resuming = false;
    _token = _nonce = _commit = code = peer = '';
    status = reason;
    _update();
  }

  void _shutdown() {
    active = false;
    _advertise?.cancel();
    _advertise = null;
    for (final u in _udp) {
      u.close();
    }
    _udp.clear();
    _server?.close().ignore();
    _server = null;
    _drop('已停止');
  }

  @override
  void dispose() {
    _closed = true;
    _networkWatch?.cancel();
    _shutdown();
    super.dispose();
  }
}
