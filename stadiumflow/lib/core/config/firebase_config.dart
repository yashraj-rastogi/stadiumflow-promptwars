import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyDGOYZpc5h1oA7ImGDFZ0D61QrvwLXH5uE',
        appId: '1:999955482975:web:7f07394e782755df688eea',
        messagingSenderId: '999955482975',
        projectId: 'stadium-flow',
        storageBucket: 'stadium-flow.firebasestorage.app',
      ),
    );
  }
}