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
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (backgroundColor ?? MetanoiaDesignSystem.accentTeal).withOpacity(0.3),
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: profilePictureUrl!,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            httpHeaders: {
              // Add headers to help with CORS
              'Referer': 'https://www.google.com/',
            },
            placeholder: (context, url) {
              debugPrint('🖼️ ProfileAvatar: Loading image from: $url');
              return _buildInitialsAvatar();
            },
            errorWidget: (context, url, error) {
              debugPrint('🖼️ ProfileAvatar: ERROR loading image from: $url');
              debugPrint('🖼️ ProfileAvatar: Error type: ${error.runtimeType}');
              debugPrint('🖼️ ProfileAvatar: Error details: $error');
              // On error, show initials - don't try fallback as it creates recursion
              return _buildInitialsAvatar();
            },
            // Use URL as cache key
            cacheKey: profilePictureUrl,
            // Force fresh load when URL changes
            useOldImageOnUrlChange: false,
            maxWidthDiskCache: (radius * 2 * 2).toInt(), // 2x for retina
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
