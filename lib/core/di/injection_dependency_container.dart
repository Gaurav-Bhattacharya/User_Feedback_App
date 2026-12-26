import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uuid/uuid.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_owner.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/feedback/data/datasources/feedback_local_datasource.dart';
import '../../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback/domain/repositories/feedback_repository.dart';
import '../../features/feedback/domain/usecases/get_all_feedback.dart';
import '../../features/feedback/domain/usecases/save_feedback.dart';
import '../../features/feedback/presentation/bloc/feedback_form_bloc.dart';
import '../database/app_database_service.dart';
import '../device/device_info_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../../features/export/data/datasources/csv_export_datasource.dart';
import '../../features/export/data/repositories/export_repository_impl.dart';
import '../../features/export/domain/repositories/export_repository.dart';
import '../../features/export/domain/usecases/export_feedback_csv.dart';
import '../../features/export/presentation/bloc/export_bloc.dart';
import '../../features/feedback/data/datasources/media_local_datasource.dart';
import '../security/biometric_service.dart';
import '../storage/scoped_storage_service.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // External singletons
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());
  sl.registerLazySingleton<DeviceInfoPlugin>(() => DeviceInfoPlugin());
  sl.registerLazySingleton<Uuid>(() => const Uuid());

  // Core services
  sl.registerLazySingleton<AppDatabaseService>(() => AppDatabaseService());
  sl.registerLazySingleton<DeviceInfoService>(
    () => DeviceInfoService(sl<DeviceInfoPlugin>()),
  );

  // Auth feature
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl<FirebaseAuth>(),
      googleSignIn: sl<GoogleSignIn>(),
    ),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      databaseService: sl<AppDatabaseService>(),
    ),
  );
  sl.registerLazySingleton<GetCurrentOwner>(
    () => GetCurrentOwner(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SignInWithGoogle>(
    () => SignInWithGoogle(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SignOut>(() => SignOut(sl<AuthRepository>()));
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      getCurrentOwner: sl<GetCurrentOwner>(),
      signInWithGoogle: sl<SignInWithGoogle>(),
      signOut: sl<SignOut>(),
    ),
  );

  // Feedback feature
  sl.registerLazySingleton<FeedbackLocalDataSource>(
    () => FeedbackLocalDataSourceImpl(sl<AppDatabaseService>()),
  );
  sl.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(sl<FeedbackLocalDataSource>()),
  );
  sl.registerLazySingleton<SaveFeedback>(
    () => SaveFeedback(sl<FeedbackRepository>()),
  );
  sl.registerLazySingleton<GetAllFeedback>(
    () => GetAllFeedback(sl<FeedbackRepository>()),
  );
  sl.registerFactory<FeedbackFormBloc>(
    () => FeedbackFormBloc(
      saveFeedback: sl<SaveFeedback>(),
      deviceInfoService: sl<DeviceInfoService>(),
      uuid: sl<Uuid>(),
    ),
  );

  // External singletons 
  sl.registerLazySingleton<ImagePicker>(() => ImagePicker());
  sl.registerLazySingleton<LocalAuthentication>(() => LocalAuthentication());

  // Core services 
  sl.registerLazySingleton<ScopedStorageService>(() => ScopedStorageService());
  sl.registerLazySingleton<BiometricService>(
    () => BiometricService(sl<LocalAuthentication>()),
  );

  // Feedback media datasource 
  sl.registerLazySingleton<MediaLocalDataSource>(
    () => MediaLocalDataSourceImpl(
      imagePicker: sl<ImagePicker>(),
      scopedStorageService: sl<ScopedStorageService>(),
      uuid: sl<Uuid>(),
    ),
  );

  // Export feature 
  sl.registerLazySingleton<CsvExportDataSource>(
    () => CsvExportDataSourceImpl(sl<ScopedStorageService>()),
  );
  sl.registerLazySingleton<ExportRepository>(
    () => ExportRepositoryImpl(
      feedbackRepository: sl<FeedbackRepository>(),
      csvExportDataSource: sl<CsvExportDataSource>(),
    ),
  );
  sl.registerLazySingleton<ExportFeedbackCsv>(
    () => ExportFeedbackCsv(sl<ExportRepository>()),
  );
  sl.registerFactory<ExportBloc>(
    () => ExportBloc(
      feedbackRepository: sl<FeedbackRepository>(),
      biometricService: sl<BiometricService>(),
      exportFeedbackCsv: sl<ExportFeedbackCsv>(),
    ),
  );
}