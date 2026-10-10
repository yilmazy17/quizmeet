import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.nameEn,
    required this.nameTr,
  });

  final String id;
  final String nameEn;
  final String nameTr;

  String localizedName(String languageCode) =>
      languageCode == 'tr' ? nameTr : nameEn;

  @override
  List<Object?> get props => [id, nameEn, nameTr];
}

class Subcategory extends Equatable {
  const Subcategory({
    required this.id,
    required this.nameEn,
    required this.nameTr,
  });

  final String id;
  final String nameEn;
  final String nameTr;

  String localizedName(String languageCode) =>
      languageCode == 'tr' ? nameTr : nameEn;

  @override
  List<Object?> get props => [id, nameEn, nameTr];
}
