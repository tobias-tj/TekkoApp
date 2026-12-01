import 'package:equatable/equatable.dart';

class ExperienceDto extends Equatable {
  final String fullName;
  final int exp;
  final int level;
  final int expNextlevel;
  final int nextLevel;

  const ExperienceDto({
    required this.fullName,
    required this.exp,
    required this.level,
    required this.expNextlevel,
    required this.nextLevel,
  });

  factory ExperienceDto.fromJson(Map<String, dynamic> json) {
    int readInt(dynamic raw, int fallback) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      return int.tryParse(raw?.toString() ?? '') ?? fallback;
    }

    return ExperienceDto(
      fullName: json['fullName']?.toString() ?? '',
      exp: readInt(json['exp'], 0),
      level: readInt(json['level'], 1),
      expNextlevel: readInt(json['expNextLevel'] ?? json['expNextlevel'], 40),
      nextLevel: readInt(json['nextLevel'], 2),
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'exp': exp,
        'level': level,
        'expNextLevel': expNextlevel,
        'nextLevel': nextLevel,
      };

  @override
  List<Object> get props => [fullName, exp, level, expNextlevel, nextLevel];
}
