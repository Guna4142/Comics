import 'package:flutter/material.dart';
import '../script/parser.dart';
import '../storage.dart';
import 'editor_screen.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String>? _scripts;

  @override
  void initState() {
    super.initState();
    StoryStore.load().then((s) {
      if (mounted) setState(() => _scripts = List.of(s));
    });
  }

  Future<void> _edit(int? index) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(initial: index == null ? '' : _scripts![index])),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _scripts!.insert(0, result);
      } else {
        _scripts![index] = result;
      }
    });
    await StoryStore.save(_scripts!);
  }

  Future<void> _delete(int index) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this story?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _scripts!.removeAt(index));
    await StoryStore.save(_scripts!);
  }

  @override
  Widget build(BuildContext context) {
    final scripts = _scripts;
    return Scaffold(
      appBar: AppBar(title: const Text('My stories')),
      floatingActionButton: scripts == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add),
              label: const Text('Add script'),
            ),
      body: scripts == null
          ? const Center(child: CircularProgressIndicator())
          : scripts.isEmpty
              ? const Center(child: Text('No stories yet. Tap Add script.'))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: scripts.length,
                  itemBuilder: (context, i) {
                    final comic = parseScript(scripts[i]);
                    return Card(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: ListTile(
                        title: Text(comic.title),
                        subtitle: Text('${comic.pages.length} pages'),
                        onTap: comic.pages.isEmpty
                            ? () => _edit(i)
                            : () => Navigator.push(
                                context, MaterialPageRoute(builder: (_) => ReaderScreen(comic: comic))),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit), onPressed: () => _edit(i)),
                          IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete), onPressed: () => _delete(i)),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}
