import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'auth_provider.dart';
import '../profile/profile_model.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../utils/password_validator.dart';
import '../../widgets/password_strength_indicator.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});
  
  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  
  // Rate limiting
  int _signupAttempts = 0;
  DateTime? _lastSignupAttempt;
  static const int _maxAttempts = 5;
  static const Duration _lockoutDuration = Duration(minutes: 15);
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }
  
  // Enhanced email validation regex (RFC 5322 compliant)
  // Using a simpler pattern that avoids single quote issues
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
  );
  
  // Check if rate limited
  bool _isRateLimited() {
    if (_lastSignupAttempt == null) return false;
    final timeSinceLastAttempt = DateTime.now().difference(_lastSignupAttempt!);
    if (timeSinceLastAttempt > _lockoutDuration) {
      // Reset after lockout period
      _signupAttempts = 0;
      _lastSignupAttempt = null;
      return false;
    }
    return _signupAttempts >= _maxAttempts;
  }
  
  // Get remaining lockout time
  Duration? _getRemainingLockoutTime() {
    if (!_isRateLimited() || _lastSignupAttempt == null) return null;
    final elapsed = DateTime.now().difference(_lastSignupAttempt!);
    final remaining = _lockoutDuration - elapsed;
    return remaining.isNegative ? null : remaining;
  }
  
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Check rate limiting
    if (_isRateLimited()) {
      final remaining = _getRemainingLockoutTime();
      if (remaining != null) {
        final minutes = remaining.inMinutes;
        final seconds = remaining.inSeconds % 60;
        setState(() {
          _errorMessage = 'Too many signup attempts. Please wait ${minutes}m ${seconds}s before trying again.';
        });
        return;
      }
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    _lastSignupAttempt = DateTime.now();
    
    try {
      final authService = ref.read(authServiceProvider);
      final userCredential = await authService.signUpWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      // Reset rate limiting on success
      _signupAttempts = 0;
      _lastSignupAttempt = null;
      
      // Send verification email
      if (userCredential.user != null && !userCredential.user!.emailVerified) {
        await authService.sendEmailVerification();
      }
      
      // Create initial profile
      if (userCredential.user != null) {
        final firstName = _firstNameController.text.trim();
        final lastName = _lastNameController.text.trim();
        final displayName = '$firstName $lastName'.trim();
        
        final profile = Profile(
          uid: userCredential.user!.uid,
          displayName: displayName.isNotEmpty ? displayName : firstName.isNotEmpty ? firstName : lastName,
          gmcNumber: '', // GMC number removed from signup
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        final profileRepo = ref.read(profileRepositoryProvider);
        await profileRepo.saveProfile(profile);
      }
      
      if (mounted) {
        // Navigate to email verification page if email not verified
        final user = userCredential.user;
        if (user != null && !user.emailVerified) {
          context.go('/email-verification');
        } else {
          // OAuth users or already verified - go to onboarding
          context.go('/onboarding');
        }
      }
    } catch (e) {
      // Increment failed attempts
      _signupAttempts++;
      
      // Clean error message
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      errorMsg = errorMsg.replaceAll(RegExp(r'\[firebase_auth/[^\]]+\]\s*'), '');
      
      setState(() {
        _errorMessage = errorMsg.trim();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  Future<void> _signUpWithOAuth(String provider) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final authService = ref.read(authServiceProvider);
      UserCredential? userCredential;
      
      switch (provider) {
        case 'google':
          userCredential = await authService.signInWithGoogle();
          break;
        case 'apple':
          userCredential = await authService.signInWithApple();
          break;
        default:
          throw Exception('Unknown provider: $provider');
      }
      
      // Create profile for OAuth users
      if (userCredential != null && userCredential.user != null) {
        final profileRepo = ref.read(profileRepositoryProvider);
        final existingProfile = await profileRepo.getProfile();
        
        if (existingProfile == null) {
          // Extract name from OAuth provider
          String displayName = 'User';
          if (userCredential.user!.displayName != null && userCredential.user!.displayName!.isNotEmpty) {
            displayName = userCredential.user!.displayName!;
          } else if (userCredential.user!.email != null) {
            displayName = userCredential.user!.email!.split('@')[0];
          }
          
          final profile = Profile(
            uid: userCredential.user!.uid,
            displayName: displayName,
            gmcNumber: '',
            defaultYear: DateTime.now().year.toString(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          
          await profileRepo.saveProfile(profile);
        }
      }
      
      if (mounted) {
        // New OAuth accounts should go to onboarding (which includes GDPR disclosure)
        context.go('/onboarding');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '${provider.capitalize()} Sign-Up failed. Please try again.';
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${provider.capitalize()} Sign-Up error: ${e.toString()}'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF0C2F37);
    const textColor = Color(0xFFF5F3F0);
    const buttonBackgroundColor = Colors.black;
    
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Sign Up', style: TextStyle(color: textColor)),
        backgroundColor: backgroundColor,
        iconTheme: const IconThemeData(color: textColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // First Name
                  TextFormField(
                    controller: _firstNameController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'First Name',
                      labelStyle: const TextStyle(color: textColor),
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: textColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: textColor.withOpacity(0.5)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: textColor),
                      ),
                      prefixIcon: const Icon(Icons.person, color: textColor),
                    ),
                    autofillHints: const [AutofillHints.givenName],
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your first name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Last Name
                  TextFormField(
                    controller: _lastNameController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Last Name',
                      labelStyle: const TextStyle(color: textColor),
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: textColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: textColor.withOpacity(0.5)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: textColor),
                      ),
                      prefixIcon: const Icon(Icons.person_outline, color: textColor),
                    ),
                    autofillHints: const [AutofillHints.familyName],
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your last name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Email
                  TextFormField(
                    controller: _emailController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: const TextStyle(color: textColor),
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: textColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: textColor.withOpacity(0.5)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: textColor),
                      ),
                      prefixIcon: const Icon(Icons.email, color: textColor),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      final trimmed = value.trim();
                      if (!_emailRegex.hasMatch(trimmed)) {
                        // Check for common typos
                        if (trimmed.contains('gmial.com')) {
                          return 'Did you mean gmail.com?';
                        }
                        if (trimmed.contains('yaho.com')) {
                          return 'Did you mean yahoo.com?';
                        }
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Password
                  TextFormField(
                    controller: _passwordController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      labelStyle: const TextStyle(color: textColor),
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: textColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: textColor.withOpacity(0.5)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: textColor),
                      ),
                      prefixIcon: const Icon(Icons.lock, color: textColor),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility : Icons.visibility_off,
                          color: textColor.withOpacity(0.7),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    obscureText: _obscurePassword,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (value) {
                      // Trigger validation on change to show strength indicator
                      if (_formKey.currentState != null) {
                        _formKey.currentState!.validate();
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      final result = PasswordValidator.validate(value);
                      if (!result.isValid) {
                        return PasswordValidator.getErrorMessage(result);
                      }
                      return null;
                    },
                  ),
                  // Password strength indicator
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _passwordController.text.isNotEmpty
                        ? Padding(
                            key: const ValueKey('strength-indicator'),
                            padding: const EdgeInsets.only(top: 8),
                            child: PasswordStrengthIndicator(
                              password: _passwordController.text,
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                  const SizedBox(height: 16),
                  
                  // Confirm password
                  TextFormField(
                    controller: _confirmPasswordController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      labelStyle: const TextStyle(color: textColor),
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: textColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: textColor.withOpacity(0.5)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: textColor),
                      ),
                      prefixIcon: const Icon(Icons.lock_outline, color: textColor),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                          color: textColor.withOpacity(0.7),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    obscureText: _obscureConfirmPassword,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Error message
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Sign up button
                  ElevatedButton(
                    onPressed: (_isLoading || _isRateLimited()) ? null : _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonBackgroundColor,
                      foregroundColor: textColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(textColor),
                            ),
                          )
                        : const Text(
                            'Create Account',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: textColor.withOpacity(0.3))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            color: textColor.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: textColor.withOpacity(0.3))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // OAuth Sign-Up Buttons
                  // Google Sign-Up
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : () => _signUpWithOAuth('google'),
                    icon: const Icon(Icons.login, size: 20),
                    label: const Text('Sign up with Google'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textColor,
                      side: BorderSide(color: textColor.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Apple Sign-Up (iOS/macOS only - hidden on web)
                  // Note: Apple Sign-In on web requires complex Apple Developer Console setup
                  // For now, we only show it on native platforms where it works out of the box
                  if (!kIsWeb)
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : () => _signUpWithOAuth('apple'),
                      icon: const Icon(Icons.apple, size: 20),
                      label: const Text('Sign up with Apple'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textColor,
                        side: BorderSide(color: textColor.withOpacity(0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  const SizedBox(height: 16),
                  
                  // Sign in link
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text(
                      'Already have an account? Sign in',
                      style: TextStyle(color: textColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Extension to capitalize first letter
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}




