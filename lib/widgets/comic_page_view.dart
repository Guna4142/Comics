import 'package:flutter/material.dart';
import '../art/scene_painter.dart';
import '../script/model.dart';

/// One page at a fixed 360 x 640 size, so screen and shared image match.
class ComicPageView extends StatelessWidget {
  const ComicPageView({super.key, required this.page, required this.number, required this.total});
  final ComicPage page;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Container(
        width: 360,
        height: 640,
        color: const Color(0xFFFFFAF0),
        padding: const EdgeInsets.all(10),
        child: DefaultTextStyle(
          style: const TextStyle(color: ink, fontSize: 14, height: 1.25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(
                  child: Text(page.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Text('$number / $total', style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
              for (final panel in page.panels) ...[
                const SizedBox(height: 8),
                Expanded(flex: (panel.weight * 10).round(), child: _PanelView(panel)),
              ],
              if (page.end != null) ...[
                if (page.panels.isEmpty) const Spacer(),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(10)),
                  child: Text(page.end!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (page.panels.isEmpty) const Spacer(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PanelView extends StatelessWidget {
  const _PanelView(this.panel);
  final Panel panel;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: placeColor(panel.place),
        borderRadius: BorderRadius.circular(12),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: ink, width: 3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final width = box.maxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Words shrink to fit instead of overflowing.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.7),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: SizedBox(width: width, child: _words()),
              ),
            ),
            Expanded(child: CustomPaint(painter: ScenePainter(panel), size: Size.infinite)),
          ],
        );
      }),
    );
  }

  Widget _words() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final note in panel.notes)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xFFFFD45C), border: Border.all(color: ink, width: 1.5)),
              child: Text(note, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          if (panel.screen != null) Center(child: _screen()),
          for (var i = 0; i < panel.lines.length; i++)
            Align(
              alignment: _isRight(panel.lines[i]) ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 280),
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: ink, width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${panel.lines[i].who}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: panel.lines[i].text),
                ])),
              ),
            ),
        ],
      ),
    );
  }

  /// The bubble sits on the same side as its speaker.
  bool _isRight(Line line) {
    final i = panel.actors.indexWhere((a) => a.label == line.who);
    return i > 0 && i >= panel.actors.length / 2;
  }

  Widget _screen() {
    final wrong = panel.screenWrong;
    return Container(
      width: 250,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF8FF),
        border: Border.all(color: ink, width: 4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(panel.screen!),
          if (wrong)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(4),
              color: const Color(0xFFFFDAD6),
              child: const Text('Not quite — try again',
                  style: TextStyle(color: Color(0xFF410002), fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
