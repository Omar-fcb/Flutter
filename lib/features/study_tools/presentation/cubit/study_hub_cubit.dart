import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/usecases/get_note.dart';
import 'study_hub_state.dart';

class StudyHubCubit extends Cubit<StudyHubState> {
  StudyHubCubit(this._getNote) : super(const StudyHubState());

  final GetNote _getNote;

  Future<void> load({required String subjectId, required String noteId}) async {
    emit(const StudyHubState(status: StudyHubStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(StudyHubState(status: StudyHubStatus.success, note: note));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: 'This operation could not be completed.',
        ),
      );
    }
  }
}
