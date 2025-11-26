import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lesson_provider.dart';
import '../../data/models/lesson.dart';

class LessonPlayer extends StatefulWidget {
  final Lesson lesson;
  final int index;
  const LessonPlayer({super.key, required this.lesson, required this.index});

  @override
  State<LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends State<LessonPlayer> {
  int _currentQuestion = 0;
  final TextEditingController _answerCtrl = TextEditingController();
  int _correct = 0;
  Future<void> _complete({bool viaQuestions = false}) async {
    final provider = Provider.of<LessonProvider>(context, listen: false);
    final updated = Lesson(
      title: widget.lesson.title,
      content: widget.lesson.content,
      difficulty: widget.lesson.difficulty,
      completed: true,
      questions: widget.lesson.questions,
    );
    await provider.update(widget.index, updated);
    if (!mounted) return;
    await _showResults();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _showResults() async {
    final total = widget.lesson.questions.length;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Resultados'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pontuação: $_correct / $total'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dificuldade: ${widget.lesson.difficulty}', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Expanded(child: SingleChildScrollView(child: Text(widget.lesson.content.isEmpty ? 'Sem conteúdo para esta aula.' : widget.lesson.content))),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: widget.lesson.completed ? null : () => _complete(),
                  icon: const Icon(Icons.check),
                  label: Text(widget.lesson.completed ? 'Concluído' : 'Marcar como Concluído'),
                ),
              ],
            )
            ,
            const SizedBox(height: 12),
            // Q&A flow
            if (widget.lesson.questions.isNotEmpty) ...[
              const Divider(),
              Text('Perguntas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(widget.lesson.questions[_currentQuestion].question),
              TextField(controller: _answerCtrl, decoration: const InputDecoration(labelText: 'Sua resposta')),
              const SizedBox(height: 8),
              Row(children: [
                ElevatedButton(
                  onPressed: () {
                    final correctAnswer = widget.lesson.questions[_currentQuestion].answer.trim().toLowerCase();
                    final given = _answerCtrl.text.trim().toLowerCase();
                    if (given == correctAnswer) _correct++;
                    _answerCtrl.clear();
                    if (_currentQuestion < widget.lesson.questions.length - 1) {
                      setState(() => _currentQuestion++);
                    } else {
                      // finished questions
                      _complete(viaQuestions: true);
                    }
                  },
                  child: const Text('Enviar Resposta'),),
                const SizedBox(width: 12),
                Text('Progresso: ${_currentQuestion + 1}/${widget.lesson.questions.length}'),
              ])
            ]
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }
}
