import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/auth_provider.dart';
import '../utils/auth_utils.dart';
import 'profile_popup_menu.dart';
import 'profile_avatar.dart';

/// AppBar with profile menu that can be used on all pages
class AppBarWithProfile extends ConsumerWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  const AppBarWithProfile({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentProfileProvider);
    
    // Debug: Log profile data
    profileAsync.whenData((profile) {
      debugPrint('🔍 AppBarWithProfile: Profile loaded - photoUrl: ${profile?.profilePictureUrl}, displayName: ${profile?.displayName}');
    });
    
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      title: title != null ? Text(title!) : null,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: [
        // Add any custom actions first
        ...?actions,
        // Profile menu with avatar
        profileAsync.when(
          data: (profile) => GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                barrierColor: Colors.black.withOpacity(0.3),
                barrierDismissible: true,
                builder: (dialogContext) => Material(
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      // Invisible tap area that closes the dialog
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () => Navigator.of(dialogContext).pop(),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                      // Menu positioned at top right
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top + 60,
                            right: 16,
                          ),
                          child: GestureDetector(
                            onTap: () {}, // Prevent closing when tapping inside the menu
                            child: const ProfilePopupMenu(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _buildProfileAvatar(context, ref, profile),
            ),
          ),
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildProfileAvatar(context, ref, null),
          ),
          error: (_, __) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildProfileAvatar(context, ref, null),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileAvatar(BuildContext context, WidgetRef ref, profile) {
    final user = ref.read(currentUserProvider);
    final isGoogleAccount = user != null && AuthUtils.isGoogleSignIn(user);
    final googlePhotoUrl = AuthUtils.getGooglePhotoUrl(user);
    
    // Priority: Uploaded photo URL (Firebase Storage) > Google photo URL > null
    // Use uploaded photo if available (more reliable, no rate limits)
    // Fall back to Google photo only if no uploaded photo exists
    final photoUrl = profile?.profilePictureUrl != null && profile!.profilePictureUrl!.isNotEmpty
        ? profile.profilePictureUrl
        : (isGoogleAccount && googlePhotoUrl != null ? googlePhotoUrl : null);
    
    final displayName = profile?.displayName ?? '';
    
    return ProfileAvatar(
      key: ValueKey(photoUrl), // Force rebuild when URL changes
      profilePictureUrl: photoUrl,
      displayName: displayName,
      radius: 18,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      textColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }
}
