import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../data/models/vocab.dart';

class VocabProvider extends ChangeNotifier {
  final Box<Vocab> _box;
  final Box _ownershipBox;

  List<Vocab> _items = [];
  List<dynamic> _itemKeys = [];
  bool _loading = true;

  /// Optional `getEmail` can be supplied to prefer `AuthProvider.userEmail`
  /// over reading Hive directly. If omitted, provider reads `auth_box`.
  VocabProvider(Box<Vocab> box, {String? Function()? getEmail})
      : _box = box,
        _ownershipBox = Hive.box('ownership_box'),
        _externalGetEmail = getEmail {
    _load();
  }

  String? Function()? _externalGetEmail;

  void setCurrentEmailGetter(String? Function()? getter) {
    _externalGetEmail = getter;
    _load();
  }

  List<Vocab> get items => _items;
  bool get loading => _loading;

  String? _currentEmail() {
    if (_externalGetEmail != null) {
      final v = _externalGetEmail!();
      if (v != null) return v;
    }
    final auth = Hive.box('auth_box').get('current_user');
    if (auth is Map) return auth['email']?.toString();
    return null;
  }

  void _load() {
    final email = _currentEmail();
    final Map<dynamic, dynamic> raw = _box.toMap();
    final Map<String, String>? vocabOwners = (_ownershipBox.get('vocab') as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString()));

    final items = <Vocab>[];
    final keys = <dynamic>[];

    raw.forEach((k, v) {
      final keyStr = k.toString();
      var owner = vocabOwners?[keyStr];
      if (owner == null && email != null) {
        final Map<String, String> newOwners = (vocabOwners ?? {}).map((k, v) => MapEntry(k.toString(), v.toString()));
        newOwners[keyStr] = email;
        _ownershipBox.put('vocab', newOwners);
        owner = email;
      }
      if (owner != null) {
        if (email != null && owner == email) {
          items.add(v as Vocab);
          keys.add(k);
        }
      }
    });

    _items = items;
    _itemKeys = keys;
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Vocab v) async {
    final email = _currentEmail();
    if (email == null) throw Exception('Cannot add vocab: no signed-in user');
    final key = await _box.add(v);
    final Map<String, String> owners = (_ownershipBox.get('vocab') as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {};
    owners[key.toString()] = email;
    await _ownershipBox.put('vocab', owners);
    _load();
  }

  Future<void> update(int index, Vocab v) async {
    if (index < 0 || index >= _itemKeys.length) return;
    final key = _itemKeys[index];
    await _box.put(key, v);
    _load();
  }

  Future<void> delete(int index) async {
    if (index < 0 || index >= _itemKeys.length) return;
    final key = _itemKeys[index];
    await _box.delete(key);
    final owners = (_ownershipBox.get('vocab') as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {};
    owners.remove(key.toString());
    await _ownershipBox.put('vocab', owners);
    _load();
  }
}
