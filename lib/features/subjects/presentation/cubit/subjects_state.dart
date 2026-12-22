import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

enum SubjectsStatus { initial, loading, success, failure }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.errorMessage,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;
  final String? errorMessage;

  bool get isLoading => status == SubjectsStatus.loading;

  @override
  List<Object?> get props => [status, subjects, errorMessage];
}
