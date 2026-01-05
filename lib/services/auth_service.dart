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
  
  /// Get user-friendly error message from Firebase auth exception
  String _getAuthErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
          // Firebase intentionally doesn't reveal if email exists or password is wrong
          // Provide helpful message covering both possibilities
          return 'The email or password you entered is incorrect.\n\n'
                 'Please check:\n'
                 '• Your email address is spelled correctly\n'
                 '• Your password is correct (check for caps lock)\n'
                 '• You have an account - if not, please sign up first';
        case 'wrong-password':
          return 'The password you entered is incorrect. Please try again or use "Forgot Password" to reset it.';
        case 'user-not-found':
          return 'No account found with this email address.\n\n'
                 'Please check your email or sign up for a new account.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support for assistance.';
        case 'too-many-requests':
          return 'Too many failed login attempts. Please wait a few minutes and try again, or reset your password.';
        case 'invalid-email':
          return 'The email address you entered is not valid. Please check the format and try again.';
        case 'operation-not-allowed':
          return 'Email/password sign-in is not enabled for this app. Please contact support.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection and try again.';
        case 'weak-password':
          return 'The password is too weak. Please use a stronger password (at least 6 characters).';
        case 'email-already-in-use':
          return 'An account with this email already exists. Please sign in instead, or use "Forgot Password" if you don\'t remember your password.';
        case 'requires-recent-login':
          return 'For security, please sign out and sign in again to complete this action.';
        default:
          // For unknown errors, provide the message if available, otherwise the code
          final message = error.message;
          if (message != null && message.isNotEmpty) {
            return message;
          }
          return 'Sign-in failed. Please check your credentials and try again.';
      }
    }
    // For non-Firebase exceptions, return as-is (already user-friendly)
    return error.toString();
  }
  
  /// Sign in with email and password
  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      // Validate email format before attempting sign-in
      if (email.trim().isEmpty) {
        throw Exception('Please enter your email address.');
      }
      if (!email.contains('@') || !email.contains('.')) {
        throw Exception('Please enter a valid email address.');
      }
      if (password.isEmpty) {
        throw Exception('Please enter your password.');
      }
      
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e, stack) {
      Logger.error('Sign in with email failed', e, stack);
      
      // Provide user-friendly error message
      final friendlyError = _getAuthErrorMessage(e);
      throw Exception(friendlyError);
    }
  }
  
  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    try {
      // Validate inputs before attempting sign-up
      if (email.trim().isEmpty) {
        throw Exception('Please enter your email address.');
      }
      if (!email.contains('@') || !email.contains('.')) {
        throw Exception('Please enter a valid email address.');
      }
      if (password.isEmpty) {
        throw Exception('Please enter a password.');
      }
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters long.');
      }
      
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e, stack) {
      Logger.error('Sign up with email failed', e, stack);
      
      // Provide user-friendly error message
      final friendlyError = _getAuthErrorMessage(e);
      throw Exception(friendlyError);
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
      // Validate email format
      if (email.trim().isEmpty) {
        throw Exception('Please enter your email address.');
      }
      if (!email.contains('@') || !email.contains('.')) {
        throw Exception('Please enter a valid email address.');
      }
      
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e, stack) {
      Logger.error('Send password reset email failed', e, stack);
      
      // Provide user-friendly error message
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'user-not-found':
            throw Exception('No account found with this email address. Please check your email or sign up for a new account.');
          case 'invalid-email':
            throw Exception('The email address you entered is not valid. Please check and try again.');
          case 'too-many-requests':
            throw Exception('Too many password reset requests. Please wait a few minutes and try again.');
          default:
            throw Exception('Failed to send password reset email. Please try again later.');
        }
      }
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







