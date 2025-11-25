import 'package:hive/hive.dart';

class Lesson extends HiveObject {
  String title;
  String content;
  int difficulty; // 1-5
  bool completed;

  Lesson({required this.title, this.content = '', this.difficulty = 1, this.completed = false});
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
    return Lesson(title: title, content: content, difficulty: difficulty, completed: completed);
  }

  @override
  void write(BinaryWriter writer, Lesson obj) {
    writer.writeString(obj.title);
    writer.writeString(obj.content);
    writer.writeInt(obj.difficulty);
    writer.writeBool(obj.completed);
  }
}
