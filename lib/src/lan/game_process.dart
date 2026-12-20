import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';

import 'game_telemetry.dart';

typedef GameProcess = ({int pid, int? birth, String name, String? image});
typedef GameDiscovery = ({GameProcess? game, bool listening});

class GameProcessService {
  static const _channel = MethodChannel('vip.kirakira.refuge_next/game');

  Future<GameDiscovery> inspect([int clientPort = 0]) async {
    final info = (await _channel.invokeMapMethod<String, dynamic>(
        'inspect', clientPort))!;
    final pid = info['pid'] as int?;
    return (
      listening: info['listening'] as bool,
      game: pid == null
          ? null
          : (
              pid: pid,
              birth: info['birth'] as int?,
              name: info['name'] as String,
              image: info['image'] as String?,
            )
    );
  }
}

typedef GameProfile = ({String? directory, String? secret});

class GamePassphraseService {
  const GamePassphraseService();

  Future<List<String>> locations() async {
    final settings = await SharedPreferences.getInstance();
    final saved = settings.getString('app.settings.gameDirectory');
    return [
      if (saved != null && saved.isNotEmpty) saved,
      r'C:\Data\RSI\StarCitizen',
      r'C:\Program Files\Roberts Space Industries\StarCitizen',
      r'C:\Program Files\RSI\StarCitizen',
    ];
  }

  Future<String?> _directory(GameProcess game, String? selected) async {
    final image = game.image;
    if (image != null) {
      final bin = p.dirname(image);
      if (p.basename(bin).toLowerCase() == 'bin64' &&
          p.basename(image).toLowerCase() == game.name.toLowerCase()) {
        return p.dirname(bin);
      }
    }
    final matches = <String, String>{};
    for (final root in selected == null ? await locations() : [selected]) {
      for (final dir in [
        root,
        for (final channel in ['LIVE', 'PTU', 'EPTU']) p.join(root, channel)
      ]) {
        if (await File(p.join(dir, 'Bin64', game.name)).exists()) {
          matches[p.normalize(dir).toLowerCase()] = dir;
        }
      }
    }
    return matches.length == 1 ? matches.values.single : null;
  }

  Future<GameProfile> read(GameProcess game, String? selected) async {
    final directory = await _directory(game, selected);
    if (directory == null) return (directory: null, secret: null);
    final files = <File, DateTime>{};
    try {
      final client = Directory(p.join(directory, 'USER', 'Client'));
      await for (final child in client.list(followLinks: false)) {
        if (child is! Directory) continue;
        final file =
            File(p.join(child.path, 'Profiles', 'default', 'attributes.xml'));
        final stat = await file.stat();
        if (stat.type == FileSystemEntityType.file &&
            stat.size <= 1024 * 1024) {
          files[file] = stat.modified;
        }
      }
    } on FileSystemException {
      // A profile can be temporarily unavailable during startup.
    }
    final newest = files.keys.toList()
      ..sort((a, b) => files[b]!.compareTo(files[a]!));
    for (final file in newest) {
      try {
        final xml = XmlDocument.parse(await file.readAsString());
        for (final attr in xml.findAllElements('Attr')) {
          if (attr.getAttribute('name') != 'GameTelemetryPassphrase') continue;
          final value = attr.getAttribute('value');
          if (value != null && GameTelemetry.validSecret(value)) {
            return (directory: directory, secret: value);
          }
        }
      } catch (_) {
        // Parse errors can include the original XML. Never surface them.
      }
    }
    return (directory: directory, secret: null);
  }
}
