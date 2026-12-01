import 'package:tekko/features/api/data/models/experience_dto.dart';

class ActivityCompletionDto {
  final bool alreadyCompleted;
  final int earnedExp;
  final bool leveledUp;
  final ExperienceDto? experience;

  const ActivityCompletionDto({
    this.alreadyCompleted = false,
    this.earnedExp = 0,
    this.leveledUp = false,
    this.experience,
  });

  factory ActivityCompletionDto.fromResponse(dynamic body) {
    if (body is! Map<String, dynamic>) {
      return const ActivityCompletionDto();
    }

    final rawExp = body['experience'];
    final expDto = rawExp is Map<String, dynamic>
        ? ExperienceDto.fromJson(rawExp)
        : null;

    return ActivityCompletionDto(
      alreadyCompleted: body['alreadyCompleted'] == true,
      earnedExp: (body['earnedExp'] as num?)?.toInt() ?? 0,
      leveledUp: body['leveledUp'] == true,
      experience: expDto,
    );
  }
}

class TaskCompletionDto {
  final bool alreadyCompleted;
  final bool? isCorrect;
  final int earnedExp;
  final bool leveledUp;
  final ExperienceDto? experience;

  const TaskCompletionDto({
    this.alreadyCompleted = false,
    this.isCorrect,
    this.earnedExp = 0,
    this.leveledUp = false,
    this.experience,
  });

  factory TaskCompletionDto.fromResponse(dynamic body) {
    if (body is! Map<String, dynamic>) {
      return const TaskCompletionDto();
    }

    final rawExp = body['experience'];
    final expDto = rawExp is Map<String, dynamic>
        ? ExperienceDto.fromJson(rawExp)
        : null;

    return TaskCompletionDto(
      alreadyCompleted: body['alreadyCompleted'] == true,
      isCorrect: body['isCorrect'] is bool ? body['isCorrect'] as bool : null,
      earnedExp: (body['earnedExp'] as num?)?.toInt() ?? 0,
      leveledUp: body['leveledUp'] == true,
      experience: expDto,
    );
  }
}
