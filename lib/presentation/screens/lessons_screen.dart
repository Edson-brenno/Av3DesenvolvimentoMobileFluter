import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lesson_provider.dart';
import '../../data/models/lesson.dart';
import 'lesson_player.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final difficulty = ValueNotifier<int>(1);
    final provider = Provider.of<LessonProvider>(context, listen: false);
    final questions = <Question>[];

    Future<void> addQuestionDialog() async {
      final qCtrl = TextEditingController();
      final aCtrl = TextEditingController();
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Adicionar Pergunta'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: qCtrl, decoration: const InputDecoration(labelText: 'Pergunta')),
              TextField(controller: aCtrl, decoration: const InputDecoration(labelText: 'Resposta')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
                onPressed: () {
                  final q = qCtrl.text.trim();
                  final a = aCtrl.text.trim();
                  if (q.isNotEmpty && a.isNotEmpty) {
                    questions.add(Question(question: q, answer: a));
                  }
                  Navigator.pop(context);
                },
                child: const Text('Adicionar'))
          ],
        ),
      );
    }

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        title: const Text('Adicionar Aula'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título')),
            TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: 'Conteúdo')),
            Row(children: [
              const Text('Dificuldade:'),
              const SizedBox(width: 8),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: difficulty,
                  builder: (context, v, _) => Slider(value: v.toDouble(), min: 1, max: 5, divisions: 4, onChanged: (d) => difficulty.value = d.toInt()),
                ),
              )
            ]),
            const SizedBox(height: 8),
            Row(children: [
              ElevatedButton.icon(onPressed: () async { await addQuestionDialog(); setState(() {}); }, icon: const Icon(Icons.add), label: const Text('Adicionar Pergunta')),
              const SizedBox(width: 8),
              Text('Perguntas: ${questions.length}'),
            ]),
            if (questions.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: questions
                        .asMap()
                        .entries
                        .map((e) => ListTile(
                              title: Text(e.value.question),
                              subtitle: Text(e.value.answer),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  questions.removeAt(e.key);
                                  setState(() {});
                                },
                              ),
                            ))
                        .toList(),
                  ),
                ),
              )
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () {
                final lesson = Lesson(title: titleCtrl.text.trim(), content: contentCtrl.text.trim(), difficulty: difficulty.value, questions: questions);
                provider.add(lesson);
                Navigator.pop(context);
              },
              child: const Text('Adicionar'))
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LessonProvider>(context);
    if (provider.loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      body: provider.items.isEmpty
          ? const Center(child: Text('Nenhuma aula ainda. Adicione algumas.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.items.length,
              itemBuilder: (context, idx) {
                final l = provider.items[idx];
                return Card(
                  child: ListTile(
                    title: Text(l.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.content.isEmpty ? 'Sem detalhes' : l.content),
                        // lastDurationSeconds intentionally not shown in UI anymore
                      ],
                    ),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      // Show completed badge
                      if (l.completed) const Padding(padding: EdgeInsets.only(right:8.0), child: Icon(Icons.check_circle, color: Colors.green)),
                      // Play button to execute lesson (visible and accessible)
                      IconButton(
                        icon: const Icon(Icons.play_arrow),
                        tooltip: 'Executar aula',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => LessonPlayer(lesson: l, index: idx)),
                          );
                        },
                      ),
                      IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            final titleCtrl = TextEditingController(text: l.title);
                            final contentCtrl = TextEditingController(text: l.content);
                            final diff = ValueNotifier<int>(l.difficulty);
                            // capture questions so the save closure can access edits
                            final editQuestions = List<Question>.from(l.questions);

                            Future<void> addQ() async {
                              final qCtrl = TextEditingController();
                              final aCtrl = TextEditingController();
                              await showDialog(
                                context: context,
                                    builder: (_) => AlertDialog(
                                    title: const Text('Adicionar Pergunta'),
                                    content: SingleChildScrollView(
                                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                                        TextField(controller: qCtrl, decoration: const InputDecoration(labelText: 'Pergunta')),
                                        TextField(controller: aCtrl, decoration: const InputDecoration(labelText: 'Resposta')),
                                      ]),
                                    ),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                                      ElevatedButton(
                                          onPressed: () {
                                            final q = qCtrl.text.trim();
                                            final a = aCtrl.text.trim();
                                            if (q.isNotEmpty && a.isNotEmpty) {
                                              editQuestions.add(Question(question: q, answer: a));
                                            }
                                            Navigator.pop(context);
                                          },
                                          child: const Text('Adicionar'))
                                    ],
                                  ),
                              );
                            }

                            await showDialog(
                              context: context,
                              builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
                                title: const Text('Editar Aula'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título')),
                                    TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: 'Conteúdo')),
                                    Row(children: [
                                      const Text('Dificuldade:'),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ValueListenableBuilder<int>(
                                          valueListenable: diff,
                                          builder: (context, v, _) => Slider(value: v.toDouble(), min: 1, max: 5, divisions: 4, onChanged: (d) => diff.value = d.toInt()),
                                        ),
                                      )
                                    ]),
                                    const SizedBox(height: 8),
                                    Row(children: [
                                      ElevatedButton.icon(onPressed: () async { await addQ(); setState(() {}); }, icon: const Icon(Icons.add), label: const Text('Adicionar Pergunta')),
                                      const SizedBox(width: 8),
                                      Text('Perguntas: ${editQuestions.length}'),
                                    ]),
                                    if (editQuestions.isNotEmpty)
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxHeight: 160),
                                        child: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: editQuestions
                                                .asMap()
                                                .entries
                                                .map((e) => ListTile(
                                                      title: Text(e.value.question),
                                                      subtitle: Text(e.value.answer),
                                                      trailing: IconButton(
                                                        icon: const Icon(Icons.delete),
                                                        onPressed: () {
                                                          editQuestions.removeAt(e.key);
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ))
                                                .toList(),
                                          ),
                                        ),
                                      )
                                  ],
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                                  ElevatedButton(
                                      onPressed: () {
                                        final updated = Lesson(
                                          title: titleCtrl.text.trim(),
                                          content: contentCtrl.text.trim(),
                                          difficulty: diff.value,
                                          completed: l.completed,
                                          questions: editQuestions,
                                        );
                                        provider.update(idx, updated);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Salvar'))
                                ],
                              )),
                            );
                          }),
                      IconButton(icon: const Icon(Icons.delete), onPressed: () => provider.delete(idx))
                    ]),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(l.title),
                          content: Text(l.content.isEmpty ? 'Sem detalhes' : l.content),
                          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))],
                        ),
                      );
                    },
                    // Long press to execute / play the lesson
                    onLongPress: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LessonPlayer(lesson: l, index: idx)),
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
