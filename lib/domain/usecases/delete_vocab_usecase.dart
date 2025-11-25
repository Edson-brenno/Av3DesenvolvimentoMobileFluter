import '../repositories/vocab_repository.dart';

class DeleteVocabUseCase {
  final VocabRepository _repo;
  DeleteVocabUseCase(this._repo);

  Future<void> call(int index) async => _repo.delete(index);
}
