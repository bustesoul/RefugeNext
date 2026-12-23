import 'dart:io';

const lanTest = bool.fromEnvironment('REFUGE_LAN_TEST');
// Product identity stays independent from the opt-in dashboard capability.
const gameDashboard = lanTest || bool.fromEnvironment('REFUGE_GAME_DASHBOARD');
const gameCandidate = gameDashboard && !lanTest;
bool get gameCompanion => Platform.isAndroid || Platform.isIOS;
bool get showGameConnection =>
    gameCandidate && (Platform.isWindows || gameCompanion);

const desktopDataFolder = lanTest ? 'refuge_next_lan' : 'refuge_next';
const appTitle = lanTest ? '避难所 · 局域网测试' : '星河避难所';
