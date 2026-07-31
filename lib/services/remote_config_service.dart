import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_paths.dart';

/// Thin, general-purpose reader over the `constants/{docId}` collection —
/// Firestore-backed feature flags/config, not Firebase's actual Remote
/// Config product. Same cache-then-live-listen shape as
/// `CategoryCacheService`: the first read for a doc is a one-shot fetch,
/// and a background `snapshots()` listener keeps it fresh for later reads
/// without making the first call wait on a live listener.
///
/// The same `constants/{docId}` docs are also read directly (via the Admin
/// SDK) by Cloud Functions that need to gate server-side behavior on them —
/// see `submitQuizAttempt`'s `enforceAttemptLimits` flag for the first use.
class RemoteConfigService {
  RemoteConfigService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirestorePaths.instance;

  final FirebaseFirestore _firestore;

  final _cache = <String, Map<String, dynamic>>{};
  final _loading = <String, Future<Map<String, dynamic>>>{};
  final _subs = <String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>{};

  Future<bool> getBool(String docId, String field, {bool defaultValue = false}) async {
    final data = await _doc(docId);
    return data[field] as bool? ?? defaultValue;
  }

  Future<Map<String, dynamic>> _doc(String docId) {
    final cached = _cache[docId];
    if (cached != null) return Future.value(cached);
    return _loading.putIfAbsent(docId, () => _loadDoc(docId));
  }

  Future<Map<String, dynamic>> _loadDoc(String docId) async {
    final ref = _firestore.collection(FirestorePaths.constants).doc(docId);
    final snapshot = await ref.get();
    final data = snapshot.data() ?? const <String, dynamic>{};
    _cache[docId] = data;

    _subs.putIfAbsent(
      docId,
      () => ref.snapshots().listen((s) => _cache[docId] = s.data() ?? const <String, dynamic>{}),
    );

    return data;
  }
}
