import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

typedef Json = Map<String, dynamic>;

double number(Object? value) => (value as num?)?.toDouble() ?? 0;

ui.Rect rectFrom(List<dynamic> values, [int offset = 0]) => ui.Rect.fromLTWH(
  number(values[offset]),
  number(values[offset + 1]),
  number(values[offset + 2]),
  number(values[offset + 3]),
);

ui.Color rgba(String value) {
  final packed = int.parse(value, radix: 16);
  return ui.Color((packed >> 8) | ((packed & 255) << 24));
}

class ScreenSpec {
  ScreenSpec(Json json)
    : key = json['key'] as String,
      name = json['name'] as String,
      group = json['group'] as String,
      lightId = json['light'] as String,
      darkId = json['dark'] as String,
      number = json['number'] as int;

  final String key, name, group, lightId, darkId;
  final int number;

  String idFor(bool dark) => dark ? darkId : lightId;
}

class Label {
  Label(List<dynamic> row)
    : id = row[0] as String,
      text = row[1] as String,
      bounds = rectFrom(row, 2);

  final String id, text;
  final ui.Rect bounds;
}

class NamedArea {
  NamedArea(List<dynamic> row)
    : name = row[0] as String,
      bounds = rectFrom(row, 1);

  final String name;
  final ui.Rect bounds;
}

class FrameDesign {
  FrameDesign(Json json)
    : width = number(json['w']),
      height = number(json['h']),
      art = json['art'] as Json,
      labels = (json['text'] as List)
          .cast<List<dynamic>>()
          .map(Label.new)
          .toList(),
      areas = (json['named'] as List)
          .cast<List<dynamic>>()
          .map(NamedArea.new)
          .toList(),
      photoKeys = ((json['media'] as Json?) ?? const {}).cast<String, String>();

  final double width, height;
  final Json art;
  final List<Label> labels;
  final List<NamedArea> areas;
  final Map<String, String> photoKeys;
}

class DesignBook {
  DesignBook._(this.screens);

  static Future<DesignBook> load() async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/design/catalog.json'),
    );
    return DesignBook._(
      (raw as List).cast<Json>().map(ScreenSpec.new).toList(growable: false),
    );
  }

  final List<ScreenSpec> screens;
  final _frames = <String, Future<FrameDesign>>{};
  final _images = <String, Future<ui.Image>>{};

  ScreenSpec operator [](String key) =>
      screens.firstWhere((spec) => spec.key == key);

  Future<FrameDesign> frame(ScreenSpec spec, bool dark) {
    final id = spec.idFor(dark).replaceAll(':', '_');
    return _frames.putIfAbsent(id, () async {
      final source = await rootBundle.loadString('assets/design/$id.json');
      return FrameDesign(jsonDecode(source) as Json);
    });
  }

  Future<Map<String, ui.Image>> images(FrameDesign frame) async {
    final names = frame.photoKeys.values
        .map((key) => key.split(':').first)
        .toSet();
    return Map.fromEntries(
      await Future.wait(
        names.map((name) async {
          final image = await _images.putIfAbsent(name, () async {
            final data = await rootBundle.load('assets/images/$name');
            final codec = await ui.instantiateImageCodec(
              data.buffer.asUint8List(),
            );
            try {
              return (await codec.getNextFrame()).image;
            } finally {
              codec.dispose();
            }
          });
          return MapEntry(name, image);
        }),
      ),
    );
  }
}
