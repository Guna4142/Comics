class Actor {
  Actor(this.cast, this.label, this.mood);
  final String cast; // key in the built-in character list
  final String label; // name shown in the comic
  String mood;
}

class Line {
  Line(this.who, this.text);
  final String who;
  final String text;
}

class Panel {
  String place = 'home';
  final List<String> notes = [];
  final List<String> props = [];
  final List<Line> lines = [];
  final List<Actor> actors = [];
  String? screen;
  bool screenWrong = false;

  bool get isEmpty =>
      notes.isEmpty && props.isEmpty && lines.isEmpty && actors.isEmpty && screen == null;

  /// Rough height this panel needs, used to fit panels on pages.
  double get weight {
    var w = 2.2;
    for (final l in lines) {
      w += 0.6 + l.text.length / 45 * 0.4;
    }
    w += notes.length * 0.4;
    if (screen != null) w += 1.2;
    return w;
  }
}

class Scene {
  Scene(this.title);
  String title;
  final List<Panel> panels = [];
  String? end;
}

class ComicPage {
  ComicPage(this.title, this.panels, this.end);
  final String title;
  final List<Panel> panels;
  final String? end;
}

class Comic {
  String title = 'My story';
  final List<ComicPage> pages = [];
  final List<String> problems = [];
}
