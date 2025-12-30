import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import 'voice_note_flow_page.dart';
import 'reflection_from_document_page.dart';
import 'widgets/document_source_selector.dart';

/// How would you like to begin? - Reflection input method selection page
class ReflectionInputMethodPage extends ConsumerWidget {
  const ReflectionInputMethodPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GradientScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.close,
            color: MetanoiaDesignSystem.textOnLight,
          ),
          onPressed: () => context.go('/'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'How would you like to begin?',
                style: MetanoiaDesignSystem.displaySmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                  fontWeight: MetanoiaDesignSystem.bold,
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingSM),
              Text(
                'Choose your preferred input method',
                style: MetanoiaDesignSystem.bodyLarge.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingXXL),
              
              // Option 1: Speak your reflection
              _buildOptionCard(
                context: context,
                icon: Icons.mic,
                iconColor: Colors.red.shade400,
                title: 'Speak your reflection',
                subtitle: 'Voice capture for natural flow',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VoiceNoteFlowPage(),
                    ),
                  );
                },
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              
              // Option 2: Add a photo
              _buildPhotoOption(context),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              
              // Option 3: Upload a document
              _buildOptionCard(
                context: context,
                icon: Icons.upload_file,
                iconColor: MetanoiaDesignSystem.accentTeal,
                title: 'Upload a document',
                subtitle: 'PDF',
                onTap: () {
                  DocumentSourceSelector.show(
                    context,
                    onTakePhoto: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReflectionFromDocumentPage(
                            sourceType: 'camera',
                          ),
                        ),
                      );
                    },
                    onChooseGallery: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReflectionFromDocumentPage(
                            sourceType: 'gallery',
                          ),
                        ),
                      );
                    },
                    onUploadDocument: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReflectionFromDocumentPage(
                            sourceType: 'document',
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              
              // Option 4: Write your thoughts
              _buildOptionCard(
                context: context,
                icon: Icons.edit,
                iconColor: MetanoiaDesignSystem.accentBlue,
                title: 'Write your thoughts',
                subtitle: 'Type directly into the app',
                onTap: () => context.go('/reflections/new'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: MetanoiaDesignSystem.translucentCardDecoration,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
        child: Padding(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Row(
            children: [
              // Icon
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 32,
                ),
              ),
              SizedBox(width: MetanoiaDesignSystem.spacingMD),
              
              // Text
              Expanded(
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
                      subtitle,
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoOption(BuildContext context) {
    return Container(
      decoration: MetanoiaDesignSystem.translucentCardDecoration,
      child: Padding(
        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon
                Container(
                  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade400.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  ),
                  child: Icon(
                    Icons.photo_library,
                    color: Colors.purple.shade400,
                    size: 32,
                  ),
                ),
                SizedBox(width: MetanoiaDesignSystem.spacingMD),
                
                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add a photo',
                        style: MetanoiaDesignSystem.titleMedium.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                          fontWeight: MetanoiaDesignSystem.semiBold,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingXS),
                      Text(
                        'Capture or upload visual context',
                        style: MetanoiaDesignSystem.bodySmall.copyWith(
                          color: MetanoiaDesignSystem.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            
            // Sub-options: Take Photo and Library
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReflectionFromDocumentPage(
                            sourceType: 'camera',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.camera_alt,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                    label: Text(
                      'Take Photo',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: MetanoiaDesignSystem.borderLight),
                      padding: EdgeInsets.symmetric(
                        vertical: MetanoiaDesignSystem.spacingMD,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: MetanoiaDesignSystem.spacingMD),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReflectionFromDocumentPage(
                            sourceType: 'gallery',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.photo,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                    label: Text(
                      'Library',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: MetanoiaDesignSystem.borderLight),
                      padding: EdgeInsets.symmetric(
                        vertical: MetanoiaDesignSystem.spacingMD,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



