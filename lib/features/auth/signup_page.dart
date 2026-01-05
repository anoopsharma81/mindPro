import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'auth_provider.dart';
import '../profile/profile_model.dart';
import '../profile/profile_repository.dart';
import '../../shared/widgets/gradient_scaffold.dart';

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
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }
  
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final authService = ref.read(authServiceProvider);
      final userCredential = await authService.signUpWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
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
        // New accounts should go to onboarding (which includes GDPR disclosure)
        // Don't rely on router redirect - go directly to onboarding
        context.go('/onboarding');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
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
      if (userCredential?.user != null) {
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!value.contains('@')) {
                        return 'Please enter a valid email';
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
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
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
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Error message
                  if (_errorMessage != null) ...[
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Sign up button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonBackgroundColor,
                      foregroundColor: textColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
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




