import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/error_reporter.dart';
import '../../../services/firestore_paths.dart';
import '../domain/entities/category.dart';

/// In-memory cache over the categories/subcategories/seedQuestions taxonomy.
/// This data is admin-seeded and changes rarely, so each collection is
/// fetched at most once per app session: the first call does a plain
/// one-shot read and every later call is served straight from memory. A
/// live `snapshots()` listener is also started in the background so that if
/// the taxonomy is edited in Firestore later, the cache picks up the change
/// for the *next* call — without making the first, user-facing load wait on
/// a live listener (which can hang if the client never gets a
/// server-confirmed snapshot, e.g. flaky simulator networking).
class CategoryCacheService {
  CategoryCacheService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirestorePaths.instance;

  final FirebaseFirestore _firestore;

  List<Category>? _categories;
  Future<List<Category>>? _categoriesLoading;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _categoriesSub;

  final _subcategories = <String, List<Subcategory>>{};
  final _subcategoriesLoading = <String, Future<List<Subcategory>>>{};
  final _subcategoriesSubs =
      <String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>{};

  final _seedQuestionDocs = <String, List<Map<String, dynamic>>>{};
  final _seedQuestionsLoading = <String, Future<List<Map<String, dynamic>>>>{};
  final _seedQuestionsSubs =
      <String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>{};

  /// Firestore can deliver one final `permission-denied` event to a live
  /// listener right after sign-out (auth clears before this singleton's
  /// listeners are torn down). That case is expected and silent; anything
  /// else still gets reported. Same convention as `remote_config_service`
  /// and `premium_repository_impl.watchStatus`.
  void _handleWatchError(Object error, StackTrace stackTrace, String context) {
    final signedOutPermissionError =
        FirebaseAuth.instance.currentUser == null &&
        error is FirebaseException &&
        error.code == 'permission-denied';
    if (!signedOutPermissionError) {
      ErrorReporter.capture(error, stackTrace, context: context);
    }
  }

  Future<List<Category>> categories() {
    final cached = _categories;
    if (cached != null) return Future.value(cached);
    return _categoriesLoading ??= _loadCategories();
  }

  Future<List<Category>> _loadCategories() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.categories)
        .get();
    final categories = _withGeneralFirst(snapshot.docs.map(_categoryFromDoc));
    _categories = categories;
    // debugPrint(
    //   '[CategoryCache] categories: ${categories.length} doc(s) -> ${categories.map((c) => c.id).toList()}',
    // );

    _categoriesSub ??= _firestore
        .collection(FirestorePaths.categories)
        .snapshots()
        .listen(
          (s) {
            _categories = _withGeneralFirst(s.docs.map(_categoryFromDoc));
            // debugPrint(
            //   '[CategoryCache] categories updated: ${_categories!.length} doc(s) -> ${_categories!.map((c) => c.id).toList()}',
            // );
          },
          onError: (Object e, StackTrace st) =>
              _handleWatchError(e, st, 'watch-categories'),
        );

    return categories;
  }

  /// "General" is the always-covered default category (see
  /// `QuizBuilderBloc._onStarted`, which auto-picks it for the first
  /// interest+question slot) — surfacing it first in the category dropdown
  /// too, rather than wherever it happens to fall in Firestore's returned
  /// order, makes that the same category the picker already lands on.
  static List<Category> _withGeneralFirst(Iterable<Category> categories) {
    final general = categories.where((c) => c.id == 'general');
    final rest = categories.where((c) => c.id != 'general');
    return [...general, ...rest];
  }

  Future<List<Subcategory>> subcategories(String categoryId) {
    final cached = _subcategories[categoryId];
    if (cached != null) return Future.value(cached);
    return _subcategoriesLoading.putIfAbsent(
      categoryId,
      () => _loadSubcategories(categoryId),
    );
  }

  Future<List<Subcategory>> _loadSubcategories(String categoryId) async {
    final collection = _firestore
        .collection(FirestorePaths.categories)
        .doc(categoryId)
        .collection('subcategories');
    final snapshot = await collection.get();
    final subcategories = snapshot.docs.map(_subcategoryFromDoc).toList();
    _subcategories[categoryId] = subcategories;
    // debugPrint(
    //   '[CategoryCache] subcategories/$categoryId: ${subcategories.length} doc(s) -> '
    //   '${subcategories.map((s) => s.id).toList()}',
    // );

    _subcategoriesSubs.putIfAbsent(
      categoryId,
      () => collection.snapshots().listen(
        (s) {
          final subs = s.docs.map(_subcategoryFromDoc).toList();
          _subcategories[categoryId] = subs;
          // debugPrint(
          //   '[CategoryCache] subcategories/$categoryId updated: ${subs.length} doc(s) -> ${subs.map((s) => s.id).toList()}',
          // );
        },
        onError: (Object e, StackTrace st) =>
            _handleWatchError(e, st, 'watch-subcategories'),
      ),
    );

    return subcategories;
  }

  /// Raw seed-question docs (both `_en`/`_tr` fields) for a subcategory, so
  /// switching UI language doesn't require a second Firestore round trip.
  Future<List<Map<String, dynamic>>> seedQuestionDocs({
    required String categoryId,
    required String subcategoryId,
  }) {
    final key = '$categoryId/$subcategoryId';
    final cached = _seedQuestionDocs[key];
    if (cached != null) return Future.value(cached);
    return _seedQuestionsLoading.putIfAbsent(
      key,
      () => _loadSeedQuestionDocs(categoryId, subcategoryId, key),
    );
  }

  Future<List<Map<String, dynamic>>> _loadSeedQuestionDocs(
    String categoryId,
    String subcategoryId,
    String key,
  ) async {
    final collection = _firestore
        .collection(FirestorePaths.categories)
        .doc(categoryId)
        .collection('subcategories')
        .doc(subcategoryId)
        .collection('seedQuestions')
        .limit(10);
    final snapshot = await collection.get();
    final docs = snapshot.docs.map((d) => d.data()).toList();
    _seedQuestionDocs[key] = docs;
    // debugPrint('[CategoryCache] seedQuestions/$key: ${docs.length} doc(s)');

    _seedQuestionsSubs.putIfAbsent(
      key,
      () => collection.snapshots().listen(
        (s) {
          final updated = s.docs.map((d) => d.data()).toList();
          _seedQuestionDocs[key] = updated;
          // debugPrint('[CategoryCache] seedQuestions/$key updated: ${updated.length} doc(s)');
        },
        onError: (Object e, StackTrace st) =>
            _handleWatchError(e, st, 'watch-seed-questions'),
      ),
    );

    return docs;
  }

  static Category _categoryFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) => Category(
    id: doc.id,
    nameEn: doc.data()['name_en'] as String? ?? doc.id,
    nameTr: doc.data()['name_tr'] as String? ?? doc.id,
  );

  static Subcategory _subcategoryFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) => Subcategory(
    id: doc.id,
    nameEn: doc.data()['name_en'] as String? ?? doc.id,
    nameTr: doc.data()['name_tr'] as String? ?? doc.id,
  );
}
