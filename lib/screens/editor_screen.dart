import 'dart:convert';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import '../script/parser.dart';
import 'reader_screen.dart';

/// Paste or upload a script. Returns the script text when saved.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.initial});
  final String initial;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    try {
      final file = await openFile(acceptedTypeGroups: const [
        XTypeGroup(label: 'Text', extensions: ['txt'], mimeTypes: ['text/plain']),
      ]);
      if (file == null) return;
      final content = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      if (mounted) setState(() => _text.text = content);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not read that file. Use a .txt file.')));
      }
    }
  }

  void _help() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to write'),
        content: SingleChildScrollView(
          child: Text('TITLE: My story\nCAST: Priya = wife\nSCENE: Page name\nPANEL\n'
              'PRIYA (happy): Hello!\nSHOW: DAD (calm)\nNOTE: Door opens\nSCREEN: Question?\n'
              'SCREEN (wrong): Question?\nEND: Last message\n\n'
              'PLACE: ${places.join(', ')}\n\nPROP: ${propNames.join(', ')}\n\n'
              'Faces: ${moods.join(', ')}\n\nPeople: ${castNames.join(', ')}'),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comic = parseScript(_text.text);
    final ready = comic.pages.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Script'), actions: [
        IconButton(tooltip: 'How to write', icon: const Icon(Icons.help_outline), onPressed: _help),
        IconButton(tooltip: 'Upload .txt', icon: const Icon(Icons.upload_file), onPressed: _upload),
      ]),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Expanded(
              child: TextField(
                controller: _text,
                expands: true,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Paste your script here, or upload a .txt file',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (_text.text.trim().isNotEmpty && comic.problems.isNotEmpty)
              SizedBox(
                height: 90,
                child: ListView(children: [
                  for (final p in comic.problems)
                    Text(p, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ]),
              ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: ready
                      ? () => Navigator.push(
                          context, MaterialPageRoute(builder: (_) => ReaderScreen(comic: comic)))
                      : null,
                  child: const Text('Preview'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: ready ? () => Navigator.pop(context, _text.text) : null,
                  child: const Text('Save'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
