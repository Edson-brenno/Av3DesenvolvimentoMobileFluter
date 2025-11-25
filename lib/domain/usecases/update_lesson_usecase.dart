import '../../data/models/lesson.dart';
import '../repositories/lesson_repository.dart';

class UpdateLessonUseCase {
  final LessonRepository _repo;
  UpdateLessonUseCase(this._repo);

  Future<void> call(int index, Lesson lesson) async => _repo.update(index, lesson);
}
