import 'package:flutter/material.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lessons = List.generate(
      8,
      (i) => {'title': 'Lesson ${i + 1}', 'desc': 'Short lesson description ${i + 1}.'},
    );

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: lessons.length,
      itemBuilder: (context, idx) {
        final l = lessons[idx];
        return Card(
          child: ListTile(
            title: Text(l['title']!),
            subtitle: Text(l['desc']!),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(l['title']!),
                  content: Text('Detail view for ${l['title']}'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
