import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) async {
    SubjectValidators.validateName(name);
    await _repository.renameSubject(subjectId: subjectId, name: name.trim());
  }
}
