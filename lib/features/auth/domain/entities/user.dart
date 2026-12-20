import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.displayName,
    required this.level,
    required this.goal,
    required this.autoPause,
    required this.pauseSeconds,
  });

  final String id;
  final String email;
  final String displayName;
  final String level;
  final String goal;
  final bool autoPause;
  final int pauseSeconds;

  @override
  List<Object?> get props => [id, email, displayName, level, goal, autoPause, pauseSeconds];
}
