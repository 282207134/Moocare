import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:moocare/app.dart';
import 'package:moocare/design/design_book.dart';
import 'package:moocare/features/session.dart';

const _package = 'app.moocare.moocare';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final output = Directory('/data/user/0/$_package/files/moocare-captures');
  await output.create(recursive: true);
  final done = File('${output.path}/done.json');
  if (await done.exists()) await done.delete();
  await _serve(output);
  final errors = <String>[];
  FlutterError.onError = (details) {
    errors.add(details.exceptionAsString());
    FlutterError.presentError(details);
  };
  final book = await DesignBook.load();
  final session = Session();
  final boundary = GlobalKey();
  var nextFrame = Completer<String>();
  var captured = 0;
  runApp(
    MoocareApp(
      book: book,
      session: session,
      captureBoundary: boundary,
      onFrame: (id) {
        if (!nextFrame.isCompleted) nextFrame.complete(id);
      },
    ),
  );

  try {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';
      final folder = await Directory('${output.path}/$theme')
          .create(recursive: true);
      for (final spec in book.screens) {
        if (session.dark != dark) session.setDark(dark);
        session.open(spec.key, reset: true);
        final id = await nextFrame.future.timeout(const Duration(seconds: 25));
        if (id != spec.idFor(dark)) {
          throw StateError('Expected ${spec.idFor(dark)}, rendered $id');
        }
        nextFrame = Completer<String>();
        final box =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 1.25);
        try {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('${folder.path}/${spec.key}.png')
              .writeAsBytes(png!.buffer.asUint8List());
        } finally {
          image.dispose();
        }
        captured++;
        if (captured % 20 == 0) debugPrint('Moocare capture: $captured of 200');
      }
    }
  } catch (error, stack) {
    errors.add('$error\n$stack');
  }
  await done.writeAsString(
    jsonEncode({'captured': captured, 'errors': errors}),
    flush: true,
  );
}

Future<void> _serve(Directory output) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 9876);
  final validPath = RegExp(r'^/(?:done\.json|(?:light|dark)/[a-z0-9-]+\.png)$');
  server.listen((request) async {
    final route = request.uri.path;
    if (request.method == 'DELETE' && route == '/captures') {
      await output.delete(recursive: true);
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
      await server.close();
      return;
    }
    if (request.method != 'GET' || !validPath.hasMatch(route)) {
      request.response.statusCode = HttpStatus.notFound;
    } else {
      final file = File('${output.path}$route');
      if (await file.exists()) {
        request.response.headers.contentType = route.endsWith('.png')
            ? ContentType('image', 'png')
            : ContentType.json;
        await request.response.addStream(file.openRead());
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
    }
    await request.response.close();
  });
}
