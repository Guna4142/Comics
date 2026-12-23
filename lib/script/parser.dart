import 'model.dart';

const castNames = [
  'husband', 'wife', 'boy', 'girl', 'friend', 'mom', 'dad', 'grandma',
  'grandpa', 'aunty', 'ravi uncle', 'kumar uncle', 'teacher',
];

const places = ['home', 'kitchen', 'bedroom', 'office', 'school', 'park', 'street'];

const propNames = ['table', 'covered plate', 'food', 'phone', 'bag', 'door', 'glass', 'gift', 'ball', 'tree'];

const moods = ['normal', 'happy', 'sad', 'tired', 'shock', 'panic', 'angry', 'smirk', 'shout', 'calm', 'crying', 'laughing'];

const _moodWords = {
  'exhausted': 'tired', 'smirking': 'smirk', 'shocked': 'shock', 'surprised': 'shock',
  'scared': 'panic', 'nervous': 'panic', 'shouting': 'shout', 'loud': 'shout',
  'deadpan': 'calm', 'smiling': 'happy', 'laugh': 'laughing', 'cry': 'crying',
};

const _maxPageWeight = 12.0;

Comic parseScript(String source) {
  final comic = Comic();
  final alias = <String, String>{}; // written name -> cast key
  final shownName = <String, String>{};
  final scenes = <Scene>[];
  var place = 'home';
  Panel? panel;

  Scene scene() {
    if (scenes.isEmpty) scenes.add(Scene(''));
    return scenes.last;
  }

  Panel current() {
    if (panel == null) {
      panel = Panel()..place = place;
      scene().panels.add(panel!);
    }
    return panel!;
  }

  Actor? actor(String written, String? moodText, int lineNo) {
    final key = written.trim().toLowerCase();
    final cast = alias[key] ?? (castNames.contains(key) ? key : null);
    if (cast == null) {
      comic.problems.add('Line $lineNo: I cannot draw "$written". Add "CAST: $written = friend" at the top.');
      return null;
    }
    var mood = 'normal';
    final m = moodText?.trim().toLowerCase();
    if (m != null && m.isNotEmpty) {
      final found = _moodWords[m] ?? m;
      if (moods.contains(found)) {
        mood = found;
      } else {
        comic.problems.add('Line $lineNo: unknown face "$moodText". A normal face is used.');
      }
    }
    final label = shownName[key] ?? _titleCase(key);
    return Actor(cast, label, mood);
  }

  void place_(Actor a) {
    var p = current();
    final i = p.actors.indexWhere((x) => x.label == a.label);
    if (i >= 0) {
      p.actors[i].mood = a.mood;
    } else {
      if (p.actors.length >= 3) {
        panel = null;
        p = current();
      }
      p.actors.add(a);
    }
  }

  final command = RegExp(r'^([^():]+?)\s*(?:\(([^)]*)\))?\s*:\s*(.*)$');
  final rows = source.split('\n');
  for (var i = 0; i < rows.length; i++) {
    final row = rows[i].trim();
    final n = i + 1;
    if (row.isEmpty) continue;
    if (row.toUpperCase() == 'PANEL') {
      panel = null;
      continue;
    }
    final match = command.firstMatch(row);
    if (match == null) {
      comic.problems.add('Line $n: not understood. Write it as NAME: words.');
      continue;
    }
    final head = match.group(1)!.trim();
    final option = match.group(2);
    final value = match.group(3)!.trim();
    switch (head.toUpperCase()) {
      case 'TITLE':
        if (value.isNotEmpty) comic.title = value;
      case 'CAST':
        final parts = value.split('=');
        final cast = parts.length == 2 ? parts[1].trim().toLowerCase() : '';
        if (castNames.contains(cast)) {
          final name = parts[0].trim();
          alias[name.toLowerCase()] = cast;
          shownName[name.toLowerCase()] = name;
        } else {
          comic.problems.add('Line $n: write it as CAST: Priya = wife');
        }
      case 'SCENE':
        scenes.add(Scene(value));
        panel = null;
        place = 'home';
      case 'PLACE':
        final v = value.toLowerCase();
        if (places.contains(v)) {
          place = v;
          panel?.place = v;
        } else {
          comic.problems.add('Line $n: unknown place "$value".');
        }
      case 'PROP':
        for (final raw in value.split(',')) {
          final v = raw.trim().toLowerCase();
          if (v.isEmpty) continue;
          if (propNames.contains(v)) {
            current().props.add(v);
          } else {
            comic.problems.add('Line $n: unknown object "$v".');
          }
        }
      case 'NOTE':
        current().notes.add(value);
      case 'SCREEN':
        if (current().screen != null) panel = null;
        current().screen = value;
        current().screenWrong = option?.trim().toLowerCase() == 'wrong';
      case 'SHOW':
        final m = RegExp(r'^(.*?)\s*(?:\(([^)]*)\))?$').firstMatch(value)!;
        final a = actor(m.group(1)!, m.group(2), n);
        if (a != null) place_(a);
      case 'END':
        scene().end = value;
      default:
        if (value.isEmpty) {
          comic.problems.add('Line $n: there are no words after "$head:".');
          continue;
        }
        if (current().lines.length >= 2) panel = null;
        final a = actor(head, option, n);
        if (a != null) place_(a);
        current().lines.add(Line(a?.label ?? head, value));
    }
  }

  // One scene starts a new page; long scenes continue on the next page.
  for (final s in scenes) {
    var group = <Panel>[];
    var total = 0.0;
    for (final p in s.panels.where((p) => !p.isEmpty)) {
      if (group.isNotEmpty && (total + p.weight > _maxPageWeight || group.length >= 3)) {
        comic.pages.add(ComicPage(s.title, group, null));
        group = <Panel>[];
        total = 0;
      }
      group.add(p);
      total += p.weight;
    }
    if (group.isNotEmpty || s.end != null) {
      comic.pages.add(ComicPage(s.title, group, s.end));
    }
  }
  return comic;
}

String _titleCase(String s) => s
    .split(' ')
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1))
    .join(' ');
