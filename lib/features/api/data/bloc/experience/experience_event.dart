part of 'experience_bloc.dart';

abstract class ExperienceEvent extends Equatable {
  const ExperienceEvent();

  @override
  List<Object?> get props => [];
}

class HydrateExperienceCacheEvent extends ExperienceEvent {
  final String token;

  const HydrateExperienceCacheEvent(this.token);

  @override
  List<Object?> get props => [token];
}

class FetchExperienceEvent extends ExperienceEvent {
  final String token;
  final bool forceRefresh;

  const FetchExperienceEvent(this.token, {this.forceRefresh = false});

  @override
  List<Object?> get props => [token, forceRefresh];
}

class UpdateExperienceEvent extends ExperienceEvent {
  final String token;
  final int newExp;

  const UpdateExperienceEvent(this.token, this.newExp);

  @override
  List<Object?> get props => [token, newExp];
}

class ApplyExperienceSnapshotEvent extends ExperienceEvent {
  final ExperienceDto experience;
  final String? token;

  const ApplyExperienceSnapshotEvent(this.experience, {this.token});

  @override
  List<Object?> get props => [experience, token];
}

class ClearExperienceCacheEvent extends ExperienceEvent {
  const ClearExperienceCacheEvent();
}
