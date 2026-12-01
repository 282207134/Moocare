import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import 'design_book.dart';

class DesignPainter extends CustomPainter {
  DesignPainter({
    required this.frame,
    required this.images,
    required this.scale,
    this.replacements = const {},
    this.highlights = const {},
  });

  final FrameDesign frame;
  final Map<String, ui.Image> images;
  final Map<String, String> replacements;
  final Set<Rect> highlights;
  final double scale;

  static final _pathCache = <String, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(scale);
    canvas.clipRect(Rect.fromLTWH(0, 0, frame.width, frame.height));
    _draw(canvas, frame.art);
    for (final rect in highlights) {
      final border = Paint()
        ..color = const Color(0xFF816FE8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        border,
      );
    }
    canvas.restore();
  }

  void _draw(Canvas canvas, Json layer) {
    final bounds = rectFrom(layer['b'] as List);
    final opacity = number(layer['o'] ?? 1);
    if (opacity <= 0) return;
    final type = layer['k'] as String;
    final blur =
        type == 'g' &&
        bounds.width > frame.width * 2 &&
        (layer['c'] as List?)?.length == 3 &&
        (layer['c'] as List).every((item) => item['k'] == 'e');
    final composite = opacity < 1 || blur;
    if (composite) {
      final paint = Paint()..color = Color.fromRGBO(255, 255, 255, opacity);
      if (blur) {
        paint.imageFilter = ui.ImageFilter.blur(sigmaX: 102, sigmaY: 102);
      }
      canvas.saveLayer(null, paint);
    }

    if (type == 't') {
      _text(canvas, layer, bounds);
    } else {
      final path = _path(layer);
      final fills = (layer['f'] as List?) ?? const [];
      final strokes = (layer['s'] as List?) ?? const [];
      if (!path.getBounds().isEmpty || type == 'l' || type == 'v') {
        if (fills.isNotEmpty) {
          for (final shadow in (layer['sh'] as List?) ?? const []) {
            final color = rgba(shadow[3] as String);
            if (color.a == 0) continue;
            canvas.drawPath(
              path.shift(Offset(number(shadow[0]), number(shadow[1]))),
              Paint()
                ..color = color
                ..maskFilter = MaskFilter.blur(
                  BlurStyle.normal,
                  math.max(0.5, number(shadow[2]) / 2),
                ),
            );
          }
        }
        for (final fill in fills) {
          if (fill is List && fill.first == 'I') {
            _photo(canvas, layer, path);
          } else {
            canvas.drawPath(path, _paint(fill, path.getBounds()));
          }
        }
        if (strokes.isNotEmpty) {
          final lineWidth = number(layer['sw']);
          if (lineWidth > 0) {
            final inside = layer['sa'] == 'INSIDE';
            final outside = layer['sa'] == 'OUTSIDE';
            if (inside) {
              canvas.save();
              canvas.clipPath(path);
            }
            for (final stroke in strokes) {
              canvas.drawPath(
                path,
                _paint(stroke, path.getBounds())
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = (inside || outside)
                      ? lineWidth * 2
                      : lineWidth
                  ..strokeJoin = switch (layer['sj']) {
                    'ROUND' => StrokeJoin.round,
                    'BEVEL' => StrokeJoin.bevel,
                    _ => StrokeJoin.miter,
                  }
                  ..strokeCap = switch (layer['sc']) {
                    'ROUND' => StrokeCap.round,
                    'SQUARE' => StrokeCap.square,
                    _ => StrokeCap.butt,
                  },
              );
            }
            if (inside) canvas.restore();
          }
        }
      }

      if (layer['c'] case final List children when type != 'b') {
        canvas.save();
        if (layer['clip'] == 1) canvas.clipPath(path);
        var masking = false;
        for (final child in children.cast<Json>()) {
          if (child['mask'] != null) {
            if (masking) canvas.restore();
            if (child['mask'] == 2) _draw(canvas, child);
            canvas.save();
            final mask = _path(child, forMask: true);
            if (!mask.getBounds().isEmpty) canvas.clipPath(mask);
            masking = true;
          } else {
            _draw(canvas, child);
          }
        }
        if (masking) canvas.restore();
        canvas.restore();
      }
    }
    if (composite) canvas.restore();
  }

  Path _path(Json layer, {bool forMask = false}) {
    final bounds = rectFrom(layer['b'] as List);
    final local = Offset.zero & bounds.size;
    final type = layer['k'];
    if (type == 'b' || (type == 'g' && forMask)) {
      final children = ((layer['c'] as List?) ?? const []).cast<Json>();
      final operation = switch (layer['op']) {
        'EXCLUDE' => PathOperation.xor,
        'INTERSECT' => PathOperation.intersect,
        'SUBTRACT' => PathOperation.difference,
        _ => PathOperation.union,
      };
      Path? result;
      for (final child in children) {
        final shape = _path(child, forMask: true);
        result = result == null
            ? shape
            : Path.combine(operation, result, shape);
      }
      return result ?? (Path()..addRect(bounds));
    }
    final geometry = Path();
    if (layer['p'] case final List parts when type == 'v') {
      for (final List part in parts) {
        final key = part.first as String;
        if (_pathCache.length >= 8192) _pathCache.clear();
        final subPath = _pathCache.putIfAbsent(key, () {
          try {
            return parseSvgPathData(key);
          } on FormatException {
            return Path();
          } on ArgumentError {
            return Path();
          }
        });
        if (part[1] == 1) geometry.fillType = PathFillType.evenOdd;
        geometry.addPath(subPath, Offset.zero);
      }
    } else if (type == 'e') {
      geometry.addOval(local);
    } else if (type == 'l') {
      geometry
        ..moveTo(0, 0)
        ..lineTo(bounds.width, bounds.height);
    } else if (layer['r'] case final List corners) {
      geometry.addRRect(
        RRect.fromRectAndCorners(
          local,
          topLeft: Radius.circular(number(corners[0])),
          topRight: Radius.circular(number(corners[1])),
          bottomRight: Radius.circular(number(corners[2])),
          bottomLeft: Radius.circular(number(corners[3])),
        ),
      );
    } else {
      geometry.addRRect(
        RRect.fromRectAndRadius(local, Radius.circular(number(layer['r']))),
      );
    }
    final matrix = _matrix(layer, bounds);
    return matrix == null
        ? geometry.shift(bounds.topLeft)
        : geometry.transform(matrix);
  }

  Float64List? _matrix(Json layer, Rect bounds) {
    final transform = layer['m'] as List?;
    if (transform == null) return null;
    return Float64List.fromList([
      number(transform[0]),
      number(transform[1]),
      0,
      0,
      number(transform[2]),
      number(transform[3]),
      0,
      0,
      0,
      0,
      1,
      0,
      bounds.left,
      bounds.top,
      0,
      1,
    ]);
  }

  Paint _paint(dynamic fill, Rect bounds) {
    if (fill is String) return Paint()..color = rgba(fill);
    final entries = (fill[2] as List).cast<List>();
    final colors = entries.map((stop) => rgba(stop[1] as String)).toList();
    if (colors.isEmpty) return Paint()..color = Colors.transparent;
    if (colors.length == 1) return Paint()..color = colors.first;
    final stops = entries
        .map((stop) => number(stop[0]).clamp(0.0, 1.0))
        .toList();
    final m = (fill[1] as List).map(number).toList();
    final det = m[0] * m[4] - m[1] * m[3];
    Offset project(double x, double y) {
      if (det.abs() < 0.0001) {
        return Offset(
          bounds.left + x * bounds.width,
          bounds.top + y * bounds.height,
        );
      }
      final qx = x - m[2], qy = y - m[5];
      return Offset(
        bounds.left + (m[4] * qx - m[1] * qy) / det * bounds.width,
        bounds.top + (m[0] * qy - m[3] * qx) / det * bounds.height,
      );
    }

    if (fill[0] == 'L') {
      return Paint()
        ..shader = ui.Gradient.linear(
          project(0, 0.5),
          project(1, 0.5),
          colors,
          stops,
        );
    }
    final center = project(.5, .5);
    return Paint()
      ..shader = ui.Gradient.radial(
        center,
        math.max(0.1, (project(1, .5) - center).distance),
        colors,
        stops,
      );
  }

  void _photo(Canvas canvas, Json layer, Path mask) {
    final key = frame.photoKeys[layer['img']];
    if (key == null) return;
    final pieces = key.split(':');
    final image = images[pieces.first];
    final layerRect = mask.getBounds();
    final rect = pieces.first == 'wellness-atlas.webp' && layerRect.width > 360
        ? layerRect.intersect(Rect.fromLTWH(0, 0, frame.width, frame.height))
        : layerRect;
    if (image == null || rect.isEmpty) return;
    final isAtlas = pieces.length == 2;
    final index = isAtlas ? int.parse(pieces.last) : 0;
    final (columns, rows) = switch (pieces.first) {
      'food-atlas.webp' => (3, 2),
      'wellness-atlas.webp' => (4, 4),
      _ => (1, 1),
    };
    final tileWidth = image.width / columns;
    final tileHeight = image.height / rows;
    final input = applyBoxFit(
      BoxFit.cover,
      Size(tileWidth, tileHeight),
      rect.size,
    ).source;
    final tile = Rect.fromLTWH(
      (index % columns) * tileWidth,
      (index ~/ columns) * tileHeight,
      tileWidth,
      tileHeight,
    );
    canvas.save();
    canvas.clipPath(mask);
    canvas.drawImageRect(
      image,
      Alignment.center.inscribe(input, tile),
      rect,
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (isAtlas && rect.width >= 325 && rect.height >= 210) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            const [Color(0x66211643), Color(0x15211643), Color(0x99211643)],
            const [0, .56, 1],
          ),
      );
    }
    canvas.restore();
  }

  void _text(Canvas canvas, Json layer, Rect rect) {
    final label = replacements[layer['id']] ?? layer['t'] as String;
    if (label.isEmpty || rect.isEmpty) return;
    final fill = (layer['f'] as List?)?.firstOrNull;
    final styleName = (layer['ft'] as String? ?? '').toLowerCase();
    final runs = (layer['sp'] as List?)?.cast<List>();
    final firstColor = runs?.firstOrNull?[1] as String?;
    final rich = runs != null && label == layer['t'];
    final size = number(layer['fs']);
    final leading = number(layer['lh']);
    final align = switch (layer['ha']) {
      'CENTER' => TextAlign.center,
      'RIGHT' => TextAlign.right,
      'JUSTIFIED' => TextAlign.justify,
      _ => TextAlign.left,
    };
    final maxLines = math.max(
      label.split('\n').length,
      ((rect.height + 3) / math.max(1, leading == 0 ? size * 1.16 : leading))
          .round(),
    );
    final painter = TextPainter(
      text: TextSpan(
        text: rich ? null : label,
        children: rich
            ? runs
                  .map(
                    (run) => TextSpan(
                      text: run[0] as String,
                      style: TextStyle(
                        color: run[1] is String ? rgba(run[1] as String) : null,
                        fontWeight: run[2] is String
                            ? _fontWeight((run[2] as String).toLowerCase())
                            : null,
                      ),
                    ),
                  )
                  .toList()
            : null,
        style: TextStyle(
          color: fill is String
              ? rgba(fill)
              : firstColor != null
              ? rgba(firstColor)
              : const Color(0xFF161527),
          fontFamily: 'Roboto',
          fontWeight: _fontWeight(styleName),
          fontStyle: styleName.contains('italic')
              ? FontStyle.italic
              : FontStyle.normal,
          fontSize: size,
          height: leading > 0 && size > 0 ? leading / size : null,
          letterSpacing: number(layer['ls']),
          decoration: switch (layer['deco']) {
            'UNDERLINE' => TextDecoration.underline,
            'STRIKETHROUGH' => TextDecoration.lineThrough,
            _ => null,
          },
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: maxLines,
      ellipsis: '…',
    );
    // One-line imported labels often have a tight font-specific width.
    // Honor their alignment while giving the fallback typeface room to fit.
    final available = math.min(frame.width - rect.left + 4, rect.width + 18);
    if (available <= 0) {
      painter.dispose();
      return;
    }
    painter.layout(maxWidth: maxLines == 1 ? available : rect.width + 3);
    final x = switch (align) {
      TextAlign.center => (rect.width - painter.width) / 2,
      TextAlign.right => rect.width - painter.width,
      _ => 0.0,
    };
    final y = switch (layer['va']) {
      'CENTER' => (rect.height - painter.height) / 2,
      'BOTTOM' => rect.height - painter.height,
      _ => 0.0,
    };
    canvas.save();
    final transform = _matrix(layer, rect);
    if (transform == null) {
      canvas.translate(rect.left, rect.top);
    } else {
      canvas.transform(transform);
    }
    painter.paint(canvas, Offset(x, y));
    canvas.restore();
    painter.dispose();
  }

  FontWeight _fontWeight(String style) {
    if (style.contains('extra') || style.contains('heavy')) {
      return FontWeight.w800;
    }
    if (style.contains('semi') || style.contains('demi')) {
      return FontWeight.w600;
    }
    if (style.contains('bold')) return FontWeight.w700;
    if (style.contains('medium')) return FontWeight.w500;
    return FontWeight.w400;
  }

  @override
  bool shouldRepaint(DesignPainter previous) =>
      previous.frame != frame ||
      previous.images != images ||
      previous.scale != scale ||
      previous.replacements != replacements ||
      previous.highlights != highlights;
}
