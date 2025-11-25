import 'package:hive/hive.dart';

class Question {
  final String question;
  final String answer;

  Question({required this.question, required this.answer});
}

class Lesson extends HiveObject {
  String title;
  String content;
  int difficulty; // 1-5
  bool completed;
  List<Question> questions;

  Lesson({
    required this.title,
    this.content = '',
    this.difficulty = 1,
    this.completed = false,
    List<Question>? questions,
  }) : questions = questions ?? const [];
}

class LessonAdapter extends TypeAdapter<Lesson> {
  @override
  final int typeId = 1;

  @override
  Lesson read(BinaryReader reader) {
    final title = reader.readString();
    final content = reader.readString();
    final difficulty = reader.readInt();
    final completed = reader.readBool();

    final questions = <Question>[];
    try {
      final hasLast = reader.readBool();
      if (hasLast) {
        // consume but ignore the int value
        try {
          reader.readInt();
        } catch (_) {
          // ignore
        }
      }
      final qCount = reader.readInt();
      for (var i = 0; i < qCount; i++) {
        final q = reader.readString();
        final a = reader.readString();
        questions.add(Question(question: q, answer: a));
      }
    } catch (e) {
      // Not enough bytes (old format) — keep defaults.
    }

    return Lesson(
      title: title,
      content: content,
      difficulty: difficulty,
      completed: completed,
      questions: questions,
    );
  }

  @override
  void write(BinaryWriter writer, Lesson obj) {
    writer.writeString(obj.title);
    writer.writeString(obj.content);
    writer.writeInt(obj.difficulty);
    writer.writeBool(obj.completed);
    // write questions
    writer.writeInt(obj.questions.length);
    for (final q in obj.questions) {
      writer.writeString(q.question);
      writer.writeString(q.answer);
    }
  }
}
