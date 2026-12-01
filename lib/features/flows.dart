import 'dart:ui';

import '../design/design_book.dart';

class Control {
  const Control(this.label, this.bounds, this.action, {this.labelId});

  final String label, action;
  final Rect bounds;
  final String? labelId;

  bool get field => action.startsWith('field:');
  String get value => action.substring(action.indexOf(':') + 1);
}

const _routes = <String, Map<String, String>>{
  '01': {'explore the app': '02', 'sign in': '17'},
  '02': {'next': '03'},
  '03': {'next': '04'},
  '04': {'next': '05'},
  '05': {
    'email': 'field:email',
    'full name': 'field:name',
    'password': 'field:password',
    'confirm password': 'field:confirm',
    'continue': '@register',
  },
  '06': {
    r'.*@.*': 'field:email',
    'emily cooper': 'field:name',
    'password': 'field:password',
    'confirm password': 'field:confirm',
    'continue': '@register',
  },
  '07': {'resend': '@resend', 'continue': '@verify', r'[0-9]': '@digit'},
  '08': {'male': '09', 'female': '10', 'continue': '11'},
  '09': {'male': '09', 'female': '10', 'continue': '11'},
  '10': {'male': '09', 'female': '10', 'continue': '11'},
  '11': {'lbs|kg': '@option', '80': 'field:weight', 'continue': '12'},
  '12': {'ft|cm': '@option', '182': 'field:height', 'continue': '13'},
  '13': {
    'sport|organic|coffee|runing|vegan|sleep|fruity|meditation|eat clean':
        '@multi',
    'continue': '14',
  },
  '14': {
    'being active|gain muscle|gain weight|lose weight': '@option',
    'continue': '15',
  },
  '15': {
    'extremely inactive|vigorously active|moderately active': '@option',
    'continue': '16',
  },
  '16': {
    'standard|low-carb|mediterranean diet|vegan diet': '@option',
    'continue': '19',
  },
  '17': {
    'email': 'field:email',
    'password': 'field:password',
    'forgot password.?': '18',
    'sign in': '@login',
  },
  '18': {'email': 'field:email', 'submit': '@reset'},
  '19': {'turn on notification': '@home'},
  '20': {
    'beauty|concerts|seminar|events': '69',
    'fitness|activities': '26',
    'classes': '28',
    'wellness': '21',
    'yoga for beginers|basic yoga poses': '21',
    'see all': '@homeMore',
  },
  '20-full': {
    'beauty|concerts|seminar|events': '69',
    'fitness|activities|exercise 1': '26',
    'classes': '28',
    'wellness': '21',
    'yoga for beginers|basic yoga poses': '21',
    'see all': '@homeMore',
  },
  '21': {
    'yoga for beginers': '23',
    'basic yoga poses|58 fun and easy.*|morning yoga.*': '23',
    'the philosophy behind.*': '68',
  },
  '22': {'warm up|drill|plank': '22-video'},
  '22-video': {
    'lock': '36',
    'next section': '23',
    'audio & subtitles': '@subtitles',
  },
  '23': {'section 1.*|section 2.*|section 3.*|step 3.*': '24'},
  '24': {'00 : 00': '25'},
  '25': {'00 : 30': '27'},
  '26': {'exercise.*': '22'},
  '27': {'yoga & meditation playlist': '23', 'step 3.*': '24'},
  '28': {
    'search something.*': 'field:studioSearch',
    'moon yoga|easy yoga|hero fitness|vital fitness': '29',
  },
  '29': {'book.*|reserve.*': '30', 'see all': '30'},
  '30': {
    'ellena mccabe|vanessa turner|naomi reader|nick dan|tommy pitts|view info and schedule':
        '31',
    'continue|next': '32',
  },
  '31': {r'\d{1,2}': '@option', 'next|continue|book.*': '32'},
  '32': {
    r'\d{1,2}:\d{2,3} [ap]m': '@option',
    'book.*|confirm.*|next|continue': '@bookClass',
  },
  '33': {'go to calendar': '37', 'homepage': '@home'},
  '34': {'write something': 'field:review', 'submit': '@review'},
  '35': {'register': '05'},
  '36': {'6 months|12 months': '@option', 'start .* plan': '@demoPlan'},
  '37': {
    'afternoon run|evening run': '92',
    'plank|boxing': '34',
    'november 2020': '@month',
  },
  '38': {
    'run': '39',
    'swim|ride': '@activity',
    'add': '26',
    'meal': '42',
    'doctor': '55',
    'news': '67',
    'challenge': '69',
    'water': '81',
    'sleep': '93',
    'weight': '91',
    'more': '@menu',
  },
  '39': {'time|distance': '@startRun'},
  '40': {'time|distance': '@toggleRun'},
  '41': {'allow location': '@startRun'},
  '42': {
    'search something.*': '46',
    'custom': '50',
    'breakfast|lunch|dinner': '48',
    'pancake|apple|milk|salad|avocado|eggs': '49',
  },
  '43': {'i am .*|i don.t.*': '@option', 'next': '44'},
  '44': {'never|often': '@option', 'next': '45'},
  '45': {'explore the meal': '42'},
  '46': {'egg.*|raw egg.*|english mufin.*': '@logFood'},
  '47': {'done': '42'},
  '48': {
    'breakfast|brunch|snack time|lunch|dinner': '49',
    'add collection': '@collection',
  },
  '49': {'add food to meal': '46', 'get insights': '51'},
  '50': {
    'add photos': '@photo',
    'name of meal': 'field:mealName',
    'add food to meal': '46',
    'salad, green|salmon': '51',
  },
  '51': {'get insights|nutrition information': '52', 'salad, green': '52'},
  '52': {'save': '@saveMeal'},
  '53': {'share': '54'},
  '54': {'add image': '@photo', 'share': '@publish'},
  '55': {
    'find a doctor or speciality': '56',
    'general physician|cough & fever': '57',
    'see all': '@doctorSeeAll',
    r'dr\..*': '64',
  },
  '56': {
    'search specialities': 'field:speciality',
    'general physician|cough & fever|cardiologist|child specialist|eye specialist|brain|debtal care|blood disorders':
        '57',
  },
  '57': {
    'search': '65',
    'book video consult|book appointment': '58',
    r'dr\..*': '@doctor',
  },
  '58': {
    r'\d{1,2}:\d{2} [ap]m': '@option',
    'next': '60',
    'november|october|december': '@month',
  },
  '60': {
    'pink|red|white|yellow|spotted|sore|pain|tickle|swollen|yes|no|intensive':
        '@multi',
    'write something': 'field:symptoms',
    'confirm booking': '@appointment',
  },
  '61': {'view my appointment': '62'},
  '62': {r'.*test|heart sugon|child special|cadiologist': '64'},
  '63': {'search': '65', 'book appointment': '58', r'dr\..*': '@doctor'},
  '64': {'book appointment': '58'},
  '65': {
    'search': 'field:doctorSearch',
    'alfredo lipshutz|ann saris|adison kenter|allison mango|adison torff':
        '@doctor',
  },
  '66': {
    'sport|organic|coffee|runing|vegan|sleep|fruity|meditation|eat clean':
        '@multi',
    'clear all': '@clear',
    'apply': '63',
  },
  '67': {'14 reasons.*|what makes workouts.*': '68'},
  '68': {'other articles for you|what makes workouts.*': '67'},
  '69': {
    'explore|upcomming challenges': '72',
    'future healthcare|digital health summit|hokam 2021': '76',
    'popular events': '70',
  },
  '69-discover': {
    'explore events & challenges|events & challenges near you': '71',
  },
  '70': {
    'explore|upcomming challenges': '72',
    'future healthcare|digital health summit|hokam 2021': '76',
    'explore events & challenges|events & challenges near you': '71',
  },
  '71': {
    'yoga|running|fitness|cycling|kickfit|barre|surfing|swimming|kichfit':
        '@multi',
  },
  '72': {'join now|weekend marathon': '74'},
  '73': {'apply': '72'},
  '74': {'join now|join our challenge': '75'},
  '75': {'homepage': '@home'},
  '76': {
    "event information|what's include\\?|about event": '@option',
    'buy ticket': '78',
  },
  '77': {'buy ticket': '78'},
  '78': {'choose|visa.*': '79', 'pay now': '@payment'},
  '79': {'next': '78', 'pay now': '@payment', 'sansa indira': '@option'},
  '81': {'daily steps': '94'},
  '82': {
    'settings': '@back',
    'water tracker|show water tips|export water intake to health': '@multi',
    'glass|bottle': '@option',
    '8 glasses': '@goal',
  },
  '83': {
    'accept the challenge.?|weekend marathon': '74',
    'emily cooper|nick dan': '88',
  },
  '84': {
    'accept the challenge.?|weekend marathon': '74',
    'emily cooper|nick dan': '88',
  },
  '85': {'weekly leader board': '91', 'sansa indira': '88'},
  '86': {'weekly steps': '94', 'accept the challenge.?|weekend marathon': '74'},
  '87': {'find friends': '88', 'invite friends': '@invite'},
  '88': {
    'invite friends': '@invite',
    'ann george|desirae dorwart|talan donin|marilyn workman|erin culhane|wilson saris|ahmad saris|randy korsgaard':
        '@friend',
  },
  '89': {'type a message': 'field:message'},
  '90': {'weekly leader board': '91'},
  '91': {'running': '92', 'swimming': '93', 'steps': '94', 'weight': '96'},
  '92': {
    'daily|weekly|monthly|yearly': '@option',
    'afternoon run|evening run|morning run': '40',
  },
  '93': {'running': '92', 'swimming|recycling': '94'},
  '94': {'daily steps': '93'},
  '95': {'add meal': '42'},
  '96': {'daily|weekly|monthly|yearly': '@option'},
  '97': {
    'premium make it easy.?': '36',
    'insights': '91',
    'see all': '@accountSeeAll',
    'calories': '95',
    'weight': '96',
    'apple watch|apple health|step iphone': '@connections',
  },
  '98': {
    'sansa indira|emily cooper': '88',
    'steps overview': '94',
    'nick dan': '74',
    'drink more': '81',
    'running overview': '92',
    'share': '53',
  },
};

const _navigation = {
  'home': '@home',
  'calendar': '37',
  'community': '84',
  'account': '97',
  'let’s training': '38',
  "let' s training": '38',
  "let's training": '38',
};

final _patterns = _routes.map(
  (page, entries) => MapEntry(
    page,
    entries.entries
        .map(
          (entry) => MapEntry(
            RegExp('^(?:${entry.key})\$', caseSensitive: false),
            entry.value,
          ),
        )
        .toList(),
  ),
);

List<Control> controlsFor(ScreenSpec spec, FrameDesign frame) {
  final page = spec.key;
  final controls = <Control>[];
  final patterns = _patterns[page] ?? const [];
  final screen = Rect.fromLTWH(0, 0, frame.width, frame.height);
  void add(String label, Rect rect, String action, {String? id}) {
    final bounds = rect.intersect(screen);
    if (!bounds.isEmpty) {
      controls.add(Control(label, bounds, action, labelId: id));
    }
  }

  for (final label in frame.labels) {
    final clean = label.text.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    final box = label.bounds;
    String? action;
    final nav =
        _navigation[clean] ??
        (clean.startsWith('let') && clean.endsWith('training') ? '38' : null);
    if (box.top > 700 && nav != null) {
      action = nav;
    } else {
      action = patterns.where((x) => x.key.hasMatch(clean)).firstOrNull?.value;
    }
    if (page == '07' && box.top < 500 && action == '@digit') continue;
    if ((page == '11' || page == '12') &&
        box.top > 400 &&
        action == '@option') {
      continue;
    }
    if (page == '46' && box.top < 180 && action == '@logFood') {
      action = 'field:foodSearch';
    }
    if (page == '89' && action == null && clean == 'shared a map') {
      action = '39';
    }
    if (action == null) continue;
    final isField = action.startsWith('field:');
    final matchingButton = frame.areas
        .where(
          (item) =>
              item.name.toLowerCase().contains('button') &&
              item.bounds.contains(box.center) &&
              item.bounds.height <= 76 &&
              item.bounds.width >= box.width &&
              item.bounds.height >= box.height,
        )
        .firstOrNull;
    final hit = isField
        ? Rect.fromLTWH(
            box.left - 2,
            box.top - 4,
            (frame.width - box.left - 47).clamp(62, 266).toDouble(),
            box.height.clamp(36, 68).toDouble(),
          )
        : nav != null && box.top > 700
        ? Rect.fromCenter(
            center: box.center - const Offset(0, 18),
            width: 70,
            height: 52,
          )
        : page == '38'
        ? Rect.fromLTWH(box.left - 16, box.top - 57, 70, 82)
        : matchingButton?.bounds ?? box.inflate(box.height < 28 ? 8 : 4);
    add(label.text.trim(), hit, action, id: label.id);
  }

  void spot(
    String label,
    double x,
    double y,
    double w,
    double h,
    String action,
  ) {
    add(label, Rect.fromLTWH(x, y, w, h), action);
  }

  final hasBack = frame.areas.any(
    (a) =>
        RegExp(
          r'arrow.left|chevron.left|back',
          caseSensitive: false,
        ).hasMatch(a.name) &&
        a.bounds.left < 72 &&
        a.bounds.top > 36 &&
        a.bounds.top < 108 &&
        a.bounds.width < 46 &&
        a.bounds.height < 55,
  );
  if (hasBack) {
    spot('Back', 10, 43, 51, 51, '@back');
  }

  switch (page) {
    case '01':
    case '20':
    case '20-full':
      final logo = frame.areas
          .where(
            (a) =>
                a.name.toLowerCase().contains('logo') &&
                a.bounds.width <= 76 &&
                a.bounds.width >= 34,
          )
          .firstOrNull;
      if (logo != null) {
        add('Moocare options', logo.bounds.inflate(6), '@settings');
      }
    case '07':
      spot('Verification code', 89, 269, 198, 54, 'field:code');
      spot('Delete digit', 281, 717, 52, 53, '@digitBack');
    case '19':
      spot('Continue to home', 144, 46, 90, 48, '@home');
    case '22-video':
      spot('Play or pause workout preview', 146, 335, 84, 84, '@workout');
    case '23':
      spot('Start the yoga section', 148, 333, 80, 80, '24');
    case '24':
      spot('Start timer', 149, 657, 78, 72, '25');
    case '25':
      spot('Pause timer', 149, 657, 78, 72, '24');
    case '29':
      spot('Book class', 24, frame.height - 110, 327, 62, '30');
    case '30':
    case '31':
      spot('Choose time', 308, 45, 57, 49, '32');
    case '37':
      add(
        'Change calendar date',
        const Rect.fromLTWH(24, 145, 327, 218),
        '@calendarDay',
      );
    case '38':
      spot('Close training menu', 147, 706, 80, 81, '@back');
    case '39':
      spot('Start run', 143, 673, 89, 89, '@startRun');
      spot('Location options', 307, 42, 59, 59, '41');
    case '40':
      spot('Pause or resume', 143, 673, 89, 89, '@toggleRun');
    case '42':
      spot('Meal preferences', 308, 48, 54, 45, '43');
      spot('Collections', 308, 103, 54, 44, '48');
    case '50':
      spot('Save meal details', 305, 42, 60, 55, '51');
    case '54':
      spot('Write a post', 24, 125, 327, 111, 'field:post');
    case '57':
    case '63':
    case '65':
      spot('Filter doctors', 304, 47, 56, 46, '66');
    case '69':
      spot('Discover events and challenges', 306, 48, 57, 48, '69-discover');
    case '71':
      spot('Save topics', 306, 45, 59, 54, '70');
    case '72':
      spot('Filter by date', 312, 49, 56, 51, '73');
    case '81':
      spot('Water settings', 307, 44, 60, 56, '82');
      spot('Log a glass of water', 142, frame.height - 205, 92, 70, '@water');
    case '83':
    case '84':
    case '85':
    case '86':
    case '90':
      spot('Friends and messages', 300, 44, 69, 59, '87');
      spot('Community feed options', 8, 92, 72, 53, '@community');
    case '89':
      spot('Send message', 315, frame.height - 96, 52, 55, '@send');
    case '97':
      spot('Settings', 310, 42, 58, 60, '@settings');
      spot('Notifications', 8, 42, 58, 60, '98');
  }
  return controls;
}
