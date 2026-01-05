import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/design_system.dart';
import '../../services/profile_picture_service.dart';
import '../../features/profile/profile_repository.dart';
import '../../features/auth/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Modal dialog for changing profile picture (Google-style)
/// Shows options: Upload from gallery, Take photo, Remove photo (if exists)
class ProfilePictureEditor extends ConsumerStatefulWidget {
  final String? currentPhotoUrl;
  final bool isGoogleAccount;

  const ProfilePictureEditor({
    super.key,
    this.currentPhotoUrl,
    required this.isGoogleAccount,
  });

  @override
  ConsumerState<ProfilePictureEditor> createState() => _ProfilePictureEditorState();
}

/// Detect image format from bytes (JPEG, PNG, or WebP)
String _detectImageFormat(Uint8List bytes) {
  if (bytes.length < 4) return 'image/jpeg'; // Default fallback
  
  // Check magic numbers
  // JPEG: FF D8 FF
  if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  // PNG: 89 50 4E 47
  if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
    return 'image/png';
  }
  // WebP: RIFF...WEBP
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
      bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
    return 'image/webp';
  }
  
  // Default to JPEG if unknown
  return 'image/jpeg';
}

/// Validate that bytes are actually valid image data
bool _isValidImageBytes(Uint8List bytes) {
  if (bytes.length < 4) return false;
  
  // Check for JPEG
  if (bytes[0] == 0xFF && bytes[1] == 0xD8) return true;
  
  // Check for PNG
  if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) return true;
  
  // Check for WebP
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
      bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) return true;
  
  // Check for GIF
  if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) return true;
  
  return false;
}

class _ProfilePictureEditorState extends ConsumerState<ProfilePictureEditor> {
  bool _isUploading = false;

  Future<void> _pickAndUploadProfilePicture(ImageSource source) async {
    try {
      // Request permissions (mobile only)
      if (!kIsWeb) {
        if (source == ImageSource.camera) {
          final status = await Permission.camera.request();
          if (status.isDenied) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Camera permission is required')),
              );
            }
            return;
          }
        } else {
          final status = await Permission.photos.request();
          if (status.isDenied) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Photo library permission is required')),
              );
            }
            return;
          }
        }
      }

      // Pick image with max dimensions to ensure valid encoding
      final XFile? pickedImage = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85, // Lower quality for better compatibility
        maxWidth: 1024, // Limit size to ensure valid encoding
        maxHeight: 1024,
      );

      if (pickedImage == null || !mounted) return;

      setState(() => _isUploading = true);

      final pictureService = ref.read(profilePictureServiceProvider);
      final profileRepo = ref.read(profileRepositoryProvider);

      String photoUrl;
      if (kIsWeb) {
        final bytes = await pickedImage.readAsBytes();
        
        // Validate that bytes are actually valid image data
        if (bytes.isEmpty) {
          throw Exception('Image file is empty');
        }
        
        // Check if bytes start with valid image magic numbers
        final isValidImage = _isValidImageBytes(bytes);
        if (!isValidImage) {
          debugPrint('⚠️ ProfilePictureEditor: Invalid image bytes detected, but proceeding with upload');
        }
        
        // Detect image format from bytes
        final format = _detectImageFormat(bytes);
        debugPrint('📸 ProfilePictureEditor: Detected image format: $format, size: ${bytes.length} bytes');
        debugPrint('📸 ProfilePictureEditor: First 10 bytes: ${bytes.take(10).map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');
        
        photoUrl = await pictureService.uploadProfilePictureBytes(bytes, format: format);
      } else {
        photoUrl = await pictureService.uploadProfilePicture(File(pickedImage.path));
      }

      // Update profile with new photo URL
      final user = ref.read(currentUserProvider);
      if (user == null) throw Exception('Not authenticated');

      final currentProfile = await profileRepo.getProfile();
      final updatedProfile = currentProfile?.copyWith(
        profilePictureUrl: photoUrl,
        updatedAt: DateTime.now(),
      ) ?? (throw Exception('Profile not found'));

      await profileRepo.saveProfile(updatedProfile);
      debugPrint('✅ ProfilePictureEditor: Profile saved with photoUrl: $photoUrl');

      // Wait for Firebase Storage to process the file and make it accessible
      // This is important as sometimes the file isn't immediately available after upload
      await Future.delayed(const Duration(milliseconds: 1000));

      // Force refresh the provider to get fresh data
      ref.invalidate(currentProfileProvider);
      debugPrint('🔄 ProfilePictureEditor: Provider invalidated');
      
      // Wait for provider to reload to ensure data is fresh
      final refreshedProfile = await ref.read(currentProfileProvider.future);
      debugPrint('🔄 ProfilePictureEditor: Profile reloaded, photoUrl: ${refreshedProfile?.profilePictureUrl}');
      
      // Verify the photo URL was saved
      if (refreshedProfile?.profilePictureUrl != photoUrl) {
        debugPrint('⚠️ ProfilePictureEditor: Photo URL mismatch! Expected: $photoUrl, Got: ${refreshedProfile?.profilePictureUrl}');
        // Retry with explicit update
        await profileRepo.updateProfilePictureUrl(photoUrl);
        await Future.delayed(const Duration(milliseconds: 300));
        ref.invalidate(currentProfileProvider);
        final retryProfile = await ref.read(currentProfileProvider.future);
        debugPrint('🔄 ProfilePictureEditor: After retry, photoUrl: ${retryProfile?.profilePictureUrl}');
        
        // If still doesn't match, log the actual profile data
        if (retryProfile?.profilePictureUrl != photoUrl) {
          debugPrint('⚠️ ProfilePictureEditor: Profile photoUrl still doesn\'t match after retry!');
          debugPrint('  Expected: $photoUrl');
          debugPrint('  Got: ${retryProfile?.profilePictureUrl}');
          debugPrint('  Profile data: ${retryProfile?.toJson()}');
        }
      } else {
        debugPrint('✅ ProfilePictureEditor: Photo URL verified - matches saved value');
      }

      if (mounted) {
        Navigator.of(context).pop(photoUrl); // Return new photo URL
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _removeProfilePicture() async {
    try {
      if (!mounted) return;

      // Show confirmation dialog
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remove Profile Picture'),
          content: const Text('Are you sure you want to remove your profile picture?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      setState(() => _isUploading = true);

      final pictureService = ref.read(profilePictureServiceProvider);
      final profileRepo = ref.read(profileRepositoryProvider);

      // Delete from storage
      await pictureService.deleteProfilePicture();

      // Update profile
      final currentProfile = await profileRepo.getProfile();
      if (currentProfile != null) {
        final updatedProfile = currentProfile.copyWith(
          profilePictureUrl: null,
          updatedAt: DateTime.now(),
        );
        await profileRepo.saveProfile(updatedProfile);
      }

      // Invalidate provider to refresh
      ref.invalidate(currentProfileProvider);

      if (mounted) {
        Navigator.of(context).pop(null); // Return null to indicate removal
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture removed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              'Change Profile Picture',
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // Options
            if (_isUploading)
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(),
              )
            else ...[
              // Upload from Gallery
              _buildOption(
                icon: Icons.photo_library,
                title: 'Upload from Gallery',
                onTap: () => _pickAndUploadProfilePicture(ImageSource.gallery),
              ),
              const SizedBox(height: 12),

              // Take Photo
              if (!kIsWeb)
                _buildOption(
                  icon: Icons.camera_alt,
                  title: 'Take Photo',
                  onTap: () => _pickAndUploadProfilePicture(ImageSource.camera),
                ),
              if (!kIsWeb) const SizedBox(height: 12),

              // Remove Photo (only if photo exists and not Google account)
              if (widget.currentPhotoUrl != null && !widget.isGoogleAccount)
                _buildOption(
                  icon: Icons.delete,
                  title: 'Remove Photo',
                  onTap: _removeProfilePicture,
                  isDestructive: true,
                ),
            ],

            const SizedBox(height: 24),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: MetanoiaDesignSystem.textPrimary,
                  side: BorderSide(color: MetanoiaDesignSystem.borderLight),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: MetanoiaDesignSystem.borderLight),
          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive
                  ? Colors.red
                  : MetanoiaDesignSystem.textPrimary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: MetanoiaDesignSystem.bodyLarge.copyWith(
                  color: isDestructive
                      ? Colors.red
                      : MetanoiaDesignSystem.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: MetanoiaDesignSystem.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
