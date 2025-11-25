import 'package:hive/hive.dart';
import '../../data/models/vocab.dart';
import '../../domain/repositories/vocab_repository.dart';

class VocabRepositoryImpl implements VocabRepository {
  final Box<Vocab> _box;
  VocabRepositoryImpl(this._box);

  @override
  List<Vocab> getAll() {
    return _box.values.toList();
  }

  @override
  Future<void> add(Vocab v) async {
    await _box.add(v);
  }

  @override
  Future<void> update(int index, Vocab v) async {
    final key = _box.keyAt(index);
    await _box.put(key, v);
  }

  @override
  Future<void> delete(int index) async {
    final key = _box.keyAt(index);
    await _box.delete(key);
  }
}
