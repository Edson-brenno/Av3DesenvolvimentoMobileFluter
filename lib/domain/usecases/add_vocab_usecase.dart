import '../../data/models/vocab.dart';
import '../repositories/vocab_repository.dart';

class AddVocabUseCase {
  final VocabRepository _repo;
  AddVocabUseCase(this._repo);

  Future<void> call(Vocab v) async => _repo.add(v);
}
