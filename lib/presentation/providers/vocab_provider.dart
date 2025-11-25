import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../data/models/vocab.dart';
import '../../data/repositories/vocab_repository_impl.dart';
import '../../domain/usecases/get_all_vocab_usecase.dart';
import '../../domain/usecases/add_vocab_usecase.dart';
import '../../domain/usecases/update_vocab_usecase.dart';
import '../../domain/usecases/delete_vocab_usecase.dart';

/// Provider that exposes vocabulary CRUD operations to the UI.
///
/// Internally it uses `VocabRepositoryImpl` and a set of usecases so the
/// presentation layer remains thin and focused on state management.
class VocabProvider extends ChangeNotifier {
  late final VocabRepositoryImpl _repo;
  late final GetAllVocabUseCase _getAll;
  late final AddVocabUseCase _add;
  late final UpdateVocabUseCase _update;
  late final DeleteVocabUseCase _delete;

  List<Vocab> _items = [];
  bool _loading = true;

  VocabProvider(Box<Vocab> box) {
    _repo = VocabRepositoryImpl(box);
    _getAll = GetAllVocabUseCase(_repo);
    _add = AddVocabUseCase(_repo);
    _update = UpdateVocabUseCase(_repo);
    _delete = DeleteVocabUseCase(_repo);
    _load();
  }

  List<Vocab> get items => _items;
  bool get loading => _loading;

  void _load() {
    _items = _getAll.call();
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Vocab v) async {
    await _add.call(v);
    _load();
  }

  Future<void> update(int index, Vocab v) async {
    await _update.call(index, v);
    _load();
  }

  Future<void> delete(int index) async {
    await _delete.call(index);
    _load();
  }
}
