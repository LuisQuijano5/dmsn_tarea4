import 'package:firebase_auth/firebase_auth.dart';

class EmailAuth {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  dynamic login(String email, String password) async {
    try{
      final credentials = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return credentials.user?.emailVerified ?? false;
    } catch(e){
      print(e);
      return false;
    }
  }
}