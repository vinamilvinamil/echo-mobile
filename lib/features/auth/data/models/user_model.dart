import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.level,
    required super.goal,
    required super.autoPause,
    required super.pauseSeconds,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] as String,
        email: j['email'] as String,
        displayName: j['display_name'] as String,
        level: j['level'] as String,
        goal: j['goal'] as String,
        autoPause: j['auto_pause'] as bool,
        pauseSeconds: (j['pause_seconds'] as num).toInt(),
      );
}
