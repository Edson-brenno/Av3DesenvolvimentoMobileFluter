import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/vocab.dart';

class VocabScreen extends StatefulWidget {
  const VocabScreen({super.key});

  @override
  State<VocabScreen> createState() => _VocabScreenState();
}

class _VocabScreenState extends State<VocabScreen> {
  late Box<Vocab> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<Vocab>('vocab_box');
  }

  Future<void> _addVocab() async {
    final wordCtrl = TextEditingController();
    final meaningCtrl = TextEditingController();
    final exampleCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Vocabulary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: wordCtrl, decoration: const InputDecoration(labelText: 'Word')),
            TextField(controller: meaningCtrl, decoration: const InputDecoration(labelText: 'Meaning')),
            TextField(controller: exampleCtrl, decoration: const InputDecoration(labelText: 'Example')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () {
                final v = Vocab(word: wordCtrl.text.trim(), meaning: meaningCtrl.text.trim(), example: exampleCtrl.text.trim());
                box.add(v);
                Navigator.pop(context);
              },
              child: const Text('Add'))
        ],
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Vocab> b, _) {
          if (b.isEmpty) {
            return const Center(child: Text('No vocabulary yet. Add some.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: b.length,
            itemBuilder: (context, idx) {
              final v = b.getAt(idx)!;
              return Card(
                child: ListTile(
                  title: Text(v.word),
                  subtitle: Text(v.meaning),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final w = TextEditingController(text: v.word);
                          final m = TextEditingController(text: v.meaning);
                          final e = TextEditingController(text: v.example);
                          await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                    title: const Text('Edit'),
                                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                                      TextField(controller: w, decoration: const InputDecoration(labelText: 'Word')),
                                      TextField(controller: m, decoration: const InputDecoration(labelText: 'Meaning')),
                                      TextField(controller: e, decoration: const InputDecoration(labelText: 'Example')),
                                    ]),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                      ElevatedButton(
                                          onPressed: () {
                                            v.word = w.text.trim();
                                            v.meaning = m.text.trim();
                                            v.example = e.text.trim();
                                            v.save();
                                            Navigator.pop(context);
                                          },
                                          child: const Text('Save'))
                                    ],
                                  ));
                        }),
                    IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          v.delete();
                        })
                  ]),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: _addVocab, child: const Icon(Icons.add)),
    );
  }
}
