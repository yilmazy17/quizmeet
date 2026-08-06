import 'package:equatable/equatable.dart';

const kMinimumUserPhotoCount = 1;
const kMaximumUserPhotoCount = 5;

enum UserPhotoStatus { pending, approved, rejected }

class UserPhoto extends Equatable {
  const UserPhoto({
    required this.id,
    required this.url,
    required this.isVerified,
    required this.status,
    required this.order,
  });

  factory UserPhoto.pending({
    required String id,
    required String url,
    required int order,
  }) => UserPhoto(
    id: id,
    url: url,
    isVerified: false,
    status: UserPhotoStatus.pending,
    order: order,
  );

  final String id;
  final String url;
  final bool isVerified;
  final UserPhotoStatus status;
  final int order;

  UserPhoto copyWith({
    String? id,
    String? url,
    bool? isVerified,
    UserPhotoStatus? status,
    int? order,
  }) => UserPhoto(
    id: id ?? this.id,
    url: url ?? this.url,
    isVerified: isVerified ?? this.isVerified,
    status: status ?? this.status,
    order: order ?? this.order,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'url': url,
    'isVerified': isVerified,
    'status': status.name,
    'order': order,
  };

  static UserPhoto? fromFirestore(Object? raw, {required int fallbackOrder}) {
    if (raw is String && raw.trim().isNotEmpty) {
      return UserPhoto.pending(
        id: 'legacy_$fallbackOrder',
        url: raw.trim(),
        order: fallbackOrder,
      );
    }
    if (raw is! Map) return null;
    final url = raw['url'];
    if (url is! String || url.trim().isEmpty) return null;
    final verified = raw['isVerified'] == true;
    return UserPhoto(
      id: raw['id'] is String && (raw['id'] as String).trim().isNotEmpty
          ? (raw['id'] as String).trim()
          : 'legacy_$fallbackOrder',
      url: url.trim(),
      isVerified: verified,
      status: _statusFrom(raw['status'], verified: verified),
      order: (raw['order'] as num?)?.toInt() ?? fallbackOrder,
    );
  }

  static UserPhotoStatus _statusFrom(Object? raw, {required bool verified}) {
    if (raw is String) {
      for (final status in UserPhotoStatus.values) {
        if (status.name == raw) return status;
      }
    }
    return verified ? UserPhotoStatus.approved : UserPhotoStatus.pending;
  }

  @override
  List<Object?> get props => [id, url, isVerified, status, order];
}

List<UserPhoto?> userPhotoSlotsFromFirestore(Object? raw) {
  final slots = List<UserPhoto?>.filled(kMaximumUserPhotoCount, null);
  if (raw is! List) return slots;
  for (var sourceIndex = 0; sourceIndex < raw.length; sourceIndex++) {
    final photo = UserPhoto.fromFirestore(
      raw[sourceIndex],
      fallbackOrder: sourceIndex,
    );
    if (photo == null) continue;
    var target = photo.order.clamp(0, kMaximumUserPhotoCount - 1);
    if (slots[target] != null) {
      target = slots.indexWhere((slot) => slot == null);
      if (target == -1) break;
    }
    slots[target] = photo.copyWith(order: target);
  }
  return slots;
}

List<Map<String, dynamic>> userPhotoSlotsToFirestore(List<UserPhoto?> slots) =>
    [
      for (var index = 0; index < slots.length; index++)
        if (slots[index] case final photo?)
          photo.copyWith(order: index).toFirestore(),
    ];

List<UserPhoto> verifiedUserPhotosFromFirestore(Object? raw) {
  if (raw is! List) return const [];
  final photos = <UserPhoto>[];
  for (var index = 0; index < raw.length; index++) {
    final photo = UserPhoto.fromFirestore(raw[index], fallbackOrder: index);
    if (photo != null && photo.isVerified) photos.add(photo);
  }
  photos.sort((a, b) => a.order.compareTo(b.order));
  return photos;
}
