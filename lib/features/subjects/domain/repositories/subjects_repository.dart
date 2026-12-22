import '../entities/subject.dart';

abstract interface class SubjectsRepository {
  Stream<List<Subject>> watchSubjects();
  Future<void> createSubject({required String name, required int colorValue});
  Future<void> renameSubject({required String subjectId, required String name});
  Future<void> deleteSubject(String subjectId);
  Future<int> countSubjectNotes(String subjectId);
}
