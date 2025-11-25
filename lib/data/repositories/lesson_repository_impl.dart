import 'package:hive/hive.dart';
import '../../data/models/lesson.dart';
import '../../domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  final Box<Lesson> _box;
  LessonRepositoryImpl(this._box);

  @override
  List<Lesson> getAll() => _box.values.toList();

  @override
  Future<void> add(Lesson lesson) async {
    await _box.add(lesson);
  }

  @override
  Future<void> update(int index, Lesson lesson) async {
    final key = _box.keyAt(index);
    await _box.put(key, lesson);
  }

  @override
  Future<void> delete(int index) async {
    final key = _box.keyAt(index);
    await _box.delete(key);
  }
}
