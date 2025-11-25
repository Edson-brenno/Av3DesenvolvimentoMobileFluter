import '../../data/models/lesson.dart';

abstract class LessonRepository {
  List<Lesson> getAll();
  Future<void> add(Lesson lesson);
  Future<void> update(int index, Lesson lesson);
  Future<void> delete(int index);
}
