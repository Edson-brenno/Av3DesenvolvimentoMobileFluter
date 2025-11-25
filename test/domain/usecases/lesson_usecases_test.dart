import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:av3_dev_mobile/domain/usecases/get_all_lessons_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/add_lesson_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/update_lesson_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/delete_lesson_usecase.dart';
import 'package:av3_dev_mobile/domain/repositories/lesson_repository.dart';
import 'package:av3_dev_mobile/data/models/lesson.dart';

class MockLessonRepository extends Mock implements LessonRepository {}

void main() {
  group('Lesson UseCases', () {
    late MockLessonRepository repo;

    setUp(() {
      repo = MockLessonRepository();
    });

    test('GetAllLessonsUseCase returns list from repo', () {
      final usecase = GetAllLessonsUseCase(repo);
      final list = [Lesson(title: 'L1', content: 'c')];
      when(() => repo.getAll()).thenReturn(list);

      final res = usecase.call();

      expect(res, equals(list));
      verify(() => repo.getAll()).called(1);
    });

    test('AddLessonUseCase calls repo.add', () async {
      final usecase = AddLessonUseCase(repo);
      final l = Lesson(title: 'L2');
      when(() => repo.add(l)).thenAnswer((_) async {});

      await usecase.call(l);

      verify(() => repo.add(l)).called(1);
    });

    test('UpdateLessonUseCase calls repo.update', () async {
      final usecase = UpdateLessonUseCase(repo);
      final l = Lesson(title: 'L3');
      when(() => repo.update(0, l)).thenAnswer((_) async {});

      await usecase.call(0, l);

      verify(() => repo.update(0, l)).called(1);
    });

    test('DeleteLessonUseCase calls repo.delete', () async {
      final usecase = DeleteLessonUseCase(repo);
      when(() => repo.delete(0)).thenAnswer((_) async {});

      await usecase.call(0);

      verify(() => repo.delete(0)).called(1);
    });
  });
}
