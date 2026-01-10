import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../core/logger.dart';
import '../utils/password_validator.dart';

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
          return 'The password is too weak. Please use a stronger password:\n• At least 8 characters\n• One uppercase letter\n• One lowercase letter';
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
      
      // Enhanced email validation
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
      );
      if (!emailRegex.hasMatch(email.trim())) {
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
      
      // Enhanced email validation
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
      );
      if (!emailRegex.hasMatch(email.trim())) {
        throw Exception('Please enter a valid email address.');
      }
      
      if (password.isEmpty) {
        throw Exception('Please enter a password.');
      }
      
      // Use password validator for comprehensive validation
      final passwordResult = PasswordValidator.validate(password);
      if (!passwordResult.isValid) {
        final errorMsg = PasswordValidator.getErrorMessage(passwordResult);
        throw Exception(errorMsg ?? 'Password does not meet requirements.');
      }
      
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e, stack) {
      Logger.error('Sign up with email failed', e, stack);
      
      // If it's already our custom exception, rethrow it
      if (e is Exception && !(e is FirebaseAuthException)) {
        rethrow;
      }
      
      // Provide user-friendly error message for Firebase errors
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
      
      // Enhanced email validation
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
      );
      if (!emailRegex.hasMatch(email.trim())) {
        throw Exception('Please enter a valid email address.');
      }
      
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e, stack) {
      Logger.error('Send password reset email failed', e, stack);
      
      // Provide user-friendly error message
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'user-not-found':
            // Don't reveal if email exists for security
            throw Exception('If an account exists with this email, a password reset link has been sent.');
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
  
  /// Send email verification to current user
  Future<void> sendEmailVerification() async {
    try {
      final user = currentUser;
      if (user == null) {
        throw Exception('No user is currently signed in.');
      }
      if (user.email == null || user.email!.isEmpty) {
        throw Exception('User email is not set. Please sign up again.');
      }
      if (user.emailVerified) {
        throw Exception('Email is already verified.');
      }
      
      // Log the email being used for debugging
      Logger.info('Sending verification email to: ${user.email}');
      Logger.info('User ID: ${user.uid}');
      Logger.info('Email verified status before send: ${user.emailVerified}');
      
      // Configure action code settings for proper email verification
      // This ensures the email link works correctly and redirects properly
      // Use the actual Firebase project URL (mindclon-dev)
      const String firebaseHostingUrl = 'https://mindclon-dev.web.app';
      
      String redirectUrl;
      if (kIsWeb) {
        // For web, use current origin if it's the deployed app, otherwise use Firebase hosting URL
        final origin = Uri.base.origin;
        // Only use current origin if it's the actual Firebase hosting domain
        if (origin.contains('mindclon-dev.web.app') || origin.contains('mindclon-dev.firebaseapp.com')) {
          redirectUrl = '$origin/email-verification';
        } else {
          // For localhost or other origins, use Firebase hosting URL
          redirectUrl = '$firebaseHostingUrl/email-verification';
        }
      } else {
        // For mobile, always use Firebase hosting URL
        redirectUrl = '$firebaseHostingUrl/email-verification';
      }
      
      final actionCodeSettings = ActionCodeSettings(
        // URL to redirect to after email verification
        url: redirectUrl,
        handleCodeInApp: false, // Set to false for web to use browser redirect
        // iOS bundle ID (if applicable)
        iOSBundleId: 'com.metanoia.flutter',
        // Android package name (if applicable)
        androidPackageName: 'com.metanoia.flutter',
        // Android install app (optional)
        androidInstallApp: false,
      );
      
      Logger.info('Email verification redirect URL: $redirectUrl');
      
      Logger.info('Action code settings configured: ${actionCodeSettings.url}');
      
      // Send verification email with proper settings
      await user.sendEmailVerification(actionCodeSettings);
      
      // Reload user to check if anything changed
      await user.reload();
      final reloadedUser = FirebaseAuth.instance.currentUser;
      
      Logger.info('Verification email sent successfully to: ${user.email}');
      Logger.info('Email verified status after send: ${reloadedUser?.emailVerified ?? false}');
      Logger.info('Verification link will redirect to: ${actionCodeSettings.url}');
      Logger.info('Note: Email delivery typically takes 5-10 minutes. App will auto-check every 3 seconds.');
      
      // Check if email domain might have delivery issues
      final emailDomain = user.email!.split('@')[1].toLowerCase();
      if (emailDomain.contains('yahoo') || emailDomain.contains('aol')) {
        Logger.warning('Yahoo/AOL emails may be delayed or blocked. Check spam folder carefully.');
        Logger.warning('If email not received, check Firebase Console email templates configuration.');
      }
    } catch (e, stack) {
      Logger.error('Send email verification failed', e, stack);
      
      if (e is FirebaseAuthException) {
        Logger.error('Firebase error code: ${e.code}', e);
        Logger.error('Firebase error message: ${e.message}', e);
        
        switch (e.code) {
          case 'too-many-requests':
            throw Exception('Too many verification email requests. Please wait 15-30 minutes before trying again.');
          case 'user-not-found':
            throw Exception('User account not found. Please sign up again.');
          case 'invalid-email':
            throw Exception('Invalid email address. Please check your email and try again.');
          case 'missing-continue-uri':
            throw Exception('Email verification configuration error. Please contact support.');
          case 'invalid-continue-uri':
            throw Exception('Email verification configuration error. Please contact support.');
          default:
            final errorMsg = e.message ?? 'Unknown error';
            Logger.error('Unexpected Firebase error: $errorMsg', e);
            throw Exception('Failed to send verification email: $errorMsg. Please check your email address and try again.');
        }
      }
      
      // Provide more helpful error message
      final errorString = e.toString();
      if (errorString.contains('network') || errorString.contains('connection')) {
        throw Exception('Network error. Please check your internet connection and try again.');
      }
      
      rethrow;
    }
  }
  
  /// Resend email verification
  Future<void> resendVerificationEmail() async {
    return sendEmailVerification();
  }
  
  /// Reload current user to refresh email verification status
  Future<void> reloadUser() async {
    try {
      final user = currentUser;
      if (user != null) {
        await user.reload();
      }
    } catch (e, stack) {
      Logger.error('Reload user failed', e, stack);
      rethrow;
    }
  }
  
  /// Check if current user's email is verified
  Future<bool> checkEmailVerification() async {
    try {
      await reloadUser();
      final user = currentUser;
      return user?.emailVerified ?? false;
    } catch (e, stack) {
      Logger.error('Check email verification failed', e, stack);
      return false;
    }
  }
  
  /// Get current user's email (masked for privacy)
  String? getCurrentUserEmail() {
    final user = currentUser;
    if (user?.email == null) return null;
    
    final email = user!.email!;
    final parts = email.split('@');
    if (parts.length != 2) return email;
    
    final localPart = parts[0];
    final domain = parts[1];
    
    // Mask local part: show first 2 chars and last char, mask the rest
    if (localPart.length <= 3) {
      return email; // Too short to mask meaningfully
    }
    
    final maskedLocal = '${localPart.substring(0, 2)}${'*' * (localPart.length - 3)}${localPart.substring(localPart.length - 1)}';
    return '$maskedLocal@$domain';
  }
  
  /// Get current user's full email (unmasked - use with caution)
  String? getCurrentUserEmailFull() {
    return currentUser?.email;
  }
}







