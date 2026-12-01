import 'package:tekko/features/api/data/models/completion_result_dto.dart';
import 'package:tekko/features/api/domain/repositories/kids_repository.dart';

class UpdateActivityUseCases {
  final KidsRepository repository;

  UpdateActivityUseCases({required this.repository});

  Future<ActivityCompletionDto> call(int activityId, String token) async {
    return await repository.updateActivity(activityId, token);
  }
}
