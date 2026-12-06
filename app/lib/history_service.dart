import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'local_auth_service.dart';

/// One analyzed SMS together with the output of both algorithms.
class HistoryEntry {
  const HistoryEntry({
    required this.text,
    required this.analyzedAt,
    required this.naiveBayesLabel,
    required this.naiveBayesScore,
    required this.logisticLabel,
    required this.logisticScore,
  });

  final String text;
  final DateTime analyzedAt;
  final String naiveBayesLabel;
  final double naiveBayesScore;
  final String logisticLabel;
  final double logisticScore;

  bool get agree => naiveBayesLabel == logisticLabel;

  Map<String, dynamic> toJson() => {
    'text': text,
    'analyzedAt': analyzedAt.toIso8601String(),
    'nbLabel': naiveBayesLabel,
    'nbScore': naiveBayesScore,
    'lrLabel': logisticLabel,
    'lrScore': logisticScore,
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    text: json['text'] as String,
    analyzedAt: DateTime.parse(json['analyzedAt'] as String),
    naiveBayesLabel: json['nbLabel'] as String,
    naiveBayesScore: (json['nbScore'] as num).toDouble(),
    logisticLabel: json['lrLabel'] as String,
    logisticScore: (json['lrScore'] as num).toDouble(),
  );
}

class _SecureHistoryStore implements AuthValueStore {
  const _SecureHistoryStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Stores the analysis history encrypted on the device, separately per user.
/// SMS text is never sent to the backend.
class HistoryService {
  HistoryService({AuthValueStore? store})
    : _store = store ?? const _SecureHistoryStore(FlutterSecureStorage());

  static const maxEntries = 100;

  final AuthValueStore _store;

  String _key(String userId) => 'saring_history_${userId.toLowerCase()}';

  Future<List<HistoryEntry>> load(String userId) async {
    try {
      final raw = await _store.read(_key(userId));
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => HistoryEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupt or unreadable history should not block the app.
      return [];
    }
  }

  Future<List<HistoryEntry>> add(String userId, HistoryEntry entry) async {
    final entries = [entry, ...await load(userId)];
    if (entries.length > maxEntries) {
      entries.removeRange(maxEntries, entries.length);
    }
    await _save(userId, entries);
    return entries;
  }

  Future<List<HistoryEntry>> remove(String userId, HistoryEntry entry) async {
    final entries = await load(userId)
      ..removeWhere(
        (item) =>
            item.analyzedAt == entry.analyzedAt && item.text == entry.text,
      );
    await _save(userId, entries);
    return entries;
  }

  Future<void> clear(String userId) => _store.delete(_key(userId));

  Future<void> _save(String userId, List<HistoryEntry> entries) => _store.write(
    _key(userId),
    jsonEncode(entries.map((entry) => entry.toJson()).toList()),
  );
}
