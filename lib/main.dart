import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tekko/app_routes.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/bloc/book/book_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/bloc/maps/map_bloc.dart';
import 'package:tekko/features/api/data/bloc/recovery/recovery_bloc.dart';
import 'package:tekko/features/api/data/bloc/security_pin/security_pin_bloc.dart';
import 'package:tekko/features/api/data/bloc/send_pin/send_pin_bloc.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/api/data/datasources/auth_remote_datasource.dart';
import 'package:tekko/features/api/data/bloc/auth_bloc.dart';
import 'package:tekko/features/api/data/datasources/books_remote_datasource.dart';
import 'package:tekko/features/api/data/datasources/kids_remote_datasource.dart';
import 'package:tekko/features/api/data/datasources/maps_remote_datasource.dart';
import 'package:tekko/features/api/data/datasources/parent_remote_datasource.dart';
import 'package:tekko/features/api/data/datasources/setting_remote_datasource.dart';
import 'package:tekko/features/api/data/repositories/auth_repository_impl.dart';
import 'package:tekko/features/api/data/repositories/books_repository_impl.dart';
import 'package:tekko/features/api/data/repositories/kids_repository_impl.dart';
import 'package:tekko/features/api/data/repositories/map_repository_impl.dart';
import 'package:tekko/features/api/data/repositories/parent_repository_impl.dart';
import 'package:tekko/features/api/data/repositories/setting_repository_impl.dart';
import 'package:tekko/features/api/domain/usecases/create_activity.dart';
import 'package:tekko/features/api/domain/usecases/create_block_book.dart';
import 'package:tekko/features/api/domain/usecases/create_map_info.dart';
import 'package:tekko/features/api/domain/usecases/create_task.dart';
import 'package:tekko/features/api/domain/usecases/delete_block_book.dart';
import 'package:tekko/features/api/domain/usecases/delete_task_by_kid.dart';
import 'package:tekko/features/api/domain/usecases/get_activities.dart';
import 'package:tekko/features/api/domain/usecases/get_activities_by_kid.dart';
import 'package:tekko/features/api/domain/usecases/get_book_pdf.dart';
import 'package:tekko/features/api/domain/usecases/get_books_info.dart';
import 'package:tekko/features/api/domain/usecases/get_experience.dart';
import 'package:tekko/features/api/domain/usecases/get_kid_books.dart';
import 'package:tekko/features/api/domain/usecases/get_map_info.dart';
import 'package:tekko/features/api/domain/usecases/get_profile_details.dart';
import 'package:tekko/features/api/domain/usecases/get_task_by_kid.dart';
import 'package:tekko/features/api/domain/usecases/login_google.dart';
import 'package:tekko/features/api/domain/usecases/login_usecase.dart';
import 'package:tekko/features/api/domain/usecases/recovery_account.dart';
import 'package:tekko/features/api/domain/usecases/register_google.dart';
import 'package:tekko/features/api/domain/usecases/register_usecase.dart';
import 'package:tekko/features/api/domain/usecases/send_pin_by_email.dart';
import 'package:tekko/features/api/domain/usecases/update_activity.dart';
import 'package:tekko/features/api/domain/usecases/update_experience.dart';
import 'package:tekko/features/api/domain/usecases/update_map_info.dart';
import 'package:tekko/features/api/domain/usecases/update_pin.dart';
import 'package:tekko/features/api/domain/usecases/update_profile.dart';
import 'package:tekko/features/api/domain/usecases/update_status_task.dart';
import 'package:tekko/features/api/domain/usecases/verify_security_pin.dart';
import 'package:tekko/features/core/network/dio_client.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/app_version_services.dart';
import 'package:tekko/features/services/device_session_service.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';

final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(
      FirebaseMessageService.firebaseMessagingBackgroundHandler);
  await initializeDateFormatting('es');
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp();
  await FirebaseMessageService.initialize();
  await MobileAds.instance.initialize();
  runApp(MainApp(analytics: analytics));

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final dioClient = DioClient();
    final versionService = AppVersionService(dioClient: dioClient);

    final context = navigatorKey.currentContext;
    if (context != null) {
      await versionService.checkAppVersion(context);
    }
  });
}

final class MainApp extends StatelessWidget {
  final FirebaseAnalytics analytics;

  const MainApp({super.key, required this.analytics});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DioClient>(
          create: (_) => DioClient(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
                registerUseCase: RegisterUseCase(
                  repository: AuthRepositoryImpl(
                    remoteDataSource: AuthRemoteDataSource(
                      dio: context.read<DioClient>().dio,
                    ),
                  ),
                ),
                loginUsecase: LoginUsecase(
                  repository: AuthRepositoryImpl(
                    remoteDataSource: AuthRemoteDataSource(
                      dio: context.read<DioClient>().dio,
                    ),
                  ),
                ),
                registerGoogle: RegisterGoogle(
                  repository: AuthRepositoryImpl(
                    remoteDataSource: AuthRemoteDataSource(
                      dio: context.read<DioClient>().dio,
                    ),
                  ),
                ),
                loginGoogle: LoginGoogle(
                  repository: AuthRepositoryImpl(
                    remoteDataSource: AuthRemoteDataSource(
                      dio: context.read<DioClient>().dio,
                    ),
                  ),
                )),
          ),
          BlocProvider(
              create: (context) => RecoveryBloc(
                  recoveryAccount: RecoveryAccount(
                      repository: AuthRepositoryImpl(
                          remoteDataSource: AuthRemoteDataSource(
                              dio: context.read<DioClient>().dio))))),
          BlocProvider(
            create: (context) => SendPinBloc(
                sendPinByEmail: SendPinByEmail(
                    authRepository: AuthRepositoryImpl(
                        remoteDataSource: AuthRemoteDataSource(
                            dio: context.read<DioClient>().dio))),
                analytics: analytics),
          ),
          BlocProvider(
              create: (context) => MapBloc(
                  createMapInfo: CreateMapInfoUseCases(
                    repository: MapRepositoryImpl(
                        remoteDatasource: MapsRemoteDatasource(
                            dio: context.read<DioClient>().dio)),
                  ),
                  getMapInfo: GetMapInfoUseCases(
                      repository: MapRepositoryImpl(
                          remoteDatasource: MapsRemoteDatasource(
                              dio: context.read<DioClient>().dio))),
                  updateMapInfo: UpdateMapInfoUseCases(
                      repository: MapRepositoryImpl(
                          remoteDatasource: MapsRemoteDatasource(
                              dio: context.read<DioClient>().dio))))),
          BlocProvider(
            create: (context) => ExperienceBloc(
              getExperience: GetExperience(
                KidsRepositoryImpl(
                  remoteDataSource: KidsRemoteDatasource(
                    dio: context.read<DioClient>().dio,
                  ),
                ),
              ),
              updateExperience: UpdateExperience(
                KidsRepositoryImpl(
                  remoteDataSource: KidsRemoteDatasource(
                    dio: context.read<DioClient>().dio,
                  ),
                ),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => SecurityPinBloc(
              verifySecurityPin: VerifySecurityPinUseCase(
                repository: AuthRepositoryImpl(
                  remoteDataSource: AuthRemoteDataSource(
                    dio: context.read<DioClient>().dio,
                  ),
                ),
              ),
              sendPinByEmail: SendPinByEmail(
                authRepository: AuthRepositoryImpl(
                  remoteDataSource:
                      AuthRemoteDataSource(dio: context.read<DioClient>().dio),
                ),
              ),
              analytics: analytics,
            ),
          ),
          BlocProvider(
            create: (context) => ActivityBloc(
                createActivity: CreateActivityUseCases(
                    repository: ParentRepositoryImpl(
                        remoteDataSource: ParentRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                getActivities: GetActivitiesUseCases(
                    repository: ParentRepositoryImpl(
                        remoteDataSource: ParentRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                getActivitiesByKid: GetActivitiesByKidUseCases(
                    repository: KidsRepositoryImpl(
                        remoteDataSource: KidsRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                updateActivity: UpdateActivityUseCases(
                    repository: KidsRepositoryImpl(
                        remoteDataSource: KidsRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                analytics: analytics),
          ),
          BlocProvider(
              create: (context) => SettingBloc(
                  getProfileDetails: GetProfileDetailsUseCases(
                      repository: SettingRepositoryImpl(
                          remoteDataSource: SettingRemoteDatasource(
                              dio: context.read<DioClient>().dio))),
                  updateProfileDetails: UpdateProfileUseCases(
                    repository: SettingRepositoryImpl(
                        remoteDataSource: SettingRemoteDatasource(
                            dio: context.read<DioClient>().dio)),
                  ),
                  updatePinDetails: UpdatePinUseCases(
                      repository: SettingRepositoryImpl(
                          remoteDataSource: SettingRemoteDatasource(
                              dio: context.read<DioClient>().dio))))),
          BlocProvider(
            create: (context) => TaskBloc(
                createTask: CreateTaskUseCases(
                  repository: ParentRepositoryImpl(
                      remoteDataSource: ParentRemoteDatasource(
                          dio: context.read<DioClient>().dio)),
                ),
                getTasksByKid: GetTaskByKidUseCases(
                    repository: ParentRepositoryImpl(
                        remoteDataSource: ParentRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                updateStatusTask: UpdateStatusTask(
                    repository: KidsRepositoryImpl(
                        remoteDataSource: KidsRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                deleteTaskByKid: DeleteTaskByKidUseCases(
                    repository: ParentRepositoryImpl(
                        remoteDataSource: ParentRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                analytics: analytics),
          ),
          BlocProvider(
            create: (context) => BookBloc(
                getBookInfo: GetBooksInfoUseCases(
                  repository: BooksRepositoryImpl(
                      remoteDatasource: BooksRemoteDatasource(
                          dio: context.read<DioClient>().dio)),
                ),
                getBookFilePdf: GetBookPdf(
                  repository: BooksRepositoryImpl(
                      remoteDatasource: BooksRemoteDatasource(
                          dio: context.read<DioClient>().dio)),
                ),
                blockBook: CreateBlockBookUsecases(
                    bookRepository: BooksRepositoryImpl(
                        remoteDatasource: BooksRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                deleteBlockBook: DeleteBlockBookUsecases(
                    bookRepository: BooksRepositoryImpl(
                        remoteDatasource: BooksRemoteDatasource(
                            dio: context.read<DioClient>().dio))),
                getKidBooks: GetKidBooks(
                    repository: BooksRepositoryImpl(
                        remoteDatasource: BooksRemoteDatasource(
                            dio: context.read<DioClient>().dio)))),
          )
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es', 'PY'),
            Locale('es'),
          ],
          theme: AppTheme.lightTheme,
          builder: (context, child) => _TekkoLifecycleSync(
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// Sincroniza el progreso expirado y el token FCM cuando la app vuelve a
/// primer plano, evitando peticiones redundantes durante la sesión activa.
class _TekkoLifecycleSync extends StatefulWidget {
  final Widget child;

  const _TekkoLifecycleSync({required this.child});

  @override
  State<_TekkoLifecycleSync> createState() => _TekkoLifecycleSyncState();
}

class _TekkoLifecycleSyncState extends State<_TekkoLifecycleSync>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconcileOnResume();
    }
  }

  Future<void> _reconcileOnResume() async {
    final token = await StorageUtils.getString('token');
    if (!mounted || token == null || token.isEmpty) return;

    final dio = context.read<DioClient>().dio;
    DeviceSessionService.ensureTokenRefreshListener(dio);
    DeviceSessionService.syncSilentlyIfAuthorized(dio);

    final expBloc = context.read<ExperienceBloc>();
    if (expBloc.isCacheExpired) {
      expBloc.add(FetchExperienceEvent(token, forceRefresh: true));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
