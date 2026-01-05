import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'auth_provider.dart';
import '../profile/profile_model.dart';
import '../profile/profile_repository.dart';
import '../../core/design_system.dart';
import '../../shared/widgets/gradient_background.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  
  Future<void> _showForgotPasswordDialog() async {
    final emailController = TextEditingController(text: _emailController.text);
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.surfaceDark,
        title: Text(
          'Reset Password',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Enter your email address and we\'ll send you a link to reset your password.',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            TextField(
              controller: emailController,
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  borderSide: BorderSide(
                    color: MetanoiaDesignSystem.primary,
                    width: 2,
                  ),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: MetanoiaDesignSystem.accentTeal,
              foregroundColor: MetanoiaDesignSystem.textOnLight,
            ),
            child: Text(
              'Send Reset Link',
              style: MetanoiaDesignSystem.labelMedium.copyWith(
                color: MetanoiaDesignSystem.textOnLight,
              ),
            ),
          ),
        ],
      ),
    );
    
    if (result == true && emailController.text.isNotEmpty) {
      await _sendPasswordReset(emailController.text.trim());
    }
  }
  
  Future<void> _sendPasswordReset(String email) async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.sendPasswordResetEmail(email);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Password reset email sent! Please check your inbox.',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textOnLight,
              ),
            ),
            backgroundColor: MetanoiaDesignSystem.accentTeal,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.startsWith('Exception: ')) {
          errorMsg = errorMsg.substring(11);
        }
        errorMsg = errorMsg.replaceAll(RegExp(r'\[firebase_auth/[^\]]+\]\s*'), '');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMsg.trim(),
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textOnLight,
              ),
            ),
            backgroundColor: MetanoiaDesignSystem.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
  
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (mounted) {
        context.go('/');
      }
    } catch (e) {
      // Extract user-friendly error message
      String errorMsg = e.toString();
      
      // Remove "Exception: " prefix if present
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      
      // Remove Firebase error code prefixes for cleaner display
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
  
  Future<void> _signInWithOAuth(String provider) async {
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
      
      // Ensure profile exists for OAuth users
      if (userCredential?.user != null) {
        final profileRepo = ref.read(profileRepositoryProvider);
        final existingProfile = await profileRepo.getProfile();
        
        if (existingProfile == null) {
          // Create profile for new OAuth user
          final displayName = userCredential.user!.displayName ?? 
                             userCredential.user!.email?.split('@')[0] ?? 
                             'User';
          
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
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '${provider.capitalize()} Sign-In failed. Please try again.';
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${provider.capitalize()} Sign-In error: ${e.toString()}'),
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
    return Scaffold(
      body: GradientBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Metanoia Logo
                    _MetanoiaLogo(textColor: MetanoiaDesignSystem.textPrimary),
                    SizedBox(height: MetanoiaDesignSystem.spacingLG),
                    Text(
                      'Metanoia',
                      style: MetanoiaDesignSystem.headlineMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.bold,
                        letterSpacing: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    Text(
                      'Reflective intelligence',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingXXL),
                  
                    // Email field
                    TextFormField(
                      controller: _emailController,
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Email',
                        labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          borderSide: BorderSide(
                            color: MetanoiaDesignSystem.primary,
                            width: 2,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.email,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: MetanoiaDesignSystem.spacingMD,
                          vertical: MetanoiaDesignSystem.spacingMD,
                        ),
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
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    
                    // Password field
                    TextFormField(
                      controller: _passwordController,
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          borderSide: BorderSide(
                            color: MetanoiaDesignSystem.primary,
                            width: 2,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.lock,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: MetanoiaDesignSystem.spacingMD,
                          vertical: MetanoiaDesignSystem.spacingMD,
                        ),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    
                    // Forgot password link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading ? null : _showForgotPasswordDialog,
                        child: Text(
                          'Forgot Password?',
                          style: MetanoiaDesignSystem.bodySmall.copyWith(
                            color: MetanoiaDesignSystem.accentTeal,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                  
                    // Error message
                    if (_errorMessage != null) ...[
                      Container(
                        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                        decoration: BoxDecoration(
                          color: MetanoiaDesignSystem.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          border: Border.all(
                            color: MetanoiaDesignSystem.error.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            color: MetanoiaDesignSystem.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    ],
                    
                    // Sign in button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _signIn,
                      style: MetanoiaDesignSystem.primaryButtonStyle.copyWith(
                        backgroundColor: WidgetStateProperty.all(MetanoiaDesignSystem.primary),
                        foregroundColor: WidgetStateProperty.all(MetanoiaDesignSystem.textOnDark),
                        padding: WidgetStateProperty.all(
                          EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingMD),
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  MetanoiaDesignSystem.textPrimary,
                                ),
                              ),
                            )
                          : Text(
                              'Sign In',
                              style: MetanoiaDesignSystem.labelLarge.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                    ),
                    
                    // Divider
                    SizedBox(height: MetanoiaDesignSystem.spacingLG),
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: MetanoiaDesignSystem.border),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MetanoiaDesignSystem.spacingMD,
                          ),
                          child: Text(
                            'OR',
                            style: MetanoiaDesignSystem.bodySmall.copyWith(
                              color: MetanoiaDesignSystem.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: MetanoiaDesignSystem.border),
                        ),
                      ],
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingLG),
                    
                    // OAuth Sign-In Buttons
                    // Google Sign-In
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : () => _signInWithOAuth('google'),
                      icon: Icon(
                        Icons.login,
                        size: 20,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                      label: Text(
                        'Continue with Google',
                        style: MetanoiaDesignSystem.labelMedium.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                      style: MetanoiaDesignSystem.secondaryButtonStyle.copyWith(
                        side: WidgetStateProperty.all(
                          BorderSide(color: MetanoiaDesignSystem.borderDark),
                        ),
                        padding: WidgetStateProperty.all(
                          EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingMD - 2),
                        ),
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    
                    // Apple Sign-In (iOS/macOS only - hidden on web)
                    if (!kIsWeb)
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : () => _signInWithOAuth('apple'),
                        icon: Icon(
                          Icons.apple,
                          size: 20,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        label: Text(
                          'Continue with Apple',
                          style: MetanoiaDesignSystem.labelMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                        style: MetanoiaDesignSystem.secondaryButtonStyle.copyWith(
                          side: WidgetStateProperty.all(
                            BorderSide(color: MetanoiaDesignSystem.borderDark),
                          ),
                          padding: WidgetStateProperty.all(
                            EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingMD - 2),
                          ),
                        ),
                      ),
                    
                    SizedBox(height: MetanoiaDesignSystem.spacingLG),
                    
                    // Sign up link
                    TextButton(
                      onPressed: () => context.go('/signup'),
                      child: Text(
                        'Don\'t have an account? Sign up',
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Creative Metanoia Logo Widget
/// Represents reflection, transformation, and intelligence
class _MetanoiaLogo extends StatelessWidget {
  final Color textColor;
  
  const _MetanoiaLogo({required this.textColor});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow circle
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  textColor.withOpacity(0.15),
                  textColor.withOpacity(0.05),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
            ),
          ),
          // Main circle with gradient border
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  textColor.withOpacity(0.25),
                  textColor.withOpacity(0.1),
                ],
              ),
              border: Border.all(
                color: textColor.withOpacity(0.4),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: textColor.withOpacity(0.15),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Brain icon at top (thinking/reflection)
                Positioned(
                  top: 18,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: textColor.withOpacity(0.15),
                      boxShadow: [
                        BoxShadow(
                          color: textColor.withOpacity(0.2),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.psychology,
                      color: textColor,
                      size: 24,
                    ),
                  ),
                ),
                // Stylized "M" letter (Metanoia)
                Positioned(
                  bottom: 22,
                  child: Text(
                    'M',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: -1,
                      shadows: [
                        Shadow(
                          color: textColor.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                // Reflection indicator (horizontal line)
                Positioned(
                  left: 25,
                  right: 25,
                  bottom: 30,
                  child: Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          textColor.withOpacity(0.3),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Accent dots (decorative)
          Positioned(
            left: 15,
            top: 45,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: textColor.withOpacity(0.4),
              ),
            ),
          ),
          Positioned(
            right: 15,
            top: 45,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: textColor.withOpacity(0.4),
              ),
            ),
          ),
        ],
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
