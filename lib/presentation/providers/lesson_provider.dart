import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../data/models/lesson.dart';

/// Provider that exposes lesson CRUD operations to the UI.
///
/// It coordinates `LessonRepositoryImpl` and usecases and keeps a local
/// cache (`_items`) to be consumed by widgets.
class LessonProvider extends ChangeNotifier {
  // Underlying Hive box containing Lesson objects
  final Box<Lesson> _box;
  // Box mapping item keys to owner email addresses. Structure:
  // { 'lessons': { '<key>': '<email>' }, 'vocab': { ... } }
  final Box _ownershipBox;

  List<Lesson> _items = [];
  List<dynamic> _itemKeys = [];
  bool _loading = true;

  /// Optional `getEmail` can be supplied to prefer `AuthProvider.userEmail`
  /// over reading Hive directly. If omitted, provider reads `auth_box`.
  LessonProvider(Box<Lesson> box, {String? Function()? getEmail})
      : _box = box,
        _ownershipBox = Hive.box('ownership_box'),
        _externalGetEmail = getEmail {
    _load();
  }

  String? Function()? _externalGetEmail;

  /// Allows updating the email getter (used by ProxyProviders wiring in `main.dart`).
  void setCurrentEmailGetter(String? Function()? getter) {
    _externalGetEmail = getter;
    _load();
  }

  List<Lesson> get items => _items;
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
    final Map<String, String>? lessonsOwners = (_ownershipBox.get('lessons') as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString()));

    final items = <Lesson>[];
    final keys = <dynamic>[];

    raw.forEach((k, v) {
      final keyStr = k.toString();
      var owner = lessonsOwners?[keyStr];
      if (owner == null && email != null) {
        // Migrate legacy/unowned item to current user
        final Map<String, String> newOwners = (lessonsOwners ?? {}).map((k, v) => MapEntry(k.toString(), v.toString()));
        newOwners[keyStr] = email;
        _ownershipBox.put('lessons', newOwners);
        owner = email;
      }
      // Only include items which belong to the current signed-in user
      if (owner != null) {
        if (email != null && owner == email) {
          items.add(v as Lesson);
          keys.add(k);
        }
      }
    });

    _items = items;
    _itemKeys = keys;
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Lesson lesson) async {
    final email = _currentEmail();
    if (email == null) throw Exception('Cannot add lesson: no signed-in user');
    final key = await _box.add(lesson);
    final Map<String, String> owners = (_ownershipBox.get('lessons') as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {};
    owners[key.toString()] = email;
    await _ownershipBox.put('lessons', owners);
    _load();
  }

  Future<void> update(int index, Lesson lesson) async {
    if (index < 0 || index >= _itemKeys.length) return;
    final key = _itemKeys[index];
    await _box.put(key, lesson);
    _load();
  }

  Future<void> delete(int index) async {
    if (index < 0 || index >= _itemKeys.length) return;
    final key = _itemKeys[index];
    await _box.delete(key);
    final owners = (_ownershipBox.get('lessons') as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {};
    owners.remove(key.toString());
    await _ownershipBox.put('lessons', owners);
    _load();
  }
}
