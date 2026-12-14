import 'package:firebase_core/firebase_core.dart';
import 'package:reception_workforce_scheduler/firebase_options.dart';

/// Test builds (`--dart-define=USE_EMULATOR=true`) run against the local
/// Firebase emulator only.
const useFirebaseEmulator = bool.fromEnvironment('USE_EMULATOR');

/// The Firebase project this build talks to. Test builds use a `demo-`
/// project: Firebase never sends a demo project to the real servers, so a
/// test can not touch real data even if the emulator link fails.
FirebaseOptions get appFirebaseOptions {
  final real = DefaultFirebaseOptions.currentPlatform;
  if (!useFirebaseEmulator) return real;
  return FirebaseOptions(
    apiKey: 'demo-key',
    appId: real.appId,
    messagingSenderId: real.messagingSenderId,
    projectId: 'demo-e2e',
    authDomain: 'demo-e2e.firebaseapp.com',
  );
}
