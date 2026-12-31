import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'firebase_config.dart';
import 'services/firebase_auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final options = FirebaseConfig.currentPlatform;
  if (options == null) {
    runApp(const WordivaApp());
    return;
  }

  try {
    await Firebase.initializeApp(options: options);
  } on FirebaseException catch (error) {
    runApp(WordivaApp(firebaseErrorCode: error.code));
    return;
  }

  runApp(WordivaApp(authRepository: FirebaseAuthRepository()));
}
