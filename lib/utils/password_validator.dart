/// Password strength levels
enum PasswordStrength {
  weak,
  medium,
  strong,
}

/// Validation result containing all validation information
class ValidationResult {
  final bool isValid;
  final PasswordStrength strength;
  final List<String> missingRequirements;
  final int strengthScore;
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasSpecialChar;

  ValidationResult({
    required this.isValid,
    required this.strength,
    required this.missingRequirements,
    required this.strengthScore,
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasNumber,
    required this.hasSpecialChar,
  });
}

/// Password validation utility with strength scoring
class PasswordValidator {

  /// Minimum password length required
  static const int minLength = 8;

  /// Validate password and return detailed result
  static ValidationResult validate(String password) {
    if (password.isEmpty) {
      return ValidationResult(
        isValid: false,
        strength: PasswordStrength.weak,
        missingRequirements: ['Password is required'],
        strengthScore: 0,
        hasMinLength: false,
        hasUppercase: false,
        hasLowercase: false,
        hasNumber: false,
        hasSpecialChar: false,
      );
    }

    final hasMinLength = password.length >= minLength;
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasLowercase = password.contains(RegExp(r'[a-z]'));
    final hasNumber = password.contains(RegExp(r'[0-9]'));
    final hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    // Build list of missing requirements
    final missingRequirements = <String>[];
    if (!hasMinLength) {
      missingRequirements.add('At least $minLength characters');
    }
    if (!hasUppercase) {
      missingRequirements.add('One uppercase letter');
    }
    if (!hasLowercase) {
      missingRequirements.add('One lowercase letter');
    }

    // Calculate strength score (0-100)
    int score = 0;
    if (hasMinLength) score += 30;
    if (hasUppercase) score += 20;
    if (hasLowercase) score += 20;
    if (hasNumber) score += 15;
    if (hasSpecialChar) score += 15;

    // Additional points for length beyond minimum
    if (password.length >= 12) score += 5;
    if (password.length >= 16) score += 5;

    // Determine strength level
    PasswordStrength strength;
    if (score < 50) {
      strength = PasswordStrength.weak;
    } else if (score < 75) {
      strength = PasswordStrength.medium;
    } else {
      strength = PasswordStrength.strong;
    }

    // Password is valid if it meets mandatory requirements
    final isValid = hasMinLength && hasUppercase && hasLowercase;

    return ValidationResult(
      isValid: isValid,
      strength: strength,
      missingRequirements: missingRequirements,
      strengthScore: score.clamp(0, 100),
      hasMinLength: hasMinLength,
      hasUppercase: hasUppercase,
      hasLowercase: hasLowercase,
      hasNumber: hasNumber,
      hasSpecialChar: hasSpecialChar,
    );
  }

  /// Get user-friendly error message for password validation
  static String? getErrorMessage(ValidationResult result) {
    if (result.isValid) return null;

    if (result.missingRequirements.isEmpty) {
      return 'Password does not meet requirements';
    }

    if (result.missingRequirements.length == 1) {
      return 'Password must contain ${result.missingRequirements.first}';
    }

    return 'Password must contain:\n${result.missingRequirements.map((r) => '• $r').join('\n')}';
  }
}
