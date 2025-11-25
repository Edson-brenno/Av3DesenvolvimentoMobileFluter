import '../repositories/lesson_repository.dart';

class DeleteLessonUseCase {
  final LessonRepository _repo;
  DeleteLessonUseCase(this._repo);

  Future<void> call(int index) async => _repo.delete(index);
}
