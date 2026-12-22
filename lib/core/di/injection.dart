import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/register_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/signup_cubit.dart';
import '../../features/subjects/data/repositories/subjects_repository_impl.dart';
import '../../features/subjects/domain/repositories/subjects_repository.dart';
import '../../features/subjects/domain/usecases/create_subject.dart';
import '../../features/subjects/domain/usecases/count_subject_notes.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/rename_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/cubit/subjects_cubit.dart';
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/domain/usecases/create_note.dart';
import '../../features/notes/domain/usecases/delete_note.dart';
import '../../features/notes/domain/usecases/get_note.dart';
import '../../features/notes/domain/usecases/update_note.dart';
import '../../features/notes/domain/usecases/watch_notes.dart';
import '../../features/notes/presentation/cubit/note_editor_cubit.dart';
import '../../features/notes/presentation/cubit/notes_cubit.dart';
import '../../features/study_tools/data/repositories/study_ai_repository_impl.dart';
import '../../features/study_tools/domain/repositories/study_ai_repository.dart';
import '../../features/study_tools/domain/usecases/generate_flashcards.dart';
import '../../features/study_tools/domain/usecases/generate_quiz.dart';
import '../../features/study_tools/domain/usecases/summarize_note.dart';
import '../../features/study_tools/presentation/cubit/flashcards_cubit.dart';
import '../../features/study_tools/presentation/cubit/quiz_cubit.dart';
import '../../features/study_tools/presentation/cubit/study_hub_cubit.dart';
import '../../features/study_tools/presentation/cubit/summary_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // auth (FirebaseAuth only: Firestore is NOT used by this feature)
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<FirebaseAuth>()),
  );
  sl.registerLazySingleton(() => SignInWithEmail(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RegisterWithEmail(sl<AuthRepository>()));
  sl.registerFactory(() => LoginCubit(sl<SignInWithEmail>()));
  sl.registerFactory(() => SignupCubit(sl<RegisterWithEmail>()));

  sl.registerLazySingleton<SubjectsRepository>(
    () => SubjectsRepositoryImpl(sl<FirebaseFirestore>(), sl<FirebaseAuth>()),
  );
  sl.registerLazySingleton(() => WatchSubjects(sl<SubjectsRepository>()));
  sl.registerLazySingleton(() => CreateSubject(sl<SubjectsRepository>()));
  sl.registerLazySingleton(() => RenameSubject(sl<SubjectsRepository>()));
  sl.registerLazySingleton(() => DeleteSubject(sl<SubjectsRepository>()));
  sl.registerLazySingleton(() => CountSubjectNotes(sl<SubjectsRepository>()));
  sl.registerFactory(
    () => SubjectsCubit(
      sl<WatchSubjects>(),
      sl<CreateSubject>(),
      sl<RenameSubject>(),
      sl<DeleteSubject>(),
      sl<CountSubjectNotes>(),
    ),
  );

  sl.registerLazySingleton<NotesRepository>(
    () => NotesRepositoryImpl(sl<FirebaseFirestore>(), sl<FirebaseAuth>()),
  );
  sl.registerLazySingleton(() => WatchNotes(sl<NotesRepository>()));
  sl.registerLazySingleton(() => GetNote(sl<NotesRepository>()));
  sl.registerLazySingleton(() => CreateNote(sl<NotesRepository>()));
  sl.registerLazySingleton(() => UpdateNote(sl<NotesRepository>()));
  sl.registerLazySingleton(() => DeleteNote(sl<NotesRepository>()));
  sl.registerFactory(() => NotesCubit(sl<WatchNotes>(), sl<DeleteNote>()));
  sl.registerFactory(
    () => NoteEditorCubit(
      sl<GetNote>(),
      sl<CreateNote>(),
      sl<UpdateNote>(),
      sl<DeleteNote>(),
    ),
  );

  sl.registerLazySingleton<StudyAiRepository>(() => StudyAiRepositoryImpl());
  sl.registerLazySingleton(
    () => SummarizeNote(sl<StudyAiRepository>(), sl<NotesRepository>()),
  );
  sl.registerLazySingleton(() => GenerateQuiz(sl<StudyAiRepository>()));
  sl.registerLazySingleton(() => GenerateFlashcards(sl<StudyAiRepository>()));
  sl.registerFactory(() => StudyHubCubit(sl<GetNote>()));
  sl.registerFactory(() => SummaryCubit(sl<SummarizeNote>()));
  sl.registerFactory(() => QuizCubit(sl<GenerateQuiz>()));
  sl.registerFactory(() => FlashcardsCubit(sl<GenerateFlashcards>()));
}
