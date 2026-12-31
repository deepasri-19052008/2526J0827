import 'package:material_ui/material_ui.dart';

import 'auth_gate.dart';
import 'services/auth_repository.dart';
import 'theme/app_theme.dart';

class WordivaApp extends StatelessWidget {
  const WordivaApp({super.key, this.authRepository, this.firebaseErrorCode});

  final AuthRepository? authRepository;
  final String? firebaseErrorCode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wordiva',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: authRepository == null
          ? FirebaseSetupScreen(errorCode: firebaseErrorCode)
          : AuthGate(authRepository: authRepository!),
    );
  }
}
