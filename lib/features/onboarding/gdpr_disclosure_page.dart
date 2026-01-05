import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../core/design_system.dart';
import '../settings/privacy_policy_page.dart';

/// GDPR Disclosure page shown during onboarding
/// 
/// This is an informational disclosure (Option B approach) that provides
/// transparency about data protection and GDPR rights. Users can acknowledge
/// with a checkbox, but can proceed regardless.
class GdprDisclosurePage extends StatefulWidget {
  final void Function(bool acknowledged)? onContinue;
  
  const GdprDisclosurePage({
    super.key,
    this.onContinue,
  });
  
  @override
  State<GdprDisclosurePage> createState() => _GdprDisclosurePageState();
}

class _GdprDisclosurePageState extends State<GdprDisclosurePage> {
  bool _acknowledged = false;
  
  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.shield,
                    size: 48,
                    color: MetanoiaDesignSystem.accentTeal,
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingMD),
                  Expanded(
                    child: Text(
                      'Data Protection & Privacy',
                      style: MetanoiaDesignSystem.headlineMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingXL),
              
              // Introduction
              Text(
                'We take your privacy seriously. This app is designed for NHS clinicians and complies with UK GDPR and NHS Information Governance requirements.',
                style: MetanoiaDesignSystem.bodyLarge.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              
              // Key Points
              _buildSection(
                context,
                'Your Data Rights',
                '• Right to access your data (via Export)\n'
                '• Right to rectification (edit anytime)\n'
                '• Right to erasure (delete account in Settings)\n'
                '• Right to data portability (export to markdown)\n'
                '• Right to object (opt out of analytics)',
              ),
              
              _buildSection(
                context,
                'What We Collect',
                '• Your name and GMC number\n'
                '• Your reflections and CPD records\n'
                '• Authentication data (email, encrypted password)\n'
                '• Year configurations and appraiser details',
              ),
              
              _buildSection(
                context,
                'What We DON\'T Collect',
                '• Patient names or identifiers\n'
                '• NHS numbers or hospital numbers\n'
                '• Patient contact details or clinical records\n'
                '• Location tracking or device information',
              ),
              
              _buildSection(
                context,
                'Data Storage & Security',
                '• Data stored in Google Cloud Firestore (UK/EU region)\n'
                '• Encrypted in transit (TLS 1.3) and at rest\n'
                '• Backed up automatically with 30-day retention\n'
                '• Access controlled by Firebase Authentication\n'
                '• Per-user data isolation enforced by security rules',
              ),
              
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              
              // Privacy Policy Link
              Card(
                color: MetanoiaDesignSystem.surfaceDark.withOpacity(0.3),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PrivacyPolicyPage(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                    child: Row(
                      children: [
                        Icon(
                          Icons.privacy_tip,
                          color: MetanoiaDesignSystem.accentTeal,
                        ),
                        SizedBox(width: MetanoiaDesignSystem.spacingMD),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Full Privacy Policy',
                                style: MetanoiaDesignSystem.titleSmall.copyWith(
                                  color: MetanoiaDesignSystem.textPrimary,
                                  fontWeight: MetanoiaDesignSystem.semiBold,
                                ),
                              ),
                              SizedBox(height: MetanoiaDesignSystem.spacingXS),
                              Text(
                                'View complete privacy policy and data protection details',
                                style: MetanoiaDesignSystem.bodySmall.copyWith(
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: MetanoiaDesignSystem.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: MetanoiaDesignSystem.spacingXL),
              
              // Acknowledgment Checkbox (Optional)
              Card(
                color: MetanoiaDesignSystem.surfaceDark.withOpacity(0.3),
                child: CheckboxListTile(
                  value: _acknowledged,
                  onChanged: (value) {
                    setState(() {
                      _acknowledged = value ?? false;
                    });
                  },
                  title: Text(
                    'I understand the privacy policy',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                  activeColor: MetanoiaDesignSystem.accentTeal,
                  checkColor: MetanoiaDesignSystem.textOnLight,
                ),
              ),
              
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              
              // Continue Button (Always Enabled)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    widget.onContinue?.call(_acknowledged);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: MetanoiaDesignSystem.accentTeal,
                    foregroundColor: MetanoiaDesignSystem.textOnLight,
                    padding: EdgeInsets.symmetric(
                      vertical: MetanoiaDesignSystem.spacingMD,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        MetanoiaDesignSystem.radiusMD,
                      ),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: MetanoiaDesignSystem.labelLarge.copyWith(
                      color: MetanoiaDesignSystem.textOnLight,
                      fontWeight: MetanoiaDesignSystem.semiBold,
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              
              // Note
              Text(
                'You can view the privacy policy anytime from Settings.',
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: MetanoiaDesignSystem.titleMedium.copyWith(
              color: MetanoiaDesignSystem.textPrimary,
              fontWeight: MetanoiaDesignSystem.semiBold,
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingXS),
          Text(
            content,
            style: MetanoiaDesignSystem.bodyMedium.copyWith(
              color: MetanoiaDesignSystem.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
  
  /// Get the acknowledgment status
  bool get acknowledged => _acknowledged;
}
