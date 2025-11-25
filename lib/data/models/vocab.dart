import 'package:hive/hive.dart';

class Vocab extends HiveObject {
  String word;
  String meaning;
  String example;

  Vocab({required this.word, required this.meaning, this.example = ''});
}

class VocabAdapter extends TypeAdapter<Vocab> {
  @override
  final int typeId = 0;

  @override
  Vocab read(BinaryReader reader) {
    final word = reader.readString();
    final meaning = reader.readString();
    final example = reader.readString();
    return Vocab(word: word, meaning: meaning, example: example);
  }

  @override
  void write(BinaryWriter writer, Vocab obj) {
    writer.writeString(obj.word);
    writer.writeString(obj.meaning);
    writer.writeString(obj.example);
  }
}
