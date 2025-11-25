import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:av3_dev_mobile/domain/usecases/get_all_vocab_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/add_vocab_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/update_vocab_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/delete_vocab_usecase.dart';
import 'package:av3_dev_mobile/domain/repositories/vocab_repository.dart';
import 'package:av3_dev_mobile/data/models/vocab.dart';

class MockVocabRepository extends Mock implements VocabRepository {}

void main() {
  group('Vocab UseCases', () {
    late MockVocabRepository repo;

    setUp(() {
      repo = MockVocabRepository();
    });

    test('GetAllVocabUseCase returns list from repo', () {
      final usecase = GetAllVocabUseCase(repo);
      final list = [Vocab(word: 'hi', meaning: 'olá')];
      when(() => repo.getAll()).thenReturn(list);

      final res = usecase.call();

      expect(res, equals(list));
      verify(() => repo.getAll()).called(1);
    });

    test('AddVocabUseCase calls repo.add', () async {
      final usecase = AddVocabUseCase(repo);
      final v = Vocab(word: 'a', meaning: 'b');
      when(() => repo.add(v)).thenAnswer((_) async {});

      await usecase.call(v);

      verify(() => repo.add(v)).called(1);
    });

    test('UpdateVocabUseCase calls repo.update', () async {
      final usecase = UpdateVocabUseCase(repo);
      final v = Vocab(word: 'a', meaning: 'b');
      when(() => repo.update(0, v)).thenAnswer((_) async {});

      await usecase.call(0, v);

      verify(() => repo.update(0, v)).called(1);
    });

    test('DeleteVocabUseCase calls repo.delete', () async {
      final usecase = DeleteVocabUseCase(repo);
      when(() => repo.delete(0)).thenAnswer((_) async {});

      await usecase.call(0);

      verify(() => repo.delete(0)).called(1);
    });
  });
}
