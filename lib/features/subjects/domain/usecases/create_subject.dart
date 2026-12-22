import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) async {
    SubjectValidators.validateName(name);
    SubjectValidators.validateColor(colorValue);
    await _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
