import '../../data/models/lesson.dart';
import '../repositories/lesson_repository.dart';

class AddLessonUseCase {
  final LessonRepository _repo;
  AddLessonUseCase(this._repo);

  Future<void> call(Lesson lesson) async => _repo.add(lesson);
}
