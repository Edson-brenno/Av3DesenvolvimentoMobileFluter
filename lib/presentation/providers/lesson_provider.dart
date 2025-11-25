import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../data/models/lesson.dart';
import '../../data/repositories/lesson_repository_impl.dart';
import '../../domain/usecases/get_all_lessons_usecase.dart';
import '../../domain/usecases/add_lesson_usecase.dart';
import '../../domain/usecases/update_lesson_usecase.dart';
import '../../domain/usecases/delete_lesson_usecase.dart';

/// Provider that exposes lesson CRUD operations to the UI.
///
/// It coordinates `LessonRepositoryImpl` and usecases and keeps a local
/// cache (`_items`) to be consumed by widgets.
class LessonProvider extends ChangeNotifier {
  late final LessonRepositoryImpl _repo;
  late final GetAllLessonsUseCase _getAll;
  late final AddLessonUseCase _add;
  late final UpdateLessonUseCase _update;
  late final DeleteLessonUseCase _delete;

  List<Lesson> _items = [];
  bool _loading = true;

  LessonProvider(Box<Lesson> box) {
    _repo = LessonRepositoryImpl(box);
    _getAll = GetAllLessonsUseCase(_repo);
    _add = AddLessonUseCase(_repo);
    _update = UpdateLessonUseCase(_repo);
    _delete = DeleteLessonUseCase(_repo);
    _load();
  }

  List<Lesson> get items => _items;
  bool get loading => _loading;

  void _load() {
    _items = _getAll.call();
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Lesson lesson) async {
    await _add.call(lesson);
    _load();
  }

  Future<void> update(int index, Lesson lesson) async {
    await _update.call(index, lesson);
    _load();
  }

  Future<void> delete(int index) async {
    await _delete.call(index);
    _load();
  }
}
