import '../../data/models/vocab.dart';
import '../repositories/vocab_repository.dart';

class GetAllVocabUseCase {
  final VocabRepository _repo;
  GetAllVocabUseCase(this._repo);

  List<Vocab> call() => _repo.getAll();
}
