part of 'task_bloc.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskLoading extends TaskState {}

class TaskInitial extends TaskState {}

class TaskError extends TaskState {
  final String message;

  const TaskError({required this.message});

  @override
  List<Object> get props => [message];
}

class TaskSuccess extends TaskState {
  final String message;
  final int taskId;

  const TaskSuccess({required this.message, required this.taskId});

  @override
  List<Object?> get props => [message, taskId];
}

class TaskGetSuccess extends TaskState {
  final GetTaskDto tasks;

  const TaskGetSuccess({required this.tasks});

  @override
  List<Object?> get props => [tasks];
}

class TaskGetHomeSuccess extends TaskState {
  final GetTaskDto tasks;
  const TaskGetHomeSuccess({required this.tasks});
}

class TaskUpdateSuccess extends TaskState {
  final String message;
  final bool? isCorrect;
  final int earnedExp;
  final bool leveledUp;
  final bool alreadyCompleted;
  final ExperienceDto? experience;

  const TaskUpdateSuccess({
    required this.message,
    this.isCorrect,
    this.earnedExp = 0,
    this.leveledUp = false,
    this.alreadyCompleted = false,
    this.experience,
  });

  @override
  List<Object?> get props => [
        message,
        isCorrect,
        earnedExp,
        leveledUp,
        alreadyCompleted,
        experience,
      ];
}

class TaskDeleteSuccess extends TaskState {
  final String message;

  const TaskDeleteSuccess({required this.message});

  @override
  List<Object> get props => [message];
}
