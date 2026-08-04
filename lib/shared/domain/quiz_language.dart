import 'package:equatable/equatable.dart';

/// Languages supported by quiz content and seed questions. Firestore stores
/// [code], never a localized display label.
enum QuizLanguage {
  turkish('tr'),
  english('en');

  const QuizLanguage(this.code);

  final String code;

  static QuizLanguage fromCode(Object? value) => values.firstWhere(
    (language) => language.code == value,
    orElse: () => QuizLanguage.turkish,
  );

  static Set<QuizLanguage> setFromCodes(Object? value) {
    final codes = (value as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toSet();
    final languages = values
        .where((language) => codes.contains(language.code))
        .toSet();
    return languages.isEmpty ? values.toSet() : languages;
  }
}

/// Equatable wrapper for a multi-selection when it needs value semantics.
class QuizLanguageSelection extends Equatable {
  const QuizLanguageSelection(this.values);

  final Set<QuizLanguage> values;

  @override
  List<Object?> get props => [values];
}
