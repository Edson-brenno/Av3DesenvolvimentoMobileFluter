import '../../data/models/vocab.dart';
import '../repositories/vocab_repository.dart';

class UpdateVocabUseCase {
  final VocabRepository _repo;
  UpdateVocabUseCase(this._repo);

  Future<void> call(int index, Vocab v) async => _repo.update(index, v);
}
