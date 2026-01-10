import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/auth_provider.dart';
import '../utils/auth_utils.dart';
import 'profile_avatar.dart';

/// Profile popup menu widget matching the design
class ProfilePopupMenu extends ConsumerWidget {
  const ProfilePopupMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentProfileProvider);
    final user = ref.watch(currentUserProvider);
    
    return profileAsync.when(
      data: (profile) => _buildMenu(context, ref, profile, user?.email),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildMenu(BuildContext context, WidgetRef ref, profile, String? email) {
    final user = ref.read(currentUserProvider);
    final isGoogleAccount = user != null && AuthUtils.isGoogleSignIn(user);
    final googlePhotoUrl = AuthUtils.getGooglePhotoUrl(user);
    
    // Priority: Uploaded photo URL (Firebase Storage) > Google photo URL > null
    // Use uploaded photo if available (more reliable, no rate limits)
    // Fall back to Google photo only if no uploaded photo exists
    final photoUrl = profile?.profilePictureUrl != null && profile!.profilePictureUrl!.isNotEmpty
        ? profile.profilePictureUrl
        : (isGoogleAccount && googlePhotoUrl != null ? googlePhotoUrl : null);
    
    final displayName = profile?.displayName ?? 'User';
    
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 320,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Profile Section (clickable to go to profile page)
          InkWell(
            onTap: () {
              Navigator.pop(context);
              context.push('/profile');
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                // Avatar
                ProfileAvatar(
                  key: ValueKey(photoUrl), // Force rebuild when URL changes
                  profilePictureUrl: photoUrl,
                  displayName: displayName,
                  radius: 28,
                  backgroundColor: Colors.blue.shade300,
                  textColor: Colors.white,
                ),
                const SizedBox(width: 16),
                // Name and Email
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),
          
          // Divider
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.grey.shade200,
          ),
          
          // Menu Items
          _MenuItem(
            icon: Icons.emoji_events_outlined,
            title: 'Achievements',
            onTap: () {
              Navigator.pop(context);
              context.push('/achievements');
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          _MenuItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () {
              Navigator.pop(context);
              context.push('/notifications');
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          _MenuItem(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
              context.push('/settings');
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          _MenuItem(
            icon: Icons.download_outlined,
            title: 'Export',
            onTap: () {
              Navigator.pop(context);
              context.push('/export');
            },
          ),
          
          // Divider before Sign Out
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.grey.shade200,
          ),
          
          // Sign Out
          _MenuItem(
            icon: Icons.logout,
            title: 'Sign Out',
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: () async {
              Navigator.pop(context);
              final authService = ref.read(authServiceProvider);
              await authService.signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
        ),
      ),
    );
  }

}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Use Icon widget - Flutter should bundle Material Icons automatically
            // For web, ensure icons are visible even if font doesn't load
            Icon(
              icon,
              size: 24,
              color: iconColor ?? Colors.grey.shade700,
              // Material Icons should be bundled by Flutter when uses-material-design: true
              // If icons don't show, it's likely a build/cache issue
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: textColor ?? Colors.black87,
                fontWeight: textColor == Colors.red ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
