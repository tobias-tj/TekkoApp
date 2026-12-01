import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/api/data/models/completion_result_dto.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/data/models/update_task_status_dto.dart';

abstract class KidsRepository {
  Future<ExperienceDto> getExperienceData(String token);
  Future<List<ActivityKidDto>> getActivitiesByKid(
      String dateFilter, String token);
  Future<ActivityCompletionDto> updateActivity(int activityId, String token);
  Future<TaskCompletionDto> updateTask(UpdateTaskStatusDto updateTask);
  Future<void> updateExperienceData(String token, int newExp);
}
