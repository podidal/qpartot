import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
// import 'package:firebase_core/firebase_core.dart';

import 'core/theme/theme.dart';
import 'core/routing/app_router.dart';
import 'core/services/services.dart';
import 'shared/models/models.dart';
import 'shared/repositories/repositories.dart';
import 'shared/bloc/bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  
  // Register Hive adapters
  Hive.registerAdapter(PhraseAdapter());
  Hive.registerAdapter(SessionPhraseStatsAdapter());
  Hive.registerAdapter(TrainingSessionAdapter());
  Hive.registerAdapter(UserAdapter());
  
  // Initialize Firebase (commented out for now to avoid config issues)
  // await Firebase.initializeApp();
  
  runApp(const ParrotVoiceTrainerApp());
}

class ParrotVoiceTrainerApp extends StatelessWidget {
  const ParrotVoiceTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MockAuthenticationService>(
          create: (context) => MockAuthenticationService(),
        ),
        RepositoryProvider<MockConnectivityService>(
          create: (context) => MockConnectivityService(),
        ),
        RepositoryProvider<HiveUserLocalDataSource>(
          create: (context) => HiveUserLocalDataSource(),
        ),
        RepositoryProvider<UserRepositoryImpl>(
          create: (context) => UserRepositoryImpl(
            localDataSource: context.read<HiveUserLocalDataSource>(),
            connectivityService: context.read<MockConnectivityService>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              userRepository: context.read<UserRepositoryImpl>(),
              authService: context.read<MockAuthenticationService>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'Parrot Voice Trainer',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
