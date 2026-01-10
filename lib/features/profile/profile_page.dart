import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import '../auth/auth_provider.dart';
import 'profile_model.dart';
import 'year_editor.dart';
import 'achievements.dart';
import 'dart:math' as math;
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/app_bar_with_profile.dart';
import '../../shared/widgets/profile_avatar.dart';
import '../../shared/widgets/profile_picture_editor.dart';
import '../../shared/utils/auth_utils.dart';
import '../../core/design_system.dart';
import '../../services/profile_stats_service.dart';
import '../../features/reflections/data/reflection.dart';
import '../../features/reflections/data/reflection_repository.dart';

/// Stateful widget for loading profile images with better error handling
class _ProfileImageWidget extends StatefulWidget {
  final String photoUrl;
  final String displayName;
  final Widget Function(String) buildInitialsAvatar;
  final Uint8List? preloadedBytes; // Optional bytes for immediate display
  
  const _ProfileImageWidget({
    Key? key,
    required this.photoUrl,
    required this.displayName,
    required this.buildInitialsAvatar,
    this.preloadedBytes,
  }) : super(key: key);

  @override
  State<_ProfileImageWidget> createState() => _ProfileImageWidgetState();
}

class _ProfileImageWidgetState extends State<_ProfileImageWidget> {
  bool _isLoading = true;
  bool _hasError = false;
  Uint8List? _imageBytes;
  String? _loadedUrl;
  
  @override
  void initState() {
    super.initState();
    // Use preloaded bytes immediately if available
    if (widget.preloadedBytes != null) {
      _imageBytes = widget.preloadedBytes;
      _loadedUrl = widget.photoUrl;
      _isLoading = false;
      print('✅ Using preloaded bytes: ${_imageBytes!.length} bytes');
    }
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only load from network if we don't have bytes
    if (_imageBytes == null && _loadedUrl != widget.photoUrl) {
      _loadImageBytes();
    }
  }
  
  @override
  void didUpdateWidget(_ProfileImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If new preloaded bytes are provided, use them immediately
    if (widget.preloadedBytes != null && widget.preloadedBytes != _imageBytes) {
      print('🔄 New preloaded bytes provided: ${widget.preloadedBytes!.length} bytes');
      setState(() {
        _imageBytes = widget.preloadedBytes;
        _loadedUrl = widget.photoUrl;
        _isLoading = false;
        _hasError = false;
      });
    } else if (oldWidget.photoUrl != widget.photoUrl && widget.preloadedBytes == null) {
      print('🔄 URL changed, reloading image bytes');
      setState(() {
        _isLoading = true;
        _hasError = false;
        _imageBytes = null;
        _loadedUrl = null;
      });
      _loadImageBytes();
    }
  }
  
  Future<void> _loadImageBytes() async {
    if (_loadedUrl == widget.photoUrl) return;
    
    print('🖼️ Downloading image bytes from: ${widget.photoUrl}');
    
    try {
      // Download image bytes directly using Dio
      final dio = Dio();
      final response = await dio.get<List<int>>(
        widget.photoUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      
      if (response.statusCode == 200 && response.data != null) {
        print('✅ Image bytes downloaded: ${response.data!.length} bytes');
        
        if (mounted) {
          setState(() {
            _imageBytes = Uint8List.fromList(response.data!);
            _loadedUrl = widget.photoUrl;
            _isLoading = false;
            _hasError = false;
          });
        }
      } else {
        print('❌ Failed to download image: ${response.statusCode}');
        if (mounted) {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
        }
      }
    } catch (e) {
      print('❌ Error downloading image: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    print('🖼️ Building widget - loading: $_isLoading, error: $_hasError, hasBytes: ${_imageBytes != null}');
    
    if (_isLoading) {
      return Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: MetanoiaDesignSystem.accentTeal.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: CircularProgressIndicator(
            color: MetanoiaDesignSystem.accentTeal,
          ),
        ),
      );
    }
    
    if (_hasError || _imageBytes == null) {
      return widget.buildInitialsAvatar(widget.displayName);
    }
    
    // Use MemoryImage with the downloaded bytes - NO network requests!
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: MemoryImage(_imageBytes!),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _displayNameController = TextEditingController();
  final _gmcNumberController = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isUploadingPicture = false;
  final ImagePicker _imagePicker = ImagePicker();
  String? _currentPhotoUrl; // Track current photo URL for immediate display
  Uint8List? _currentPhotoBytes; // Store uploaded image bytes for direct display
  
  @override
  void initState() {
    super.initState();
    // Initialize photo URL from profile when widget first loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFromProfile();
    });
  }
  
  void _initializeFromProfile() {
    final profileAsync = ref.read(currentProfileProvider);
    profileAsync.whenData((profile) {
      if (profile?.profilePictureUrl != null && 
          profile!.profilePictureUrl != _currentPhotoUrl) {
        if (mounted) {
          setState(() {
            _currentPhotoUrl = profile.profilePictureUrl;
            _currentPhotoBytes = null; // Will load from network
          });
        }
      } else if (profile?.profilePictureUrl == null && _currentPhotoUrl != null) {
        if (mounted) {
          setState(() {
            _currentPhotoUrl = null;
            _currentPhotoBytes = null;
          });
        }
      }
    });
  }
  
  @override
  void dispose() {
    _displayNameController.dispose();
    _gmcNumberController.dispose();
    super.dispose();
  }
  
  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    
    try {
      final profileRepo = ref.read(profileRepositoryProvider);
      final currentProfile = await profileRepo.getProfile();
      final user = ref.read(currentUserProvider);
      
      if (user != null) {
        // Use _currentPhotoUrl if available (from recent upload), otherwise use saved profile's URL
        final photoUrl = _currentPhotoUrl ?? currentProfile?.profilePictureUrl;
        
        final profile = Profile(
          uid: user.uid,
          displayName: _displayNameController.text.trim(),
          gmcNumber: _gmcNumberController.text.trim(),
          defaultYear: currentProfile?.defaultYear ?? DateTime.now().year.toString(),
          profilePictureUrl: photoUrl, // Use local state photo URL if available
          createdAt: currentProfile?.createdAt ?? DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        print('💾 Saving profile with photoUrl: $photoUrl');
        await profileRepo.saveProfile(profile);
        print('✅ Profile saved');
        
        // Invalidate provider to force reload
        ref.invalidate(currentProfileProvider);
        
        // Wait a bit for Firestore to sync
        await Future.delayed(const Duration(milliseconds: 500));
        
        // Wait for provider to reload
        final refreshedProfile = await ref.read(currentProfileProvider.future);
        print('🔄 Profile reloaded after save, photoUrl: ${refreshedProfile?.profilePictureUrl}');
        
        // Update local state with refreshed profile
        if (mounted) {
          setState(() {
            _currentPhotoUrl = refreshedProfile?.profilePictureUrl ?? photoUrl;
            _isEditing = false;
          });
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
        }
      }
    } catch (e, stack) {
      print('❌ Error saving profile: $e');
      print('Stack trace: $stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _pickAndUploadProfilePicture(ImageSource source) async {
    try {
      // Request permissions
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

      // Pick image
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
      );

      if (pickedImage == null) return;

      // Prepare image for uploading
      // Note: Image cropping temporarily disabled due to web compatibility issues
      File? imageFile;
      Uint8List? imageBytes;
      
      if (kIsWeb) {
        // Web: Use picked image directly
        imageBytes = await pickedImage.readAsBytes();
      } else {
        // Mobile: Use picked image directly (cropping can be added back later)
        imageFile = File(pickedImage.path);
      }

      setState(() => _isUploadingPicture = true);

      final pictureService = ref.read(profilePictureServiceProvider);
      final profileRepo = ref.read(profileRepositoryProvider);
      final user = ref.read(currentUserProvider);
      
      if (user == null) {
        throw Exception('Not authenticated');
      }

      String photoUrl;
      Uint8List? uploadedBytes;
      
      if (kIsWeb) {
        uploadedBytes = imageBytes!; // Save bytes for direct display
        photoUrl = await pictureService.uploadProfilePictureBytes(uploadedBytes);
      } else {
        uploadedBytes = await imageFile!.readAsBytes(); // Read bytes for display
        photoUrl = await pictureService.uploadProfilePicture(imageFile);
      }

      print('✅ Profile picture uploaded: $photoUrl');

      // Update profile with new photo URL
      final currentProfile = await profileRepo.getProfile();
      final updatedProfile = Profile(
        uid: user.uid,
        displayName: currentProfile?.displayName ?? '',
        gmcNumber: currentProfile?.gmcNumber ?? '',
        defaultYear: currentProfile?.defaultYear ?? DateTime.now().year.toString(),
        profilePictureUrl: photoUrl,
        createdAt: currentProfile?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      print('💾 Saving profile with photoUrl: $photoUrl');
      
      // First, update the profile picture URL explicitly
      await profileRepo.updateProfilePictureUrl(photoUrl);
      print('✅ Profile picture URL updated');
      
      // Then save the full profile to ensure all fields are in sync
      await profileRepo.saveProfile(updatedProfile);
      print('✅ Full profile saved');
      
      // Wait a moment for Firestore to sync
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Invalidate and reload the profile provider to force a fresh read from Firestore
      ref.invalidate(currentProfileProvider);
      
      // Wait for the provider to reload
      final refreshedProfile = await ref.read(currentProfileProvider.future);
      print('🔄 Profile reloaded, photoUrl: ${refreshedProfile?.profilePictureUrl}');
      
      // Verify the photo URL was saved
      if (refreshedProfile?.profilePictureUrl != photoUrl) {
        print('⚠️ WARNING: Photo URL still not matching! Retrying...');
        // Retry with explicit update
        await profileRepo.updateProfilePictureUrl(photoUrl);
        await Future.delayed(const Duration(milliseconds: 300));
        ref.invalidate(currentProfileProvider);
        final retryProfile = await ref.read(currentProfileProvider.future);
        print('🔄 After retry, photoUrl: ${retryProfile?.profilePictureUrl}');
      }
      
      // Update local state with the refreshed profile
      if (mounted) {
        setState(() {
          _currentPhotoUrl = refreshedProfile?.profilePictureUrl ?? photoUrl;
          _currentPhotoBytes = uploadedBytes; // Store bytes for immediate display
        });
        print('📸 Local state updated with photoUrl: $_currentPhotoUrl');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading picture: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploadingPicture = false);
      }
    }
  }

  Future<void> _removeProfilePicture() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Profile Picture'),
        content: const Text('Are you sure you want to remove your profile picture?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      setState(() => _isUploadingPicture = true);

      final pictureService = ref.read(profilePictureServiceProvider);
      final profileRepo = ref.read(profileRepositoryProvider);
      final user = ref.read(currentUserProvider);
      
      if (user == null) {
        throw Exception('Not authenticated');
      }

      await pictureService.deleteProfilePicture();

      // Update profile to remove photo URL
      final currentProfile = await profileRepo.getProfile();
      final updatedProfile = Profile(
        uid: user.uid,
        displayName: currentProfile?.displayName ?? '',
        gmcNumber: currentProfile?.gmcNumber ?? '',
        defaultYear: currentProfile?.defaultYear ?? DateTime.now().year.toString(),
        profilePictureUrl: null,
        createdAt: currentProfile?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await profileRepo.saveProfile(updatedProfile);
      
      // Wait for Firestore to sync
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Force refresh of profile provider
      ref.invalidate(currentProfileProvider);
      await ref.read(currentProfileProvider.future);
      
      // Force UI rebuild
      if (mounted) {
        setState(() {});
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture removed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error removing picture: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploadingPicture = false);
      }
    }
  }

  void _showProfilePictureOptions() {
    final profile = ref.read(currentProfileProvider).value;
    final user = ref.read(currentUserProvider);
    final isGoogleAccount = user != null && AuthUtils.isGoogleSignIn(user);
    final currentPhotoUrl = profile?.profilePictureUrl;
    
    showDialog(
      context: context,
      builder: (context) => ProfilePictureEditor(
        currentPhotoUrl: currentPhotoUrl,
        isGoogleAccount: isGoogleAccount,
      ),
    ).then((newPhotoUrl) async {
      // Refresh profile after picture change
      if (mounted && newPhotoUrl != null) {
        debugPrint('📸 ProfilePage: Received new photo URL: $newPhotoUrl');
        
        // Invalidate and wait for provider to reload
        ref.invalidate(currentProfileProvider);
        final refreshedProfile = await ref.read(currentProfileProvider.future);
        debugPrint('📸 ProfilePage: Profile reloaded, photoUrl: ${refreshedProfile?.profilePictureUrl}');
        
        // Update local state with the new photo URL
        setState(() {
          _currentPhotoUrl = refreshedProfile?.profilePictureUrl ?? newPhotoUrl;
          _currentPhotoBytes = null; // Clear bytes to force reload from URL
        });
        debugPrint('📸 ProfilePage: Local state updated, _currentPhotoUrl: $_currentPhotoUrl');
      } else if (mounted && newPhotoUrl == null) {
        // Photo was removed
        debugPrint('📸 ProfilePage: Photo was removed');
        ref.invalidate(currentProfileProvider);
        final refreshedProfile = await ref.read(currentProfileProvider.future);
        setState(() {
          _currentPhotoUrl = refreshedProfile?.profilePictureUrl;
          _currentPhotoBytes = null;
        });
      }
    });
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  Widget _buildNetworkImage(String photoUrl, String displayName, {Uint8List? preloadedBytes}) {
    // Use a stateful widget to handle image loading more reliably
    // Key ensures widget maintains state across rebuilds
    return _ProfileImageWidget(
      key: ValueKey(photoUrl),
      photoUrl: photoUrl,
      displayName: displayName,
      buildInitialsAvatar: _buildInitialsAvatar,
      preloadedBytes: preloadedBytes,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentProfileProvider);
    final availableYears = ref.watch(availableYearsProvider);
    final statsAsync = ref.watch(profileStatsProvider);
    final achievements = ref.watch(achievementsProvider);
    final user = ref.watch(currentUserProvider);
    
    // Listen to profile changes to keep photo URL synchronized
    ref.listen<AsyncValue<Profile?>>(currentProfileProvider, (previous, next) {
      next.whenData((profile) {
        if (profile?.profilePictureUrl != _currentPhotoUrl) {
          if (mounted) {
            setState(() {
              _currentPhotoUrl = profile?.profilePictureUrl;
              // Clear bytes when URL changes to force reload
              if (profile?.profilePictureUrl != null) {
                _currentPhotoBytes = null;
              } else {
                _currentPhotoBytes = null;
              }
            });
          }
        }
      });
    });
    
    // Initialize controllers and photo URL when profile loads
    profileAsync.whenData((profile) {
      if (profile != null && !_isEditing) {
        if (_displayNameController.text != profile.displayName) {
          _displayNameController.text = profile.displayName;
        }
        if (_gmcNumberController.text != profile.gmcNumber) {
          _gmcNumberController.text = profile.gmcNumber;
        }
        // Always sync photo URL from profile to ensure persistence
        if (profile.profilePictureUrl != _currentPhotoUrl) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentPhotoUrl = profile.profilePictureUrl;
                // Clear bytes so it loads fresh from network
                if (profile.profilePictureUrl != null) {
                  _currentPhotoBytes = null;
                }
              });
            }
          });
        }
      } else if (profile == null && !_isEditing) {
        _displayNameController.clear();
        _gmcNumberController.clear();
        if (_currentPhotoUrl != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentPhotoUrl = null;
                _currentPhotoBytes = null;
              });
            }
          });
        }
      }
    });
    
    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Profile',
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () => context.go('/'),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: Icon(
                Icons.edit,
                color: Colors.white,
              ),
              onPressed: () {
                print('✏️ Edit button clicked');
                profileAsync.whenData((profile) {
                  if (profile != null) {
                    _displayNameController.text = profile.displayName;
                    _gmcNumberController.text = profile.gmcNumber;
                  }
                });
                setState(() {
                  _isEditing = true;
                  print('✏️ _isEditing set to: $_isEditing');
                });
              },
            ),
          if (_isEditing)
            IconButton(
              icon: Icon(
                Icons.close,
                color: Colors.white,
              ),
              onPressed: () {
                profileAsync.whenData((profile) {
                  if (profile != null) {
                    _displayNameController.text = profile.displayName;
                    _gmcNumberController.text = profile.gmcNumber;
                  } else {
                    _displayNameController.clear();
                    _gmcNumberController.clear();
                  }
                });
                setState(() => _isEditing = false);
              },
            ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Header with Picture and Level Badge
                statsAsync.when(
                  data: (stats) => _buildProfileHeader(profile, user?.email, stats),
                  loading: () => _buildProfileHeader(profile, user?.email, null),
                  error: (_, __) => _buildProfileHeader(profile, user?.email, null),
                ),
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Quick Stats Grid (3 cards)
                statsAsync.when(
                  data: (stats) => _buildQuickStatsGrid(stats),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Domain Expertise Visualization
                statsAsync.when(
                  data: (stats) => _buildDomainExpertise(stats),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Statistics Cards (detailed)
                statsAsync.when(
                  data: (stats) => _buildStatisticsCards(stats),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Achievements Section
                if (achievements.isNotEmpty) ...[
                  _buildAchievementsSection(context, achievements),
                  SizedBox(height: MetanoiaDesignSystem.spacingMD),
                ],
                
                // Activity Timeline
                statsAsync.when(
                  data: (stats) => _buildActivityTimeline(stats),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Clinician Information
                _buildClinicianInformation(profile),
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Appraisal Years
                _buildAppraisalYears(availableYears),
              ],
            ),
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(
            color: MetanoiaDesignSystem.accentTeal,
          ),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: MetanoiaDesignSystem.bodyMedium.copyWith(
              color: MetanoiaDesignSystem.semanticError,
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildProfileHeader(Profile? profile, String? email, ProfileStats? stats) {
    final user = ref.read(currentUserProvider);
    final isGoogleAccount = user != null && AuthUtils.isGoogleSignIn(user);
    final googlePhotoUrl = AuthUtils.getGooglePhotoUrl(user);
    
    // Priority: Local state (recently uploaded) > Uploaded photo (Firebase Storage) > Google photo > null
    // Use uploaded photo if available (more reliable, no rate limits)
    // Fall back to Google photo only if no uploaded photo exists
    final uploadedPhotoUrl = _currentPhotoUrl ?? profile?.profilePictureUrl;
    final photoUrl = uploadedPhotoUrl != null && uploadedPhotoUrl.isNotEmpty
        ? uploadedPhotoUrl
        : (isGoogleAccount && googlePhotoUrl != null ? googlePhotoUrl : null);
    
    debugPrint('🖼️ ProfilePage._buildProfileHeader:');
    debugPrint('  - profile?.profilePictureUrl: ${profile?.profilePictureUrl}');
    debugPrint('  - _currentPhotoUrl: $_currentPhotoUrl');
    debugPrint('  - isGoogleAccount: $isGoogleAccount');
    debugPrint('  - googlePhotoUrl: $googlePhotoUrl');
    debugPrint('  - final photoUrl: $photoUrl');
    
    final displayName = profile?.displayName ?? 'Not set';
    final level = stats != null ? LevelSystem.calculateLevel(stats.totalReflections) : 1;
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            MetanoiaDesignSystem.backgroundGradientEnd.withOpacity(0.3),
            Colors.transparent,
          ],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
        child: Column(
          children: [
            // Profile Picture with Level Badge
            Stack(
              children: [
                GestureDetector(
                  onTap: _showProfilePictureOptions,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          MetanoiaDesignSystem.accentTeal,
                          const Color(0xFF00CED1), // Cyan
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MetanoiaDesignSystem.surfaceDark,
                      ),
                      child: Builder(
                        builder: (context) {
                          // Debug: Log the photoUrl being used
                          if (photoUrl != null && photoUrl.isNotEmpty) {
                            debugPrint('🖼️ ProfilePage: Using photoUrl: $photoUrl');
                          } else {
                            debugPrint('🖼️ ProfilePage: No photoUrl, showing initials for: $displayName');
                          }
                          
                          final profileTimestamp = profile?.updatedAt?.millisecondsSinceEpoch ?? 0;
                          return ProfileAvatar(
                            key: ValueKey('profile_avatar_${photoUrl}_$profileTimestamp'), // Force rebuild when URL or profile changes
                            profilePictureUrl: photoUrl,
                            displayName: displayName,
                            radius: 48,
                            backgroundColor: MetanoiaDesignSystem.accentTeal,
                            textColor: Colors.white,
                            preloadedBytes: _currentPhotoBytes,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                // Level Badge
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: MetanoiaDesignSystem.spacingSM,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.amber.shade400,
                          Colors.amber.shade500,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white.withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      'LVL $level',
                      style: MetanoiaDesignSystem.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: MetanoiaDesignSystem.bold,
                      ),
                    ),
                  ),
                ),
                // Camera icon button
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: MetanoiaDesignSystem.accentTeal,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: MetanoiaDesignSystem.surfaceDark,
                        width: 2,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, size: 18),
                      color: MetanoiaDesignSystem.textPrimary,
                      onPressed: _showProfilePictureOptions,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            
            // Display Name
            Text(
              displayName,
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
                fontWeight: MetanoiaDesignSystem.bold,
              ),
            ),
            
            // Email
            if (email != null) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingXS),
              Text(
                email,
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary.withOpacity(0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(String name) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            MetanoiaDesignSystem.accentTeal,
            const Color(0xFF00CED1), // Cyan
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _getInitials(name),
          style: MetanoiaDesignSystem.headlineMedium.copyWith(
            color: Colors.white,
            fontWeight: MetanoiaDesignSystem.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStatsGrid(ProfileStats stats) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            value: '${stats.totalReflections}',
            label: 'Reflections',
            icon: Icons.auto_stories,
            color: MetanoiaDesignSystem.accentTeal,
          ),
        ),
        SizedBox(width: MetanoiaDesignSystem.spacingSM),
        Expanded(
          child: _buildQuickStatCard(
            value: '${stats.streakDays}',
            label: 'Day Streak',
            icon: Icons.local_fire_department,
            color: const Color(0xFFF97316), // Orange
            showEmoji: true,
          ),
        ),
        SizedBox(width: MetanoiaDesignSystem.spacingSM),
        Expanded(
          child: _buildQuickStatCard(
            value: '${stats.reflectionsThisMonth}',
            label: 'This Month',
            icon: Icons.calendar_today,
            color: MetanoiaDesignSystem.accentTeal,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
    bool showEmoji = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showEmoji)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: MetanoiaDesignSystem.titleLarge.copyWith(
                    color: const Color(0xFFFFB84D), // Orange tint
                    fontWeight: MetanoiaDesignSystem.bold,
                  ),
                ),
                SizedBox(width: MetanoiaDesignSystem.spacingXS),
                const Text(
                  '🔥',
                  style: TextStyle(fontSize: 20),
                ),
              ],
            )
          else
            Text(
              value,
              style: MetanoiaDesignSystem.titleLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
                fontWeight: MetanoiaDesignSystem.bold,
              ),
            ),
          SizedBox(height: MetanoiaDesignSystem.spacingXS),
          Text(
            label,
            textAlign: TextAlign.center,
            style: MetanoiaDesignSystem.bodySmall.copyWith(
              color: MetanoiaDesignSystem.textPrimary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDomainExpertise(ProfileStats stats) {
    final domainEntries = stats.reflectionsByDomain.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    if (domainEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxCount = domainEntries.isNotEmpty
        ? domainEntries.map((e) => e.value).reduce(math.max)
        : 1;

    final domainNames = {
      1: 'Knowledge & Skills',
      2: 'Safety & Quality',
      3: 'Communication',
      4: 'Maintaining Trust',
    };

    final domainColors = {
      1: [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)], // Violet
      2: [const Color(0xFFEF4444), const Color(0xFFF97316)], // Red to Orange
      3: [const Color(0xFF3B82F6), const Color(0xFF2563EB)], // Blue
      4: [const Color(0xFF10B981), const Color(0xFF059669)], // Emerald
    };

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Domain Expertise',
            style: MetanoiaDesignSystem.headlineSmall.copyWith(
              color: MetanoiaDesignSystem.textPrimary,
              fontWeight: MetanoiaDesignSystem.bold,
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          ...domainEntries.map((entry) {
            final domainNum = entry.key;
            final count = entry.value;
            final percentage = (count / maxCount) * 100;
            final colors = domainColors[domainNum] ?? [Colors.grey.shade600, Colors.grey.shade700];
            final domainName = domainNames[domainNum] ?? 'Domain $domainNum';

            return Padding(
              padding: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        domainName,
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                          fontWeight: MetanoiaDesignSystem.medium,
                        ),
                      ),
                      Text(
                        '$count reflections',
                        style: MetanoiaDesignSystem.bodySmall.copyWith(
                          color: MetanoiaDesignSystem.textPrimary.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: MetanoiaDesignSystem.spacingXS),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: percentage / 100,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: colors,
                            ),
                            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatisticsCards(ProfileStats stats) {
    return Column(
      children: [
        // Reflections Card
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_stories, color: MetanoiaDesignSystem.accentTeal, size: 24),
                  SizedBox(width: MetanoiaDesignSystem.spacingSM),
                  Text(
                    'Reflections',
                    style: MetanoiaDesignSystem.headlineSmall.copyWith(
                      color: MetanoiaDesignSystem.textPrimary,
                      fontWeight: MetanoiaDesignSystem.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total', '${stats.totalReflections}'),
                  if (stats.averageQualityScore != null)
                    _buildStatItem('Avg Score', stats.averageQualityScore!.toStringAsFixed(2)),
                  if (stats.averageUserRating != null)
                    _buildStatItem('Avg Rating', stats.averageUserRating!.toStringAsFixed(1)),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: MetanoiaDesignSystem.spacingMD),
        
        // Activity Card
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up, color: MetanoiaDesignSystem.accentTeal, size: 24),
                  SizedBox(width: MetanoiaDesignSystem.spacingSM),
                  Text(
                    'Activity',
                    style: MetanoiaDesignSystem.headlineSmall.copyWith(
                      color: MetanoiaDesignSystem.textPrimary,
                      fontWeight: MetanoiaDesignSystem.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              if (stats.lastActivityDate != null) ...[
                Text(
                  'Last activity: ${DateFormat('MMM d, y').format(stats.lastActivityDate!)}',
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textPrimary.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: MetanoiaDesignSystem.spacingSM),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.accentTeal,
            fontWeight: MetanoiaDesignSystem.bold,
          ),
        ),
        Text(
          label,
          style: MetanoiaDesignSystem.bodySmall.copyWith(
            color: MetanoiaDesignSystem.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsSection(BuildContext context, List<Achievement> achievements) {
    // Responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 600;
    
    // Show all achievements
    final displayAchievements = achievements;
    final unlockedCount = displayAchievements.where((a) => a.isUnlocked).length;
    
    // Responsive grid: 3-4 columns on web, 2 on mobile
    final crossAxisCount = isWeb ? (screenWidth > 1000 ? 4 : 3) : 2;
    final spacing = isWeb ? 12.0 : 10.0;
    final childAspectRatio = isWeb ? 1.1 : 1.0;
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(isWeb ? MetanoiaDesignSystem.spacingMD : MetanoiaDesignSystem.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // XP indicator at top
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: MetanoiaDesignSystem.spacingSM,
              vertical: MetanoiaDesignSystem.spacingXS,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star,
                  size: isWeb ? 12 : 14,
                  color: Colors.amber.shade300,
                ),
                SizedBox(width: MetanoiaDesignSystem.spacingXS),
                Text(
                  '+100 XP per reflection',
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textPrimary.withOpacity(0.8),
                    fontSize: isWeb ? 11 : 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Achievements',
                style: MetanoiaDesignSystem.headlineSmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                  fontWeight: MetanoiaDesignSystem.bold,
                ),
              ),
              // Unlocked count and View All link
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: MetanoiaDesignSystem.spacingMD,
                      vertical: MetanoiaDesignSystem.spacingXS,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$unlockedCount / ${displayAchievements.length}',
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary.withOpacity(0.7),
                      ),
                    ),
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingSM),
                  TextButton(
                    onPressed: () => context.push('/achievements'),
                    child: Text(
                      'View All →',
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.accentTeal,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          
          // Responsive Achievement grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: displayAchievements.length,
            itemBuilder: (context, index) {
              final achievement = displayAchievements[index];
              return _buildAchievementCard(achievement, isWeb: isWeb);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(Achievement achievement, {bool isWeb = false}) {
    final isUnlocked = achievement.isUnlocked;
    final gradient = _getAchievementGradient(achievement.id);
    final glowColor = _getAchievementGlowColor(achievement.id);
    
    // Responsive sizing
    final iconSize = isWeb ? 24.0 : 32.0;
    final padding = isWeb ? MetanoiaDesignSystem.spacingXS : MetanoiaDesignSystem.spacingSM;
    final starSize = isWeb ? 18.0 : 20.0;
    final starIconSize = isWeb ? 12.0 : 14.0;
    
    return Tooltip(
      message: achievement.description,
      child: Container(
        decoration: BoxDecoration(
          gradient: isUnlocked ? gradient : null,
          color: isUnlocked ? null : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(isWeb ? 12 : 16),
          border: Border.all(
            color: isUnlocked
                ? Colors.white.withOpacity(0.3)
                : Colors.white.withOpacity(0.1),
            width: isUnlocked ? (isWeb ? 1.5 : 2) : 1,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: glowColor.withOpacity(0.5),
                    blurRadius: isWeb ? 15 : 20,
                    spreadRadius: isWeb ? 1 : 2,
                  ),
                ]
              : null,
        ),
        child: Opacity(
          opacity: isUnlocked ? 1.0 : 0.5,
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Star icon in top right for unlocked
                if (isUnlocked)
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      width: starSize,
                      height: starSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.star,
                        color: Colors.amber.shade500,
                        size: starIconSize,
                      ),
                    ),
                  )
                else
                  SizedBox(height: starSize),
                
                // Icon
                Text(
                  achievement.icon,
                  style: TextStyle(fontSize: iconSize),
                ),
                SizedBox(height: isWeb ? MetanoiaDesignSystem.spacingXS : MetanoiaDesignSystem.spacingSM),
                
                // Title
                Text(
                  achievement.title,
                  textAlign: TextAlign.center,
                  style: MetanoiaDesignSystem.labelMedium.copyWith(
                    color: Colors.white,
                    fontWeight: MetanoiaDesignSystem.semiBold,
                  ),
                ),
                SizedBox(height: 4),
                
                // Description
                Text(
                  achievement.description,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: isWeb ? MetanoiaDesignSystem.spacingXS : MetanoiaDesignSystem.spacingSM),
                
                // Status or Progress
                if (isUnlocked)
                  Text(
                    '✓ Unlocked',
                    style: MetanoiaDesignSystem.labelSmall.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: MetanoiaDesignSystem.medium,
                    ),
                  )
                else if (achievement.progress != null && achievement.currentProgress != null && achievement.targetProgress != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                        child: Container(
                          height: isWeb ? 3 : 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                          ),
                          child: FractionallySizedBox(
                            widthFactor: achievement.progress!.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${achievement.currentProgress} / ${achievement.targetProgress}',
                        textAlign: TextAlign.center,
                        style: MetanoiaDesignSystem.labelSmall.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient _getAchievementGradient(String achievementId) {
    switch (achievementId) {
      // Milestone Achievements
      case 'first_steps':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3B82F6), // blue-500
            const Color(0xFF2563EB), // blue-600
          ],
        );
      case 'getting_started':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF10B981), // emerald-500
            const Color(0xFF059669), // emerald-600
          ],
        );
      case 'dedicated_learner':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFACC15), // yellow-400
            const Color(0xFFEAB308), // yellow-500
          ],
        );
      case 'reflection_master':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8B5CF6), // violet-500
            const Color(0xFF7C3AED), // violet-600
          ],
        );
      case 'clinical_scholar':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      case 'reflection_expert':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEC4899), // pink-500
            const Color(0xFFDB2777), // pink-600
          ],
        );
      case 'reflection_legend':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B), // amber-500
            const Color(0xFFD97706), // amber-600
          ],
        );
      case 'reflection_champion':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFDC2626), // red-600
            const Color(0xFFB91C1C), // red-700
          ],
        );
      // Streak Achievements
      case 'three_day_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF97316), // orange-500
            const Color(0xFFEA580C), // orange-600
          ],
        );
      case 'weekly_warrior':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF97316), // orange-500
            const Color(0xFFEF4444), // red-500
          ],
        );
      case 'two_week_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEF4444), // red-500
            const Color(0xFFDC2626), // red-600
          ],
        );
      case 'master_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFBBF24), // amber-400
            const Color(0xFFF59E0B), // amber-500
          ],
        );
      case 'sixty_day_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B), // amber-500
            const Color(0xFFD97706), // amber-600
          ],
        );
      case 'ninety_day_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFDC2626), // red-600
            const Color(0xFFB91C1C), // red-700
          ],
        );
      case 'centurion_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7C2D12), // red-900
            const Color(0xFF991B1B), // red-800
          ],
        );
      // Domain Achievements
      case 'well_rounded':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFA855F7), // purple-500
            const Color(0xFFEC4899), // pink-500
          ],
        );
      case 'domain_explorer':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF06B6D4), // cyan-500
            const Color(0xFF0891B2), // cyan-600
          ],
        );
      case 'domain_master':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8B5CF6), // violet-500
            const Color(0xFF7C3AED), // violet-600
          ],
        );
      case 'domain_expert':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      // Monthly Achievements
      case 'monthly_starter':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF14B8A6), // teal-500
            const Color(0xFF0D9488), // teal-600
          ],
        );
      case 'monthly_active':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF06B6D4), // cyan-500
            const Color(0xFF0891B2), // cyan-600
          ],
        );
      case 'monthly_champion':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3B82F6), // blue-500
            const Color(0xFF2563EB), // blue-600
          ],
        );
      // Quality Achievements
      case 'quality_seeker':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFACC15), // yellow-400
            const Color(0xFFEAB308), // yellow-500
          ],
        );
      case 'quality_master':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFBBF24), // amber-400
            const Color(0xFFF59E0B), // amber-500
          ],
        );
      case 'quality_perfectionist':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEC4899), // pink-500
            const Color(0xFFDB2777), // pink-600
          ],
        );
      // Source Type Achievements
      case 'voice_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8B5CF6), // violet-500
            const Color(0xFF7C3AED), // violet-600
          ],
        );
      case 'text_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      case 'versatile_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF10B981), // emerald-500
            const Color(0xFF059669), // emerald-600
          ],
        );
      // Year Configuration Achievements
      case 'multi_year_learner':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF14B8A6), // teal-500
            const Color(0xFF0D9488), // teal-600
          ],
        );
      case 'career_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      default:
        return LinearGradient(
          colors: [Colors.grey.shade600, Colors.grey.shade700],
        );
    }
  }

  Color _getAchievementGlowColor(String achievementId) {
    final gradient = _getAchievementGradient(achievementId);
    return gradient.colors.first;
  }

  Widget _buildActivityTimeline(ProfileStats stats) {
    // Get recent reflections for timeline
    return FutureBuilder<List<Reflection>>(
      future: _getRecentReflections(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final reflections = snapshot.data!.take(5).toList();
        
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activity',
                    style: MetanoiaDesignSystem.headlineSmall.copyWith(
                      color: MetanoiaDesignSystem.textPrimary,
                      fontWeight: MetanoiaDesignSystem.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/reflections'),
                    child: Text(
                      'View All →',
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.accentTeal,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              ...reflections.map((reflection) => InkWell(
                onTap: () => context.go('/reflections/${reflection.id}'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingSM),
                  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: MetanoiaDesignSystem.accentTeal,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: MetanoiaDesignSystem.spacingSM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reflection.title,
                              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                                fontWeight: MetanoiaDesignSystem.medium,
                              ),
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingXS),
                            Text(
                              DateFormat('MMM d, yyyy').format(reflection.createdAt),
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textPrimary.withOpacity(0.6),
                              ),
                            ),
                            // Domain tags
                            if (reflection.domains != null && reflection.domains!.isNotEmpty) ...[
                              SizedBox(height: MetanoiaDesignSystem.spacingXS),
                              Wrap(
                                spacing: MetanoiaDesignSystem.spacingXS,
                                runSpacing: MetanoiaDesignSystem.spacingXS,
                                children: reflection.domains!.take(2).map((domain) {
                                  final domainColors = {
                                    1: [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)],
                                    2: [const Color(0xFFEF4444), const Color(0xFFF97316)],
                                    3: [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
                                    4: [const Color(0xFF10B981), const Color(0xFF059669)],
                                  };
                                  final colors = domainColors[domain] ?? [Colors.grey.shade600, Colors.grey.shade700];
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: MetanoiaDesignSystem.spacingXS,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: colors),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Domain $domain',
                                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: MetanoiaDesignSystem.textPrimary.withOpacity(0.4),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  Future<List<Reflection>> _getRecentReflections() async {
    try {
      final repo = ref.read(reflectionRepositoryProvider);
      final reflections = await repo.list();
      return reflections.take(5).toList();
    } catch (e) {
      return [];
    }
  }

  Widget _buildClinicianInformation(Profile? profile) {
    return Container(
      decoration: MetanoiaDesignSystem.translucentCardDecoration,
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clinician Information',
            style: MetanoiaDesignSystem.headlineSmall.copyWith(
              color: MetanoiaDesignSystem.textPrimary,
              fontWeight: MetanoiaDesignSystem.bold,
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingLG),
          
          // Display name
          _isEditing
              ? TextField(
                  controller: _displayNameController,
                  style: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      borderSide: BorderSide(color: MetanoiaDesignSystem.borderLight),
                    ),
                    prefixIcon: Icon(
                      Icons.person,
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      borderSide: BorderSide(color: MetanoiaDesignSystem.borderLight),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      borderSide: BorderSide(color: MetanoiaDesignSystem.accentTeal, width: 2),
                    ),
                  ),
                )
              : _buildInfoRow(
                  Icons.person,
                  'Full Name',
                  _displayNameController.text.isEmpty ? 'Not set' : _displayNameController.text,
                ),
          SizedBox(height: MetanoiaDesignSystem.spacingLG),
          
          // GMC number
          _isEditing
              ? TextField(
                  controller: _gmcNumberController,
                  style: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'GMC Number',
                    labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      borderSide: BorderSide(color: MetanoiaDesignSystem.borderLight),
                    ),
                    prefixIcon: Icon(
                      Icons.badge,
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      borderSide: BorderSide(color: MetanoiaDesignSystem.borderLight),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      borderSide: BorderSide(color: MetanoiaDesignSystem.accentTeal, width: 2),
                    ),
                  ),
                )
              : _buildInfoRow(
                  Icons.badge,
                  'GMC Number',
                  _gmcNumberController.text.isEmpty ? 'Not set' : _gmcNumberController.text,
                ),
          SizedBox(height: MetanoiaDesignSystem.spacingLG),
          
          // Default year
          if (profile != null)
            _buildInfoRow(
              Icons.calendar_today,
              'Default Year',
              profile.defaultYear,
            ),
          
          // Save/Cancel buttons
          if (_isEditing) ...[
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (profile != null) {
                        _displayNameController.text = profile.displayName;
                        _gmcNumberController.text = profile.gmcNumber;
                      } else {
                        _displayNameController.clear();
                        _gmcNumberController.clear();
                      }
                      setState(() => _isEditing = false);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MetanoiaDesignSystem.textPrimary,
                      side: BorderSide(color: MetanoiaDesignSystem.borderLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      ),
                      padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingMD),
                    ),
                    child: Text(
                      'Cancel',
                      style: MetanoiaDesignSystem.labelLarge.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: MetanoiaDesignSystem.spacingSM),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MetanoiaDesignSystem.accentTeal,
                      foregroundColor: MetanoiaDesignSystem.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      ),
                      padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingMD),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: MetanoiaDesignSystem.textPrimary,
                            ),
                          )
                        : Text(
                            'Save',
                            style: MetanoiaDesignSystem.labelLarge.copyWith(
                              color: MetanoiaDesignSystem.textPrimary,
                              fontWeight: MetanoiaDesignSystem.semiBold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: MetanoiaDesignSystem.textSecondary, size: 20),
            SizedBox(width: MetanoiaDesignSystem.spacingSM),
            Text(
              label,
              style: MetanoiaDesignSystem.labelSmall.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: MetanoiaDesignSystem.spacingXS),
        Padding(
          padding: EdgeInsets.only(left: MetanoiaDesignSystem.spacingSM + 20),
          child: Text(
            value,
            style: MetanoiaDesignSystem.bodyLarge.copyWith(
              color: MetanoiaDesignSystem.textPrimary,
              fontWeight: MetanoiaDesignSystem.medium,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppraisalYears(AsyncValue<List<String>> availableYears) {
    return Container(
      decoration: MetanoiaDesignSystem.translucentCardDecoration,
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Appraisal Years',
                style: MetanoiaDesignSystem.headlineSmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                  fontWeight: MetanoiaDesignSystem.bold,
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: MetanoiaDesignSystem.accentTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                ),
                child: IconButton(
                  icon: Icon(Icons.add, color: MetanoiaDesignSystem.accentTeal),
                  onPressed: () => _createNewYear(context),
                ),
              ),
            ],
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingLG),
          availableYears.when(
            data: (years) => years.isEmpty
                ? Text(
                    'No years configured yet',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  )
                : Column(
                    children: years.map((year) => Padding(
                      padding: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingSM),
                      child: InkWell(
                        onTap: () => _editYear(context, year),
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                        child: Container(
                          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                          decoration: BoxDecoration(
                            color: MetanoiaDesignSystem.surfaceDark.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                            border: Border.all(color: MetanoiaDesignSystem.borderLight),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event, color: MetanoiaDesignSystem.accentTeal, size: 20),
                              SizedBox(width: MetanoiaDesignSystem.spacingMD),
                              Text(
                                year,
                                style: MetanoiaDesignSystem.titleSmall.copyWith(
                                  color: MetanoiaDesignSystem.textPrimary,
                                  fontWeight: MetanoiaDesignSystem.medium,
                                ),
                              ),
                              const Spacer(),
                              Icon(Icons.chevron_right, color: MetanoiaDesignSystem.textSecondary, size: 20),
                            ],
                          ),
                        ),
                      ),
                    )).toList(),
                  ),
            loading: () => Center(
              child: CircularProgressIndicator(color: MetanoiaDesignSystem.accentTeal),
            ),
            error: (_, __) => Text(
              'Error loading years',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.semanticError,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _createNewYear(BuildContext context) {
    final currentYear = DateTime.now().year.toString();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => YearEditorPage(year: currentYear),
      ),
    );
  }
  
  void _editYear(BuildContext context, String year) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => YearEditorPage(year: year),
      ),
    );
  }
}
