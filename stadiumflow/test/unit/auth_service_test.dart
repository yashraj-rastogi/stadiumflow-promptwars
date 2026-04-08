import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// To run this test, we would normally use build_runner to generate the mocks
// flutter pub run build_runner build
@GenerateMocks([FirebaseAuth, GoogleSignIn])
void main() {
  group('AuthService', () {
    test('dummy test', () {
      expect(true, isTrue);
    });
  });
}
