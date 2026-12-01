import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'design/design_book.dart';
import 'design/design_page.dart';
import 'features/flows.dart';
import 'features/session.dart';

class MoocareApp extends StatelessWidget {
  const MoocareApp({
    super.key,
    required this.book,
    required this.session,
    this.onFrame,
    this.captureBoundary,
  });

  final DesignBook book;
  final Session session;
  final ValueChanged<String>? onFrame;
  final GlobalKey? captureBoundary;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final brightness = session.dark ? Brightness.dark : Brightness.light;
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Moocare',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C5DD3),
            brightness: brightness,
          ),
          scaffoldBackgroundColor: session.dark
              ? const Color(0xFF1A1728)
              : Colors.white,
          useMaterial3: true,
        ),
        home: _Screen(
          book: book,
          session: session,
          onFrame: onFrame,
          captureBoundary: captureBoundary,
        ),
      );
    },
  );
}

class _Screen extends StatefulWidget {
  const _Screen({
    required this.book,
    required this.session,
    this.onFrame,
    this.captureBoundary,
  });

  final DesignBook book;
  final Session session;
  final ValueChanged<String>? onFrame;
  final GlobalKey? captureBoundary;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  Session get session => widget.session;
  String? _loadedId;
  String? _reportedId;
  Future<(FrameDesign, Map<String, ui.Image>)>? _frame;

  Future<(FrameDesign, Map<String, ui.Image>)> _load(
    ScreenSpec spec,
    bool dark,
  ) async {
    final art = await widget.book.frame(spec, dark);
    return (art, await widget.book.images(art));
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _validEmail() =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
          .hasMatch(session.values['email']?.trim() ?? '');

  void _act(Control control) {
    final action = control.action;
    final label = control.label;
    final page = session.page;
    final values = session.values;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!action.startsWith('@')) {
      final root = {'37', '84', '97'};
      session.open(
        action,
        reset: root.contains(action) && control.bounds.top > 700,
      );
      return;
    }
    switch (action) {
      case '@back':
        session.back();
      case '@home':
        values.remove('password');
        values.remove('confirm');
        values.remove('code');
        session.open('20', reset: true);
      case '@settings':
        _settings();
      case '@menu':
        _choose('Activities', const {
          'Yoga & meditation': '21',
          'Book a class': '28',
          'Calendar': '37',
          'Meal diary': '42',
          'Find a doctor': '55',
          'Water tracker': '81',
          'Statistics': '91',
          'Notifications': '98',
        });
      case '@community':
        _choose('Community', const {
          'Challenge feed': '83',
          'Friends’ posts': '84',
          'Leaderboard': '85',
          'Weekly steps': '86',
          'Events & challenges': '90',
          'Friends and messages': '88',
        });
      case '@login':
        if (!_validEmail() || (values['password']?.length ?? 0) < 6) {
          _notice(
            'Enter a valid email and at least 6 characters for the demo password.',
          );
        } else {
          values.remove('password');
          session.open('20', reset: true);
        }
      case '@register':
        if (!_validEmail() ||
            (values['name']?.trim().isEmpty ?? true) ||
            (values['password']?.length ?? 0) < 6 ||
            values['password'] != values['confirm']) {
          _notice(
            'Enter your name, a valid email and matching passwords of at least 6 characters.',
          );
        } else {
          values.remove('password');
          values.remove('confirm');
          session.open('07');
          _notice('Use 1234 to verify your demo account.');
        }
      case '@verify':
        if (values['code'] != '1234') {
          _notice('Use the demo verification code 1234.');
        } else {
          values.remove('code');
          session.open('08');
        }
      case '@digit':
      case '@digitBack':
        final code = values['code'] ?? '';
        values['codeRevision'] =
            ((int.tryParse(values['codeRevision'] ?? '') ?? 0) + 1).toString();
        session.setValue(
          'code',
          action == '@digitBack'
              ? (code.isEmpty ? '' : code.substring(0, code.length - 1))
              : (code.length >= 6 ? code : '$code$label'),
        );
      case '@resend':
        _notice('Demo verification code: 1234');
      case '@reset':
        if (_validEmail()) {
          _notice('Demo reset request recorded.');
          session.back();
        } else {
          _notice('Enter a valid email address.');
        }
      case '@option':
      case '@multi':
        session.select(page, label, multiple: action == '@multi');
      case '@clear':
        session.selections[page]?.clear();
        session.setValue('filter', '');
      case '@homeMore':
        session.open(
          page == '20'
              ? '20-full'
              : control.bounds.top > 900
              ? '26'
              : '21',
        );
      case '@doctorSeeAll':
        session.open(control.bounds.top < 400 ? '62' : '63');
      case '@accountSeeAll':
        if (control.bounds.top < 490) {
          session.open('91');
        } else {
          _notice(
            'Apple Watch, Apple Health and step tracking are demo entries.',
          );
        }
      case '@doctor':
        values['doctor'] = label;
        session.open('64');
      case '@appointment':
        session.appointments.add(values['doctor'] ?? 'Dr. Desirae Dorwart');
        values.remove('symptoms');
        session.open('61');
      case '@bookClass':
        session.open('33');
      case '@search':
        if (control.label == 'doctorSearch' || control.label == 'speciality') {
          session.open('57');
        } else if (control.label == 'foodSearch') {
          final food = values['foodSearch']?.trim();
          if (food != null && food.isNotEmpty) {
            session.foods.add(food);
            session.open('47');
          }
        } else {
          _notice('Choose a studio from the results.');
        }
      case '@logFood':
        session.foods.add(label);
        session.open('47');
      case '@saveMeal':
        if (values['mealName']?.trim().isNotEmpty == true) {
          session.foods.add(values['mealName']!.trim());
        }
        session.open('53');
      case '@publish':
        values.remove('post');
        session.open('83');
        _notice('Post shared in this demo session.');
      case '@photo':
        _notice('The meal uses the built-in sample photo.');
      case '@collection':
        _choose('Meal collections', const {
          'Create a meal': '50',
          'Browse meal diary': '42',
        });
      case '@payment':
        _confirmTicket();
      case '@startRun':
        session.startRun();
      case '@toggleRun':
        final wasRunning = session.running;
        session.toggleRun();
        if (wasRunning) _pausedRun();
      case '@workout':
        session.toggleWorkout();
        _notice(
          session.workoutPlaying
              ? 'Workout preview playing'
              : 'Workout preview paused',
        );
      case '@subtitles':
        _notice('Workout preview uses the sample captions.');
      case '@activity':
        session.open('93');
      case '@month':
      case '@calendarDay':
        _pickDate();
      case '@water':
        session.addWater();
        _notice('${session.water} ml logged today');
      case '@goal':
        _choose('Water goal', const {'View today’s intake': '81'});
      case '@review':
        values.remove('review');
        _notice('Your demo review was submitted.');
        session.open('37');
      case '@friend':
        values['friend'] = label;
        session.open('89');
      case '@send':
        session.sendMessage();
      case '@invite':
        session.open('88');
        _notice('Choose a friend to open a demo conversation.');
      case '@demoPlan':
        _notice('Premium plans are shown for this demo.');
      case '@connections':
        _notice('Connected services are shown for this demo.');
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(session.values['date'] ?? '') ?? now,
      firstDate: DateTime(now.year - 7),
      lastDate: DateTime(now.year + 3),
    );
    if (date != null && mounted) {
      session.setValue('date', date.toIso8601String());
      _notice('Selected ${date.month}/${date.day}/${date.year}');
    }
  }

  void _choose(String title, Map<String, String> items) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            for (final item in items.entries)
              ListTile(
                title: Text(item.key),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  session.open(item.value);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pausedRun() async {
    final finish = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Run paused')),
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: const Text('Resume'),
              onTap: () => Navigator.pop(sheet, false),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Finish run'),
              onTap: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      ),
    );
    if (!mounted || session.page != '40' || finish == null) return;
    if (finish) {
      session.finishRun();
    } else {
      session.toggleRun();
    }
  }

  Future<void> _confirmTicket() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm demo ticket'),
        content: const Text('Reserve the sample ticket in this demo session.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) session.open('80');
  }

  void _settings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Moocare settings')),
            SwitchListTile(
              title: const Text('Dark mode'),
              value: session.dark,
              onChanged: (value) {
                Navigator.pop(sheet);
                session.setDark(value);
              },
            ),
            ListTile(
              leading: const Icon(Icons.view_list_outlined),
              title: const Text('Screen index'),
              subtitle: const Text('Browse every screen in the Pixso file'),
              onTap: () {
                Navigator.pop(sheet);
                _showIndex();
              },
            ),
            if (session.page != '01') ...[
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notifications'),
                onTap: () {
                  Navigator.pop(sheet);
                  session.open('98');
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign out'),
                onTap: () {
                  Navigator.pop(sheet);
                  session.signOut();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showIndex() {
    final groups = <String, List<ScreenSpec>>{};
    for (final spec in widget.book.screens) {
      groups.putIfAbsent(spec.group, () => []).add(spec);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Screen index')),
          body: ListView(
            children: [
              for (final group in groups.entries)
                ExpansionTile(
                  title: Text(group.key),
                  children: [
                    for (final spec in group.value)
                      ListTile(
                        title: Text(spec.name),
                        subtitle: Text(spec.key),
                        onTap: () {
                          Navigator.pop(context);
                          session.open(spec.key);
                        },
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.book[session.page];
    final id = spec.idFor(session.dark);
    if (_loadedId != id) {
      _loadedId = id;
      _frame = _load(spec, session.dark);
    }
    return PopScope(
      canPop:
          !session.canGoBack && (session.page == '01' || session.page == '20'),
      onPopInvokedWithResult: (popped, _) {
        if (!popped) session.back();
      },
      child: Scaffold(
        body: FutureBuilder(
          key: ValueKey(id),
          future: _frame,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Could not load ${spec.name}.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }
            final data = snapshot.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (widget.onFrame != null && _reportedId != id) {
              _reportedId = id;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) widget.onFrame!(id);
              });
            }
            final page = DesignPage(
              key: ValueKey(id),
              frame: data.$1,
              spec: spec,
              session: session,
              images: data.$2,
              onAction: _act,
            );
            if (widget.captureBoundary == null) return page;
            return Center(
              child: OverflowBox(
                minWidth: 375,
                maxWidth: 375,
                minHeight: 812,
                maxHeight: 812,
                child: RepaintBoundary(
                  key: widget.captureBoundary,
                  child: page,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
