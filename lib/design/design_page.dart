import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../features/flows.dart';
import '../features/session.dart';
import 'design_book.dart';
import 'design_painter.dart';

class DesignPage extends StatelessWidget {
  const DesignPage({
    super.key,
    required this.frame,
    required this.spec,
    required this.session,
    required this.images,
    required this.onAction,
  });

  final FrameDesign frame;
  final ScreenSpec spec;
  final Session session;
  final Map<String, ui.Image> images;
  final ValueChanged<Control> onAction;

  Map<String, String> _replacements(List<Control> controls) {
    final values = session.values;
    final updates = <String, String>{};
    for (final item in controls) {
      if (item.field &&
          item.labelId != null &&
          (values[item.value]?.isNotEmpty ?? false)) {
        updates[item.labelId!] = '';
      }
    }
    final duration = Duration(seconds: session.duration);
    String pad(int value) => value.toString().padLeft(2, '0');
    for (final label in frame.labels) {
      final t = label.text;
      if (spec.number == 7 &&
          values['code']?.isNotEmpty == true &&
          label.bounds.top > 230 &&
          label.bounds.top < 330 &&
          RegExp(r'^\d$').hasMatch(t)) {
        updates[label.id] = '';
      }
      if (session.nickname != null && session.nickname!.isNotEmpty) {
        if (spec.number == 20 && t.contains('Welcome back')) {
          updates[label.id] = 'Welcome back,\n${session.nickname}';
        }
        if (spec.number == 97 && t.contains('Hi, Emily')) {
          updates[label.id] = 'Hi, ${session.nickname}';
        }
      }
      if (spec.number == 40 && (session.running || session.duration > 0)) {
        if (t == '0:34:11') {
          updates[label.id] =
              '${duration.inHours}:${pad(duration.inMinutes % 60)}:${pad(duration.inSeconds % 60)}';
        }
        if (t == '3,0 km') {
          updates[label.id] =
              '${(duration.inSeconds / 410).toStringAsFixed(2)} km';
        }
      }
      if (spec.number == 47 &&
          session.foods.isNotEmpty &&
          t.contains('Egg omelet')) {
        updates[label.id] =
            'You just added ${session.foods.last}\nto your breakfast.';
      }
      if (spec.number == 81 && t.contains('750ml')) {
        updates[label.id] = t.replaceFirst('750ml', '${session.water}ml');
      }
      if (spec.number == 89 &&
          values['friend'] != null &&
          t.toLowerCase().contains('ann geogre')) {
        updates[label.id] = values['friend']!;
      }
      if (spec.number == 64 &&
          values['doctor'] != null &&
          t.startsWith('Dr.')) {
        updates[label.id] = values['doctor']!;
      }
      if (spec.number == 62 &&
          session.appointments.isNotEmpty &&
          t.startsWith('Dr.')) {
        final first = frame.labels.firstWhere(
          (item) => item.text.startsWith('Dr.'),
        );
        if (first.id == label.id) updates[label.id] = session.appointments.last;
      }
    }
    return updates;
  }

  @override
  Widget build(BuildContext context) {
    final controls = controlsFor(spec, frame);
    final replacements = _replacements(controls);
    final selection = session.selections[spec.key] ?? const <String>{};
    final highlights = controls
        .where((item) => selection.contains(item.label))
        .map((item) => item.bounds)
        .toSet();
    final claimed = controls.map((item) => item.labelId).toSet();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(1, 500).toDouble();
        final scale = width / frame.width;
        final contentHeight = frame.height * scale;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(
              key: PageStorageKey('${spec.key}/${session.dark}'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: SizedBox(
                width: width,
                height: contentHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: DesignPainter(
                            frame: frame,
                            images: images,
                            scale: scale,
                            replacements: replacements,
                            highlights: highlights,
                          ),
                        ),
                      ),
                    ),
                    for (final label in frame.labels)
                      if (!claimed.contains(label.id) &&
                          label.bounds.overlaps(
                            Offset.zero & Size(frame.width, frame.height),
                          ))
                        _positioned(
                          label.bounds,
                          scale,
                          Semantics(
                            label: replacements[label.id] ?? label.text,
                            container: true,
                          ),
                        ),
                    if (spec.key == '89' && session.messages.isNotEmpty)
                      _positioned(
                        Rect.fromLTWH(110, frame.height - 226, 232, 114),
                        scale,
                        _Messages(session.messages),
                      ),
                    for (final control in controls)
                      if (!control.field)
                        _positioned(
                          control.bounds,
                          scale,
                          _Button(control, onAction),
                        ),
                    for (final control in controls)
                      if (control.field)
                        _positioned(
                          control.bounds,
                          scale,
                          _Input(control, session, scale, onAction),
                        ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Positioned _positioned(Rect rect, double scale, Widget child) => Positioned(
    left: rect.left * scale,
    top: rect.top * scale,
    width: rect.width * scale,
    height: rect.height * scale,
    child: child,
  );
}

class _Button extends StatelessWidget {
  const _Button(this.control, this.onTap);

  final Control control;
  final ValueChanged<Control> onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: control.label,
    child: Tooltip(
      message: control.labelId == null ? control.label : '',
      excludeFromSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap(control);
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(control),
        ),
      ),
    ),
  );
}

class _Input extends StatelessWidget {
  const _Input(this.control, this.session, this.scale, this.onAction);

  final Control control;
  final Session session;
  final double scale;
  final ValueChanged<Control> onAction;

  @override
  Widget build(BuildContext context) {
    final field = control.value;
    final secret = field == 'password' || field == 'confirm';
    final keyboard = switch (field) {
      'email' => TextInputType.emailAddress,
      'code' || 'weight' || 'height' => TextInputType.number,
      'post' || 'review' || 'symptoms' => TextInputType.multiline,
      _ => TextInputType.text,
    };
    return Semantics(
      label: control.label,
      child: TextFormField(
        key: ValueKey(
          '${control.labelId ?? field}/${field == 'message'
              ? session.messages.length
              : field == 'code'
              ? (session.values['codeRevision'] ?? '')
              : ''}',
        ),
        initialValue: session.values[field],
        keyboardType: keyboard,
        scrollPadding: const EdgeInsets.all(48),
        textAlignVertical: TextAlignVertical.top,
        autocorrect: !secret,
        enableSuggestions: !secret,
        obscureText: secret,
        inputFormatters: field == 'code'
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ]
            : null,
        maxLines: keyboard == TextInputType.multiline ? 3 : 1,
        style: TextStyle(
          color: session.dark
              ? const Color(0xFFF6F4FF)
              : const Color(0xFF17132D),
          fontFamily: 'Roboto',
          fontSize: (field == 'code' ? 28 : 16) * scale,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.fromLTRB(2 * scale, 7 * scale, 4, 0),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        onChanged: (value) => session.setValue(field, value),
        onFieldSubmitted: (_) {
          if (field == 'message') {
            onAction(const Control('Send message', Rect.zero, '@send'));
          }
          if (field.endsWith('Search') || field == 'speciality') {
            onAction(Control(field, Rect.zero, '@search'));
          }
        },
      ),
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages(this.messages);

  final List<String> messages;

  @override
  Widget build(BuildContext context) => ListView.builder(
    reverse: true,
    padding: const EdgeInsets.all(4),
    itemCount: messages.length,
    itemBuilder: (context, index) => Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF6C5DD3),
        ),
        child: Text(
          messages[messages.length - 1 - index],
          style: const TextStyle(color: Colors.white),
        ),
      ),
    ),
  );
}
