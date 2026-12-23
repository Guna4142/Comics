import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../script/model.dart';
import '../widgets/comic_page_view.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.comic});
  final Comic comic;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _controller = PageController();
  late final _keys = List.generate(widget.comic.pages.length, (_) => GlobalKey());
  int _index = 0;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Turns to each page, takes a 1080 x 1920 picture of it, then shares.
  Future<void> _share({required bool all}) async {
    setState(() => _busy = true);
    final start = _index;
    try {
      final folder = await getTemporaryDirectory();
      final files = <XFile>[];
      final wanted = all ? List.generate(_keys.length, (i) => i) : [start];
      for (final i in wanted) {
        _controller.jumpToPage(i);
        await WidgetsBinding.instance.endOfFrame;
        await Future<void>.delayed(const Duration(milliseconds: 120));
        if (!mounted) return;
        final boundary = _keys[i].currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        final file = File('${folder.path}/comic_page_${i + 1}.png');
        await file.writeAsBytes(data!.buffer.asUint8List());
        files.add(XFile(file.path, mimeType: 'image/png'));
      }
      await SharePlus.instance.share(ShareParams(files: files, text: widget.comic.title));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Sharing did not work. Please try again.')));
      }
    } finally {
      if (mounted) {
        _controller.jumpToPage(start);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.comic.pages;
    return Scaffold(
      appBar: AppBar(title: Text(widget.comic.title), actions: [
        PopupMenuButton<bool>(
          icon: const Icon(Icons.share),
          enabled: !_busy,
          onSelected: (all) => _share(all: all),
          itemBuilder: (_) => const [
            PopupMenuItem(value: false, child: Text('Share this page')),
            PopupMenuItem(value: true, child: Text('Share all pages')),
          ],
        ),
      ]),
      body: SafeArea(
        child: Column(children: [
          if (_busy) const LinearProgressIndicator(),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => Center(
                child: FittedBox(
                  child: RepaintBoundary(
                    key: _keys[i],
                    child: ComicPageView(page: pages[i], number: i + 1, total: pages.length),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text('Swipe to turn the page  ·  ${_index + 1} / ${pages.length}'),
          ),
        ]),
      ),
    );
  }
}
