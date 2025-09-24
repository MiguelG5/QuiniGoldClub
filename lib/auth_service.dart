import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Client ID
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '765630977605-8iibool5enfra4h2t1q3ai37bdsh26tk.apps.googleusercontent.com',
  );

  // Iniciar sesión con Google
  Future<User?> signInWithGoogle() async {
    try {
      // Iniciar sesión con Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return null; // El usuario canceló el inicio de sesión
      }

      // Obtener el `GoogleSignInAuthentication`
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Crear un `GoogleAuthCredential` con el token de Google
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Iniciar sesión con Firebase usando las credenciales de Google
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      return userCredential.user;
    } catch (e) {
      return null;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
