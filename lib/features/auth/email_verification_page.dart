import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_provider.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../core/logger.dart';

// Conditional import for web URL reading
import '../../utils/url_helper_stub.dart'
    if (dart.library.html) '../../utils/url_helper_web.dart' as url_helper;

class EmailVerificationPage extends ConsumerStatefulWidget {
  final GoRouterState? routeState;
  
  const EmailVerificationPage({super.key, this.routeState});

  @override
  ConsumerState<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends ConsumerState<EmailVerificationPage> {
  bool _isChecking = false;
  bool _isResending = false;
  bool _isVerified = false;
  bool _isProcessingLink = false;
  String? _errorMessage;
  String? _successMessage;
  DateTime? _lastResendTime;
  Timer? _autoCheckTimer;
  Timer? _resendCountdownTimer;
  int _resendCountdown = 0;
  bool _showFullEmail = false;
  
  static const Duration _resendCooldown = Duration(minutes: 1);
  static const Duration _autoCheckInterval = Duration(seconds: 3); // Check more frequently
  DateTime? _emailSentTime;
  int _elapsedSeconds = 0;
  Timer? _elapsedTimer;

  @override
  void initState() {
    super.initState();
    // Check for verification code in URL first
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleVerificationLink();
    });
    _checkVerificationStatus();
    _startAutoCheck();
    _startElapsedTimer();
  }
  
  /// Handle email verification link from email (oobCode parameter)
  Future<void> _handleVerificationLink() async {
    // Get URL parameters from route state or current URL
    Uri uri;
    
    // Try route state first (most reliable)
    if (widget.routeState != null && widget.routeState!.uri.hasQuery) {
      uri = widget.routeState!.uri;
      Logger.info('[EmailVerification] Using route state URI: $uri');
    } else if (kIsWeb) {
      // For web, try to get from browser location directly (most reliable)
      try {
        // Use conditional import to access window.location on web
        uri = url_helper.getCurrentBrowserUri();
        Logger.info('[EmailVerification] Browser URI: $uri');
        
        // Fallback to Uri.base if browser URI doesn't work
        if (!uri.hasQuery) {
          uri = Uri.base;
          Logger.info('[EmailVerification] Fallback to Uri.base: $uri');
        }
      } catch (e) {
        Logger.error('[EmailVerification] Error getting browser URI', e);
        uri = Uri.base;
      }
    } else {
      // For mobile, try to get from router state
      final router = GoRouter.of(context);
      uri = Uri.parse(router.routerDelegate.currentConfiguration.uri.toString());
      Logger.info('[EmailVerification] Using router URI: $uri');
    }
    
    // Check if we have verification parameters
    final mode = uri.queryParameters['mode'];
    final oobCode = uri.queryParameters['oobCode'];
    
    Logger.info('[EmailVerification] URL: $uri');
    Logger.info('[EmailVerification] Mode: $mode, oobCode: ${oobCode != null ? 'present (${oobCode.length} chars)' : 'missing'}');
    Logger.info('[EmailVerification] All query params: ${uri.queryParameters}');
    
    if (mode == 'verifyEmail' && oobCode != null && oobCode.isNotEmpty) {
      setState(() {
        _isProcessingLink = true;
        _errorMessage = null;
        _successMessage = 'Verifying your email...';
      });
      
      try {
        // Apply the action code to verify the email
        await FirebaseAuth.instance.applyActionCode(oobCode);
        
        // Reload user to get updated verification status
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await user.reload();
          final updatedUser = FirebaseAuth.instance.currentUser;
          
          if (mounted) {
            if (updatedUser?.emailVerified ?? false) {
              setState(() {
                _isVerified = true;
                _isProcessingLink = false;
                _successMessage = 'Email verified successfully! Redirecting...';
              });
              
              // Wait a moment to show success message
              await Future.delayed(const Duration(seconds: 1));
              
              if (mounted) {
                // Navigate to onboarding
                context.go('/onboarding');
              }
            } else {
              setState(() {
                _isProcessingLink = false;
                _errorMessage = 'Verification failed. Please try resending the email.';
                _successMessage = null;
              });
            }
          }
        }
      } catch (e) {
        if (mounted) {
          String errorMsg = 'Failed to verify email. ';
          if (e is FirebaseAuthException) {
            switch (e.code) {
              case 'expired-action-code':
                errorMsg += 'The verification link has expired. Please request a new one.';
                break;
              case 'invalid-action-code':
                errorMsg += 'The verification link is invalid. Please request a new one.';
                break;
              case 'user-disabled':
                errorMsg += 'This account has been disabled.';
                break;
              case 'user-not-found':
                errorMsg += 'User account not found. Please sign up again.';
                break;
              default:
                errorMsg += e.message ?? 'Please try again.';
            }
          } else {
            errorMsg += 'Please try again.';
          }
          
          setState(() {
            _isProcessingLink = false;
            _errorMessage = errorMsg;
            _successMessage = null;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _autoCheckTimer?.cancel();
    _resendCountdownTimer?.cancel();
    _elapsedTimer?.cancel();
    super.dispose();
  }
  
  void _startElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _emailSentTime != null) {
        setState(() {
          _elapsedSeconds = DateTime.now().difference(_emailSentTime!).inSeconds;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _startAutoCheck() {
    _autoCheckTimer?.cancel();
    _autoCheckTimer = Timer.periodic(_autoCheckInterval, (timer) {
      if (mounted && !_isVerified) {
        _checkVerificationStatus(silent: true);
      } else {
        timer.cancel();
      }
    });
  }

  void _startResendCountdown() {
    _resendCountdownTimer?.cancel();
    _resendCountdown = _resendCooldown.inSeconds;
    _resendCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _resendCountdown--;
        });
        if (_resendCountdown <= 0) {
          timer.cancel();
        }
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _checkVerificationStatus({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isChecking = true;
        _errorMessage = null;
      });
    }

    try {
      final authService = ref.read(authServiceProvider);
      final isVerified = await authService.checkEmailVerification();

      if (mounted) {
        setState(() {
          _isVerified = isVerified;
          _isChecking = false;
        });

        if (isVerified) {
          _autoCheckTimer?.cancel();
          // Show success message briefly, then navigate
          setState(() {
            _successMessage = 'Email verified successfully!';
          });
          
          await Future.delayed(const Duration(seconds: 1));
          
          if (mounted) {
            // Navigate to onboarding
            context.go('/onboarding');
          }
        } else if (!silent) {
          setState(() {
            _errorMessage = null;
          });
        }
      }
    } catch (e) {
      if (mounted && !silent) {
        setState(() {
          _isChecking = false;
          _errorMessage = 'Failed to check verification status. Please try again.';
        });
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    // Check cooldown
    if (_lastResendTime != null) {
      final timeSinceLastResend = DateTime.now().difference(_lastResendTime!);
      if (timeSinceLastResend < _resendCooldown) {
        final remaining = _resendCooldown - timeSinceLastResend;
        final seconds = remaining.inSeconds;
        setState(() {
          _errorMessage = 'Please wait ${seconds}s before requesting another email.';
        });
        return;
      }
    }

    setState(() {
      _isResending = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      await authService.resendVerificationEmail();

      if (mounted) {
        _lastResendTime = DateTime.now();
        _emailSentTime = DateTime.now();
        _elapsedSeconds = 0;
        _startResendCountdown();
        _startElapsedTimer();
        
        setState(() {
          _isResending = false;
          _successMessage = 'Verification email sent! It may take 5-10 minutes to arrive. We\'re checking automatically...';
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.startsWith('Exception: ')) {
          errorMsg = errorMsg.substring(11);
        }
        
        // Provide more helpful error messages
        if (errorMsg.contains('too many')) {
          errorMsg = 'Too many requests. Please wait a few minutes before requesting another email.';
        } else if (errorMsg.contains('network') || errorMsg.contains('connection')) {
          errorMsg = 'Network error. Please check your internet connection and try again.';
        } else if (errorMsg.contains('invalid-email')) {
          errorMsg = 'Invalid email address. Please sign up again with a valid email.';
        }
        
        setState(() {
          _isResending = false;
          _errorMessage = errorMsg;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF0C2F37);
    const textColor = Color(0xFFF5F3F0);
    final authService = ref.read(authServiceProvider);
    final maskedEmail = authService.getCurrentUserEmail() ?? 'your email';
    final fullEmail = authService.getCurrentUserEmailFull() ?? 'your email';
    final displayEmail = _showFullEmail ? fullEmail : maskedEmail;

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Verify Your Email', style: TextStyle(color: textColor)),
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
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icon
                _isProcessingLink
                    ? const SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                        ),
                      )
                    : Icon(
                        _isVerified ? Icons.check_circle : Icons.email_outlined,
                        size: 80,
                        color: _isVerified ? Colors.green : textColor,
                      ),
                const SizedBox(height: 24),

                // Title
                Text(
                  _isProcessingLink
                      ? 'Verifying Email...'
                      : (_isVerified ? 'Email Verified!' : 'Check Your Email'),
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Instructions
                Column(
                  children: [
                    Text(
                      _isProcessingLink
                          ? 'Please wait while we verify your email address...'
                          : (_isVerified
                              ? 'Your email has been verified successfully. You can now access all features.'
                              : 'We\'ve sent a verification email to:'),
                      style: TextStyle(
                        color: textColor.withOpacity(0.9),
                        fontSize: 16,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    // Show elapsed time since email was sent
                    if (!_isVerified && _emailSentTime != null && _elapsedSeconds > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _elapsedSeconds < 300 
                              ? Colors.blue.withOpacity(0.2)
                              : Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _elapsedSeconds < 300 
                                ? Colors.blue.withOpacity(0.3)
                                : Colors.orange.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _elapsedSeconds < 300 ? Icons.access_time : Icons.hourglass_bottom,
                              size: 16,
                              color: _elapsedSeconds < 300 ? Colors.blue : Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _elapsedSeconds < 60
                                  ? 'Email sent ${_elapsedSeconds}s ago'
                                  : 'Email sent ${(_elapsedSeconds / 60).toStringAsFixed(0)}m ago',
                              style: TextStyle(
                                color: _elapsedSeconds < 300 ? Colors.blue : Colors.orange,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_elapsedSeconds > 300) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Emails typically arrive within 5-10 minutes. We\'re checking automatically every few seconds.',
                          style: TextStyle(
                            color: textColor.withOpacity(0.7),
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                    if (!_isVerified && !_isProcessingLink) ...[
                      const SizedBox(height: 8),
                      // Email display with show/hide toggle
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: textColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: textColor.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                displayEmail,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                _showFullEmail ? Icons.visibility_off : Icons.visibility,
                                size: 20,
                                color: textColor.withOpacity(0.7),
                              ),
                              onPressed: () {
                                setState(() {
                                  _showFullEmail = !_showFullEmail;
                                });
                              },
                              tooltip: _showFullEmail ? 'Hide email' : 'Show full email',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Special notice for Yahoo/AOL emails
                      if (fullEmail.toLowerCase().contains('yahoo') || 
                          fullEmail.toLowerCase().contains('aol') ||
                          fullEmail.toLowerCase().contains('ymail')) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, 
                                color: Colors.orange, 
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Yahoo emails may be delayed or go to spam. Check your spam folder carefully.',
                                  style: TextStyle(
                                    color: Colors.orange.shade100,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        'Please click the link in the email to verify your account.',
                        style: TextStyle(
                          color: textColor.withOpacity(0.9),
                          fontSize: 16,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                
                // Troubleshooting tips
                if (!_isVerified && !_isProcessingLink) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: textColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: textColor.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, 
                              color: textColor.withOpacity(0.8), 
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Troubleshooting Tips',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _TroubleshootingTip(
                          text: 'Check your spam/junk folder',
                          textColor: textColor,
                        ),
                        _TroubleshootingTip(
                          text: 'Emails typically arrive within 5-10 minutes (we check automatically)',
                          textColor: textColor,
                        ),
                        _TroubleshootingTip(
                          text: 'Check that the email address is correct',
                          textColor: textColor,
                        ),
                        _TroubleshootingTip(
                          text: 'Some email providers (Yahoo, AOL) may delay delivery',
                          textColor: textColor,
                        ),
                        _TroubleshootingTip(
                          text: 'Check all folders: Inbox, Spam, Junk, Promotions',
                          textColor: textColor,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),

                // Success message
                if (_successMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _successMessage!,
                            style: const TextStyle(color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Error message
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Check verification button
                ElevatedButton.icon(
                  onPressed: (_isChecking || _isVerified || _isProcessingLink)
                      ? null
                      : () => _checkVerificationStatus(),
                  icon: _isChecking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(textColor),
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(_isChecking ? 'Checking...' : 'I\'ve verified my email'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: textColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                  ),
                ),
                const SizedBox(height: 12),

                // Resend email button
                OutlinedButton.icon(
                  onPressed: (_isResending || _resendCountdown > 0 || _isVerified || _isProcessingLink)
                      ? null
                      : _resendVerificationEmail,
                  icon: _isResending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(textColor),
                          ),
                        )
                      : const Icon(Icons.email),
                  label: Text(
                    _resendCountdown > 0
                        ? 'Resend email (${_resendCountdown}s)'
                        : 'Resend verification email',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: textColor.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    disabledForegroundColor: textColor.withOpacity(0.3),
                  ),
                ),
                const SizedBox(height: 24),

                // Help text
                if (!_isVerified && !_isProcessingLink)
                  Text(
                    'Still having trouble? Try resending the email or contact support.',
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                if (!_isVerified && !_isProcessingLink) const SizedBox(height: 16),

                // Manual verification option (for development/testing)
                if (!_isVerified && !_isProcessingLink) ...[
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Development Option',
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'If email verification is not working, you can manually verify in Firebase Console:',
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      // Open Firebase Console in browser
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        final consoleUrl = 'https://console.firebase.google.com/project/mindclon-dev/authentication/users';
                        // Note: Can't directly open URL in Flutter web, so show instructions
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: backgroundColor,
                            title: Text(
                              'Manual Verification',
                              style: TextStyle(color: textColor),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'To manually verify your email:',
                                  style: TextStyle(color: textColor),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '1. Go to Firebase Console',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  '2. Authentication → Users',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  '3. Find your user: ${user.email}',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  '4. Click on the user',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  '5. Click "Verify email" button',
                                  style: TextStyle(color: textColor),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Or click the link below:',
                                  style: TextStyle(color: textColor),
                                ),
                                const SizedBox(height: 8),
                                SelectableText(
                                  consoleUrl,
                                  style: TextStyle(
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text('Close', style: TextStyle(color: textColor)),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text('Open Firebase Console'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textColor,
                      side: BorderSide(color: textColor.withOpacity(0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Change email link
                TextButton(
                  onPressed: () {
                    // Sign out and go back to signup
                    authService.signOut().then((_) {
                      if (mounted) {
                        context.go('/signup');
                      }
                    });
                  },
                  child: Text(
                    'Wrong email? Sign up again',
                    style: TextStyle(
                      color: textColor.withOpacity(0.8),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TroubleshootingTip extends StatelessWidget {
  final String text;
  final Color textColor;

  const _TroubleshootingTip({
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: textColor.withOpacity(0.6),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor.withOpacity(0.8),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
