import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Session extends ChangeNotifier {
  Session({this.preferences, this.dark = false, String start = '01'})
    : _history = [start];

  final SharedPreferences? preferences;
  final List<String> _history;
  final values = <String, String>{};
  final selections = <String, Set<String>>{};
  final messages = <String>[];
  final foods = <String>[];
  final appointments = <String>[];
  bool dark, running = false, workoutPlaying = false;
  int duration = 0, water = 750;
  Timer? _clock;

  String get page => _history.last;
  bool get canGoBack => _history.length > 1;
  String? get nickname =>
      values['name']?.trim().split(RegExp(r'\s+')).firstOrNull;

  void open(String key, {bool replace = false, bool reset = false}) {
    if (page == key && !reset) return;
    if (reset) {
      _history
        ..clear()
        ..add(key);
    } else {
      if (replace) _history.removeLast();
      _history.add(key);
    }
    notifyListeners();
  }

  void back() {
    if (canGoBack) {
      _history.removeLast();
      notifyListeners();
    } else if (page != '01' && page != '20') {
      open('20', reset: true);
    }
  }

  void setDark(bool value) {
    dark = value;
    unawaited(preferences?.setBool('dark', value));
    notifyListeners();
  }

  void setValue(String field, String value) {
    values[field] = value;
    notifyListeners();
  }

  void select(String group, String value, {bool multiple = false}) {
    final selected = selections.putIfAbsent(group, () => {});
    if (multiple) {
      if (!selected.add(value)) selected.remove(value);
    } else {
      selected
        ..clear()
        ..add(value);
    }
    notifyListeners();
  }

  void addWater() {
    water += selections['82']?.contains('Bottle') == true ? 500 : 250;
    notifyListeners();
  }

  void startRun() {
    _clock?.cancel();
    duration = 0;
    running = true;
    _tick();
    open('40');
  }

  void toggleRun() {
    running = !running;
    if (running) {
      _tick();
    } else {
      _clock?.cancel();
    }
    notifyListeners();
  }

  void _tick() {
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      duration++;
      if (page == '40') notifyListeners();
    });
  }

  void finishRun() {
    _clock?.cancel();
    running = false;
    open('92');
  }

  void toggleWorkout() {
    workoutPlaying = !workoutPlaying;
    notifyListeners();
  }

  void sendMessage() {
    final message = values.remove('message')?.trim() ?? '';
    if (message.isNotEmpty) messages.add(message);
    notifyListeners();
  }

  void signOut() {
    _clock?.cancel();
    running = false;
    workoutPlaying = false;
    duration = 0;
    water = 750;
    values.clear();
    selections.clear();
    messages.clear();
    foods.clear();
    appointments.clear();
    open('01', reset: true);
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }
}
