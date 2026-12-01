import 'package:tekko/features/api/data/models/completion_result_dto.dart';
import 'package:tekko/features/api/data/models/update_task_status_dto.dart';
import 'package:tekko/features/api/domain/repositories/kids_repository.dart';

class UpdateStatusTask {
  final KidsRepository repository;

  UpdateStatusTask({required this.repository});

  Future<TaskCompletionDto> call(UpdateTaskStatusDto updateTask) async {
    return await repository.updateTask(updateTask);
  }
}
