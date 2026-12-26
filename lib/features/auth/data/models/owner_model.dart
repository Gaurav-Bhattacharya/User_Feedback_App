import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/owner_entity.dart';

class OwnerModel extends OwnerEntity {
  const OwnerModel({
    required super.uid,
    required super.displayName,
    required super.email,
    super.photoUrl,
  });

  factory OwnerModel.fromFirebaseUser(User user) => OwnerModel(
        uid: user.uid,
        displayName: (user.displayName?.trim().isNotEmpty ?? false)
            ? user.displayName!.trim()
            : 'Device Owner',
        email: user.email ?? '',
        photoUrl: user.photoURL,
      );

  Map<String, dynamic> toDbMap() => {
        'uid': uid,
        'display_name': displayName,
        'email': email,
        'photo_url': photoUrl,
        'last_login_at': DateTime.now().toIso8601String(),
      };
}