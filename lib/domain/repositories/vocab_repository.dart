import '../../data/models/vocab.dart';

abstract class VocabRepository {
  List<Vocab> getAll();
  Future<void> add(Vocab v);
  Future<void> update(int index, Vocab v);
  Future<void> delete(int index);
}
