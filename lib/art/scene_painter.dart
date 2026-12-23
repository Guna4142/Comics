import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../script/model.dart';

const ink = Color(0xFF2B1D16);

class Look {
  const Look(this.shirt, {this.skin = const Color(0xFFD89A6A), this.hair = 'short',
      this.hairColor = ink, this.glasses = false, this.moustache = false,
      this.tie = false, this.size = 1.0, this.wide = false});
  final Color shirt;
  final Color skin;
  final String hair; // short, long, bun, bald
  final Color hairColor;
  final bool glasses, moustache, tie, wide;
  final double size;
}

const _grey = Color(0xFFB9B4B0);

const looks = <String, Look>{
  'husband': Look(Color(0xFF3D7FD6), tie: true),
  'wife': Look(Color(0xFFB5478A), skin: Color(0xFFE0A878), hair: 'long'),
  'boy': Look(Color(0xFFF29B30), size: 0.78),
  'girl': Look(Color(0xFFE5533D), hair: 'long', size: 0.78),
  'friend': Look(Color(0xFF2FA6A0), size: 0.8),
  'mom': Look(Color(0xFF8E5BB5), hair: 'bun'),
  'dad': Look(Color(0xFF5C6B7A), moustache: true),
  'grandma': Look(Color(0xFF7A9E4B), hair: 'bun', hairColor: _grey, glasses: true, size: 0.92),
  'grandpa': Look(Color(0xFF9C7A55), hair: 'bald', hairColor: _grey, glasses: true, moustache: true),
  'aunty': Look(Color(0xFFD1496B), hair: 'bun', glasses: true),
  'ravi uncle': Look(Color(0xFF3D7FD6), moustache: true),
  'kumar uncle': Look(Color(0xFF3F9B5B), glasses: true, wide: true, size: 0.92),
  'teacher': Look(Color(0xFF47508F), hair: 'long', glasses: true),
};

Color placeColor(String place) => switch (place) {
      'kitchen' => const Color(0xFFFFEBD6),
      'bedroom' => const Color(0xFFEDE4F7),
      'office' => const Color(0xFFE3ECF2),
      'school' => const Color(0xFFFFF3C4),
      'park' => const Color(0xFFDDF3D6),
      'street' => const Color(0xFFDCEBFA),
      _ => const Color(0xFFFFF6DC),
    };

/// Draws the characters and objects of one panel. Units: 210 high.
class ScenePainter extends CustomPainter {
  ScenePainter(this.panel);
  final Panel panel;

  late Canvas _c;

  void _shape(Path path, Color fill) {
    _c.drawPath(path, Paint()..color = fill);
    _c.drawPath(path, _stroke(ink, 3));
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _box(double x, double y, double w, double h, double r, Color fill) => _shape(
      Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r))), fill);

  void _oval(double x, double y, double rx, double ry, Color fill) => _shape(
      Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2)), fill);

  void _line(double x1, double y1, double x2, double y2, [Color color = ink, double width = 3]) =>
      _c.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke(color, width));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _c = canvas;
    final count = math.max(panel.actors.length, 1);
    final scale = math.min(size.height / 210, size.width / math.max(count * 115, 240));
    final width = size.width / scale;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, size.height - 210 * scale);
    canvas.scale(scale);

    final props = panel.props;
    if (props.contains('door')) {
      _box(14, 20, 80, 200, 2, const Color(0xFFC98F5A));
      _oval(80, 125, 5, 5, const Color(0xFFFFD45C));
    }
    if (props.contains('tree') || panel.place == 'park') {
      _box(width - 45, 120, 16, 100, 2, const Color(0xFFA86B3C));
      _oval(width - 37, 95, 38, 45, const Color(0xFF6FBF5E));
    }

    final slot = width / count;
    for (var i = 0; i < panel.actors.length; i++) {
      _person(panel.actors[i], slot * (i + 0.5));
    }

    final hasTable = props.contains('table') || props.contains('covered plate') || props.contains('food');
    if (hasTable) {
      final x = panel.actors.length > 1 ? width / 2 : width / 2 + 10;
      _box(x - 75, 168, 150, 16, 6, const Color(0xFFA86B3C));
      _box(x - 60, 184, 12, 40, 1, const Color(0xFFA86B3C));
      _box(x + 48, 184, 12, 40, 1, const Color(0xFFA86B3C));
      if (props.contains('covered plate')) {
        _shape(Path()..moveTo(x - 30, 168)..quadraticBezierTo(x, 116, x + 30, 168)..close(), const Color(0xFFC9D1D8));
        _oval(x, 138, 6, 6, const Color(0xFFC9D1D8));
      } else if (props.contains('food')) {
        _oval(x, 165, 36, 8, Colors.white);
        _shape(Path()..moveTo(x - 22, 162)..quadraticBezierTo(x, 132, x + 22, 162)..close(), const Color(0xFFF2A93B));
      }
    }
    if (props.contains('bag')) {
      _box(width - 70, 176, 56, 32, 6, const Color(0xFF6B5A46));
      _c.drawArc(Rect.fromLTWH(width - 54, 164, 24, 24), math.pi, math.pi, false, _stroke(ink, 3));
    }
    if (props.contains('glass')) {
      _box(width - 40, 140, 20, 34, 3, const Color(0xFFBFE6FA));
    }
    if (props.contains('gift')) {
      _box(20, 172, 40, 36, 3, const Color(0xFFE5533D));
      _line(40, 172, 40, 208, const Color(0xFFFFD45C), 6);
    }
    if (props.contains('ball')) {
      _oval(40, 194, 14, 14, const Color(0xFFF29B30));
    }
    if (props.contains('phone')) {
      final x = panel.actors.isEmpty ? width / 2 : slot * 0.5 + 40;
      _box(x, 58, 22, 42, 6, const Color(0xFF46506B));
      for (final r in [22.0, 36.0]) {
        _c.drawArc(Rect.fromCircle(center: Offset(x + 12, 78), radius: r), -0.6, 1.2, false,
            _stroke(const Color(0xFFC8402F), 4));
      }
    }
    canvas.restore();
  }

  void _person(Actor actor, double x) {
    final look = looks[actor.cast] ?? looks['friend']!;
    _c.save();
    // feet stay on the floor (y = 210) whatever the size
    _c.translate(x, 210 - 150 * look.size);
    _c.scale(look.size);

    if (look.hair == 'long') {
      _shape(
          Path()
            ..moveTo(-44, 8)
            ..cubicTo(-49, -68, 49, -68, 44, 8)
            ..lineTo(55, 78)
            ..lineTo(-55, 78)
            ..close(),
          look.hairColor);
    }
    if (look.hair == 'bun') _oval(0, -44, 20, 17, look.hairColor);
    _box(-20, 118, 16, 34, 2, const Color(0xFF46506B));
    _box(4, 118, 16, 34, 2, const Color(0xFF46506B));
    if (look.wide) {
      _oval(0, 86, 52, 46, look.shirt);
    } else {
      _box(-35, 38, 70, 90, 18, look.shirt);
    }
    if (look.tie) {
      _shape(Path()..moveTo(0, 42)..lineTo(-9, 60)..lineTo(0, 106)..lineTo(9, 60)..close(), const Color(0xFFC8402F));
    }
    _oval(0, 0, 42, 42, look.skin);
    if (look.hair == 'bald') {
      _oval(-40, -4, 7, 12, look.hairColor);
      _oval(40, -4, 7, 12, look.hairColor);
    } else {
      _shape(
          Path()
            ..moveTo(-42, -2)
            ..cubicTo(-46, -58, 46, -58, 42, -2)
            ..quadraticBezierTo(24, -28, 0, -23)
            ..quadraticBezierTo(-24, -28, -42, -2)
            ..close(),
          look.hairColor);
    }
    _face(actor.mood, look);
    _c.restore();
  }

  void _face(String mood, Look look) {
    if (mood == 'shock' || mood == 'panic') {
      for (final x in [-14.0, 14.0]) {
        _oval(x, 0, 10, 10, Colors.white);
        _oval(x, 0, 2, 2, ink);
      }
    } else if (mood == 'calm' || mood == 'laughing') {
      _line(-20, 0, -8, 0);
      _line(8, 0, 20, 0);
    } else {
      _oval(-14, 0, 3, 3, ink);
      _oval(14, 0, 3, 3, ink);
    }
    if (mood == 'angry') {
      _line(-23, -15, -7, -8);
      _line(23, -15, 7, -8);
    }
    if (mood == 'sad' || mood == 'crying') {
      _line(-22, -9, -8, -15);
      _line(22, -9, 8, -15);
    }
    if (look.glasses) {
      _c.drawCircle(const Offset(-14, 0), 12, _stroke(ink, 2.5));
      _c.drawCircle(const Offset(14, 0), 12, _stroke(ink, 2.5));
      _line(-2, 0, 2, 0);
    }
    if (look.moustache) {
      _shape(Path()..moveTo(0, 12)..quadraticBezierTo(-14, 8, -22, 20)..quadraticBezierTo(-8, 22, 0, 16)
        ..quadraticBezierTo(8, 22, 22, 20)..quadraticBezierTo(14, 8, 0, 12)..close(), look.hairColor);
    }
    final mouth = Path();
    switch (mood) {
      case 'shout' || 'laughing':
        _oval(0, 25, 15, 11, const Color(0xFF7A2B22));
      case 'shock':
        _oval(0, 26, 8, 10, const Color(0xFF7A2B22));
      case 'sad' || 'crying' || 'tired' || 'angry':
        mouth..moveTo(-12, 29)..quadraticBezierTo(0, 19, 12, 29);
      case 'panic':
        mouth..moveTo(-16, 27)..lineTo(-8, 21)..lineTo(0, 29)..lineTo(8, 21)..lineTo(16, 27);
      case 'happy':
        mouth..moveTo(-13, 22)..quadraticBezierTo(0, 36, 13, 22);
      case 'smirk':
        mouth..moveTo(-12, 26)..quadraticBezierTo(4, 33, 16, 19);
      default:
        mouth..moveTo(-10, 25)..lineTo(10, 25);
    }
    _c.drawPath(mouth, _stroke(ink, 3));
    const water = Color(0xFF4FA8E0);
    if (mood == 'panic' || mood == 'shock') {
      _oval(46, -10, 5, 9, water);
    }
    if (mood == 'crying') {
      _oval(-18, 16, 4, 8, water);
      _oval(18, 16, 4, 8, water);
    }
  }

  @override
  bool shouldRepaint(ScenePainter oldDelegate) => oldDelegate.panel != panel;
}
