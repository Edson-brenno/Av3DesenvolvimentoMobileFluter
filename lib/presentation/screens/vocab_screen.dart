import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/vocab.dart';
import '../providers/vocab_provider.dart';

class VocabScreen extends StatelessWidget {
  const VocabScreen({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final wordCtrl = TextEditingController();
    final meaningCtrl = TextEditingController();
    final exampleCtrl = TextEditingController();
    final provider = Provider.of<VocabProvider>(context, listen: false);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Adicionar Vocabulário'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: wordCtrl, decoration: const InputDecoration(labelText: 'Palavra')),
            TextField(controller: meaningCtrl, decoration: const InputDecoration(labelText: 'Significado')),
            TextField(controller: exampleCtrl, decoration: const InputDecoration(labelText: 'Exemplo')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () {
                final v = Vocab(word: wordCtrl.text.trim(), meaning: meaningCtrl.text.trim(), example: exampleCtrl.text.trim());
                provider.add(v);
                Navigator.pop(context);
              },
              child: const Text('Add'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VocabProvider>(context);
    if (provider.loading) return const Center(child: CircularProgressIndicator());

    if (provider.items.isEmpty) {
      return Scaffold(
        body: const Center(child: Text('Nenhum vocabulário ainda. Adicione alguns.')),
        floatingActionButton: FloatingActionButton(onPressed: () => _showAddDialog(context), child: const Icon(Icons.add)),
      );
    }

    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: provider.items.length,
        itemBuilder: (context, idx) {
          final v = provider.items[idx];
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
                                title: const Text('Editar Vocabulário'),
                                content: Column(mainAxisSize: MainAxisSize.min, children: [
                                  TextField(controller: w, decoration: const InputDecoration(labelText: 'Palavra')),
                                  TextField(controller: m, decoration: const InputDecoration(labelText: 'Significado')),
                                  TextField(controller: e, decoration: const InputDecoration(labelText: 'Exemplo')),
                                ]),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                                  ElevatedButton(
                                      onPressed: () {
                                        final nv = Vocab(word: w.text.trim(), meaning: m.text.trim(), example: e.text.trim());
                                        provider.update(idx, nv);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Salvar'))
                                ],
                              ));
                    }),
                IconButton(icon: const Icon(Icons.delete), onPressed: () => provider.delete(idx))
              ]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showAddDialog(context), child: const Icon(Icons.add)),
    );
  }
}
