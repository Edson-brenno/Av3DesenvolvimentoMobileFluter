import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lesson_provider.dart';
import '../../data/models/lesson.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final difficulty = ValueNotifier<int>(1);
    final provider = Provider.of<LessonProvider>(context, listen: false);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Lesson'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: 'Content')),
            Row(children: [
              const Text('Difficulty:'),
              const SizedBox(width: 8),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: difficulty,
                  builder: (context, v, _) => Slider(value: v.toDouble(), min: 1, max: 5, divisions: 4, onChanged: (d) => difficulty.value = d.toInt()),
                ),
              )
            ])
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () {
                final lesson = Lesson(title: titleCtrl.text.trim(), content: contentCtrl.text.trim(), difficulty: difficulty.value);
                provider.add(lesson);
                Navigator.pop(context);
              },
              child: const Text('Add'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LessonProvider>(context);
    if (provider.loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      body: provider.items.isEmpty
          ? const Center(child: Text('No lessons yet. Add some.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.items.length,
              itemBuilder: (context, idx) {
                final l = provider.items[idx];
                return Card(
                  child: ListTile(
                    title: Text(l.title),
                    subtitle: Text(l.content),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            final titleCtrl = TextEditingController(text: l.title);
                            final contentCtrl = TextEditingController(text: l.content);
                            final diff = ValueNotifier<int>(l.difficulty);
                            await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Edit Lesson'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                                    TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: 'Content')),
                                    Row(children: [
                                      const Text('Difficulty:'),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ValueListenableBuilder<int>(
                                          valueListenable: diff,
                                          builder: (context, v, _) => Slider(value: v.toDouble(), min: 1, max: 5, divisions: 4, onChanged: (d) => diff.value = d.toInt()),
                                        ),
                                      )
                                    ])
                                  ],
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                  ElevatedButton(
                                      onPressed: () {
                                        final updated = Lesson(title: titleCtrl.text.trim(), content: contentCtrl.text.trim(), difficulty: diff.value, completed: l.completed);
                                        provider.update(idx, updated);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Save'))
                                ],
                              ),
                            );
                          }),
                      IconButton(icon: const Icon(Icons.delete), onPressed: () => provider.delete(idx))
                    ]),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(l.title),
                          content: Text(l.content.isEmpty ? 'No details' : l.content),
                          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showAddDialog(context), child: const Icon(Icons.add)),
    );
  }
}
