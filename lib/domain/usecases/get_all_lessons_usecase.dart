import '../../data/models/lesson.dart';
import '../repositories/lesson_repository.dart';

class GetAllLessonsUseCase {
  final LessonRepository _repo;
  GetAllLessonsUseCase(this._repo);

  List<Lesson> call() => _repo.getAll();
}
