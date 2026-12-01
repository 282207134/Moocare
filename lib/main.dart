import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'design/design_book.dart';
import 'features/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final book = await DesignBook.load();
  final preferences = await SharedPreferences.getInstance();
  final params = Uri.base.queryParameters;
  final requested = params['screen'];
  final session = Session(
    preferences: preferences,
    dark:
        params['theme'] == 'dark' ||
        (params['theme'] == null && (preferences.getBool('dark') ?? false)),
    start: book.screens.any((screen) => screen.key == requested)
        ? requested!
        : '01',
  );
  runApp(MoocareApp(book: book, session: session));
}
