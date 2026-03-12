import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_firebase_auth/models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // here we are creating an instance/object of FirebaseAuth class and storing in _auth variable but .instance ensures that we are using the same instance of FirebaseAuth class throughout the app and not creating multiple instances of it.
  // final variable is a variable that can only be assigned once and cannot be changed after that.
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  //for google login many objects will be created per user so we create object like this

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  /* 
  here this means User is a class defined by firebase auth and stream will detect change in authentication state of User. here value of User is User Object when user logged in and in _auth that object will be stored and when user log out the value of User Object is null so _auth value is null

  now we can perform all functions of firebase auth using variable _auth
   */

  Future<String?> register({
    //future means asynchronous function i.e. it will take some time to complete
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    try {
      //Check username taken or not
      final usernameCheck = await _db
          .collection('users')
          .where('username', isEqualTo: username.trim().toLowerCase())
          .get();
      //.get() returns a QuerySnapshot
      //usernameCheck is a QuerySnapshot object
      //.docs is a property of  QuerySnapshot object which returns List<QueryDocumentSnapshot> means A list of all documents that matched your query.

      if (usernameCheck.docs.isNotEmpty) {
        return 'Username is already taken';
      }

      // Create Firebase Auth account
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      //createUserWithEmailAndPassword mehod returns UserCredential object and stored in credential variable

      await credential.user!.sendEmailVerification();

      final user = UserModel(
        uid: credential.user!.uid,
        email: email.trim(),
        username: username.trim().toLowerCase(),
        fullName: fullName.trim(),
        bio: '',
        profilePicUrl: '',
        followers: [],
        following: [],
        isPrivate: false,
        twoStepVerification: false,
        createdAt: DateTime.now(),
      );

      await _db.collection('users').doc(credential.user!.uid).set(user.toMap());

      //.doc() meaning Create or access a document with this ID
      // .collection('') meaning access (or create if not exists) a collection named users in Firestore.
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Check if email is verified
      if (!credential.user!.emailVerified) {
        await _auth.signOut();
        return 'Please verify your email first. Check your inbox.';
      }

      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      // 1. Open Google account picker
      final googleUser = await _googleSignIn.signIn();
      //returns GoogleSignInAccount object
      if (googleUser == null) return 'Google sign in cancelled';

      //Opens Google account selection popup User selects Gmail account If user cancels → googleUser becomes null

      // 2. Get credentials
      final googleAuth = await googleUser.authentication;
      //here authentication is a method inside GoogleSignInAccount object
      //googleUser.authentication returns GoogleSignInAuthentication object
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 3. Sign in to Firebase
      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user!;

      // 4. Check if user already exists in Firestore
      final userDoc = await _db.collection('users').doc(firebaseUser.uid).get();

      // 5. If new user → create Firestore document
      if (!userDoc.exists) {
        // Generate username from email
        final username = googleUser.email
            .split('@')[0]
            .toLowerCase()
            .replaceAll('.', '_');

        final user = UserModel(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          username: username,
          fullName: firebaseUser.displayName ?? '',
          bio: '',
          profilePicUrl: firebaseUser.photoURL ?? '',
          followers: [],
          following: [],
          isPrivate: false,
          twoStepVerification: false,
          createdAt: DateTime.now(),
        );

        await _db.collection('users').doc(firebaseUser.uid).set(user.toMap());
      }

      return null;
    } catch (e) {
      return 'Google sign in failed. Please try again.';
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  //here return null means we will return nothing and success indirectly

  Future<String?> sendVerificationEmail() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return null;
    } catch (e) {
      return 'Failed to send verification email.';
    }
  }

  Future<String?> updateTwoStepVerification(bool enabled) async {
    try {
      await _db.collection('users').doc(currentUser!.uid).update({
        'twoStepVerification': enabled,
      });
      return null;
    } catch (e) {
      return 'Failed to update setting.';
    }
  }

  Future<UserModel?> getUserData() async {
    try {
      final uid = currentUser?.uid;
      if (uid == null) return null;

      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      // Return null on error, user will be treated as new user
      return null;
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Updates fullName, username, bio, and profilePicUrl in Firestore.
  /// Returns null on success, or an error message string on failure.
  Future<String?> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    required String profilePicUrl,
  }) async {
    try {
      final uid = currentUser?.uid;
      if (uid == null) return 'User not logged in.';

      // Check if the new username is already taken by a DIFFERENT user
      final usernameCheck = await _db
          .collection('users')
          .where('username', isEqualTo: username)
          .get();

      // .any() loops through results and returns true if any doc matches the condition
      final takenByOther = usernameCheck.docs.any(
        (doc) => doc.data()['uid'] != uid,
      );

      if (takenByOther) {
        return 'Username is already taken. Please choose another.';
      }

      // .update() only changes the specified fields, leaving others untouched
      await _db.collection('users').doc(uid).update({
        'fullName': fullName,
        'username': username,
        'bio': bio,
        'profilePicUrl': profilePicUrl,
      });

      return null; // null means success
    } catch (e) {
      return 'Failed to update profile. Please try again.';
    }
  }

  String _handleAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
