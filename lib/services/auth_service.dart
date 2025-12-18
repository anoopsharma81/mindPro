import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../core/logger.dart';

/// Authentication service wrapping Firebase Auth
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    signInOption: SignInOption.standard,
    // For web, the client ID is read from web/index.html meta tag
    // Make sure the meta tag has: <meta name="google-signin-client_id" content="YOUR_CLIENT_ID">
    // For mobile, clientId is not needed (uses GoogleService-Info.plist / google-services.json)
    clientId: kIsWeb ? '639783242016-d2vj2tl5fd3pm3jmbeqtm7uqnc21qsri.apps.googleusercontent.com' : null,
  );
  
  /// Current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Current user
  User? get currentUser => _auth.currentUser;
  
  /// Sign in with email and password
  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e, stack) {
      Logger.error('Sign in with email failed', e, stack);
      rethrow;
    }
  }
  
  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e, stack) {
      Logger.error('Sign up with email failed', e, stack);
      rethrow;
    }
  }
  
  /// Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      GoogleSignInAccount? googleUser;
      
      if (kIsWeb) {
        // On web, use signInSilently first (new Google Identity Services API)
        // This is the recommended approach for web with the new API
        try {
          googleUser = await _googleSignIn.signInSilently().timeout(
            const Duration(seconds: 1),
            onTimeout: () => null,
          );
        } catch (e) {
          Logger.info('Silent sign-in on web skipped: $e');
        }
        
        // If silent sign-in fails, use signIn (deprecated but still works)
        // Note: This will show deprecation warning but works until package fully migrates
        googleUser ??= await _googleSignIn.signIn();
      } else {
        // On mobile, use google_sign_in package
        GoogleSignInAccount? googleUser;
        
        // Try silent sign-in first (faster if already signed in)
        try {
          googleUser = await _googleSignIn.signInSilently().timeout(
            const Duration(seconds: 2),
            onTimeout: () => null, // Skip silent sign-in if it takes too long
          );
        } catch (e) {
          // Silent sign-in failed, continue to regular sign-in
          Logger.info('Silent sign-in skipped: $e');
        }
        
        // If silent sign-in failed or timed out, show account picker
        googleUser ??= await _googleSignIn.signIn();
      }
      
      if (googleUser == null) {
        throw Exception('Google sign in aborted');
      }
      
      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      // Sign in to Firebase with the Google credential
      return await _auth.signInWithCredential(credential);
    } catch (e, stack) {
      Logger.error('Sign in with Google failed', e, stack);
      
      // Provide helpful error message for common Android error
      if (e.toString().contains('ApiException: 10') || e.toString().contains('DEVELOPER_ERROR')) {
        throw Exception(
          'Google Sign-In configuration error. Please add SHA-1 fingerprint to Firebase Console.\n'
          'See: ANDROID_GOOGLE_SIGNIN_FIX.md for instructions.'
        );
      }
      
      rethrow;
    }
  }
  
  /// Sign in with Apple
  /// Note: Apple Sign-In is only supported on iOS and macOS
  /// For web, it requires complex Apple Developer Console setup
  Future<UserCredential> signInWithApple() async {
    // Check platform support - Apple Sign-In on web requires complex setup
    if (kIsWeb) {
      throw Exception(
        'Apple Sign-In is not available on web. '
        'Please use email/password or Google Sign-In, or use the iOS/macOS app.'
      );
    }
    
    try {
      // Request credential for the currently signed in Apple account
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      
      // Create an OAuth credential from the Apple credential
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      
      // Sign in to Firebase with the Apple credential
      return await _auth.signInWithCredential(oauthCredential);
    } catch (e, stack) {
      Logger.error('Sign in with Apple failed', e, stack);
      
      // Provide user-friendly error messages
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('cancelled') || errorString.contains('canceled')) {
        throw Exception('Apple Sign-In was cancelled');
      }
      
      if (errorString.contains('not available') || errorString.contains('not supported')) {
        throw Exception(
          'Apple Sign-In is only available on iOS and macOS devices. '
          'Please use email/password or Google Sign-In.'
        );
      }
      
      rethrow;
    }
  }
  
  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e, stack) {
      Logger.error('Send password reset email failed', e, stack);
      rethrow;
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e, stack) {
      Logger.error('Sign out failed', e, stack);
      rethrow;
    }
  }
  
  /// Delete current user account
  Future<void> deleteAccount() async {
    try {
      final user = currentUser;
      if (user != null) {
        await user.delete();
      }
    } catch (e, stack) {
      Logger.error('Delete account failed', e, stack);
      rethrow;
    }
  }
}







