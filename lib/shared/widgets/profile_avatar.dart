import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/design_system.dart';

/// Reusable profile avatar widget that shows profile picture or initials
class ProfileAvatar extends StatelessWidget {
  final String? profilePictureUrl;
  final String displayName;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final Uint8List? preloadedBytes;

  const ProfileAvatar({
    super.key,
    this.profilePictureUrl,
    required this.displayName,
    this.radius = 18,
    this.backgroundColor,
    this.textColor,
    this.preloadedBytes,
  });

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  /// Build image widget for Google photos with better error handling
  Widget _buildGooglePhotoImage(String url) {
    return Image.network(
      url,
      width: radius * 2,
      height: radius * 2,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return _buildInitialsAvatar();
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('🖼️ ProfileAvatar: ERROR loading Google photo from: $url');
        debugPrint('🖼️ ProfileAvatar: Error: $error');
        
        // If it's a 429 (rate limit) or other HTTP error, show initials
        // This prevents repeated failed requests
        final errorStr = error.toString();
        if (errorStr.contains('429') || errorStr.contains('statusCode')) {
          debugPrint('🖼️ ProfileAvatar: Rate limited or HTTP error - showing initials instead');
        }
        
        return _buildInitialsAvatar();
      },
      // Don't add headers for Google photos - let browser handle it
      headers: const {},
      // Add cache control to reduce requests
      cacheWidth: (radius * 2).toInt(),
      cacheHeight: (radius * 2).toInt(),
    );
  }

  Widget _buildInitialsAvatar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            backgroundColor ?? MetanoiaDesignSystem.accentTeal,
            const Color(0xFF00CED1), // Cyan
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _getInitials(displayName),
          style: TextStyle(
            fontSize: radius * 0.6,
            fontWeight: FontWeight.bold,
            color: textColor ?? Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Debug logging
    if (profilePictureUrl != null && profilePictureUrl!.isNotEmpty) {
      debugPrint('🖼️ ProfileAvatar: Building with photoUrl: $profilePictureUrl');
      debugPrint('🖼️ ProfileAvatar: Display name: $displayName');
      debugPrint('🖼️ ProfileAvatar: Has preloaded bytes: ${preloadedBytes != null}');
    } else {
      debugPrint('🖼️ ProfileAvatar: No photoUrl, showing initials for: $displayName');
    }

    // If we have preloaded bytes, use them directly
    if (preloadedBytes != null) {
      debugPrint('🖼️ ProfileAvatar: Using preloaded bytes');
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: MemoryImage(preloadedBytes!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // If we have a profile picture URL, try to load it
    if (profilePictureUrl != null && profilePictureUrl!.isNotEmpty) {
      final isGooglePhoto = profilePictureUrl!.contains('googleusercontent.com');
      
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (backgroundColor ?? MetanoiaDesignSystem.accentTeal).withOpacity(0.3),
        ),
        child: ClipOval(
          child: isGooglePhoto
              ? _buildGooglePhotoImage(profilePictureUrl!)
              : CachedNetworkImage(
                  imageUrl: profilePictureUrl!,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  placeholder: (context, url) {
                    debugPrint('🖼️ ProfileAvatar: Loading image from: $url');
                    return _buildInitialsAvatar();
                  },
                  errorWidget: (context, url, error) {
                    debugPrint('🖼️ ProfileAvatar: ERROR loading image from: $url');
                    debugPrint('🖼️ ProfileAvatar: Error type: ${error.runtimeType}');
                    debugPrint('🖼️ ProfileAvatar: Error details: $error');
                    return _buildInitialsAvatar();
                  },
                  cacheKey: profilePictureUrl,
                  useOldImageOnUrlChange: false,
                  maxWidthDiskCache: (radius * 2 * 2).toInt(),
                  maxHeightDiskCache: (radius * 2 * 2).toInt(),
                ),
        ),
      );
    }

    // Fallback to initials
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: _buildInitialsAvatar(),
    );
  }
}
