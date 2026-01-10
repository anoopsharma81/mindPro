import 'package:flutter/material.dart';
import '../utils/password_validator.dart';

/// Widget that displays password strength visually
class PasswordStrengthIndicator extends StatelessWidget {
  final String password;
  final ValidationResult? validationResult;

  const PasswordStrengthIndicator({
    super.key,
    required this.password,
    this.validationResult,
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) {
      return const SizedBox.shrink();
    }

    final result = validationResult ?? PasswordValidator.validate(password);
    final textColor = const Color(0xFFF5F3F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Strength bar
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: result.strengthScore / 100,
                  backgroundColor: textColor.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getStrengthColor(result.strength),
                  ),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _getStrengthText(result.strength),
              style: TextStyle(
                color: _getStrengthColor(result.strength),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Requirements checklist
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _RequirementItem(
              met: result.hasMinLength,
              text: '8+ characters',
              textColor: textColor,
            ),
            _RequirementItem(
              met: result.hasUppercase,
              text: 'Uppercase',
              textColor: textColor,
            ),
            _RequirementItem(
              met: result.hasLowercase,
              text: 'Lowercase',
              textColor: textColor,
            ),
            if (result.hasNumber)
              _RequirementItem(
                met: true,
                text: 'Number',
                textColor: textColor,
              ),
            if (result.hasSpecialChar)
              _RequirementItem(
                met: true,
                text: 'Special char',
                textColor: textColor,
              ),
          ],
        ),
      ],
    );
  }

  Color _getStrengthColor(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.weak:
        return Colors.red;
      case PasswordStrength.medium:
        return Colors.orange;
      case PasswordStrength.strong:
        return Colors.green;
    }
  }

  String _getStrengthText(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.medium:
        return 'Medium';
      case PasswordStrength.strong:
        return 'Strong';
    }
  }
}

class _RequirementItem extends StatelessWidget {
  final bool met;
  final String text;
  final Color textColor;

  const _RequirementItem({
    required this.met,
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle : Icons.circle_outlined,
          size: 16,
          color: met ? Colors.green : textColor.withOpacity(0.5),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: met ? Colors.green : textColor.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
