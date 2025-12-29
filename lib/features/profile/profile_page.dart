import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import 'profile_model.dart';
import 'year_editor.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../core/design_system.dart';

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
        final profile = Profile(
          uid: user.uid,
          displayName: _displayNameController.text.trim(),
          gmcNumber: _gmcNumberController.text.trim(),
          defaultYear: currentProfile?.defaultYear ?? DateTime.now().year.toString(),
          createdAt: currentProfile?.createdAt ?? DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await profileRepo.saveProfile(profile);
        
        setState(() => _isEditing = false);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentProfileProvider);
    final availableYears = ref.watch(availableYearsProvider);
    
    // Initialize controllers when profile loads
    profileAsync.whenData((profile) {
      if (profile != null && !_isEditing) {
        // Only update if values are different to avoid unnecessary rebuilds
        if (_displayNameController.text != profile.displayName) {
          _displayNameController.text = profile.displayName;
        }
        if (_gmcNumberController.text != profile.gmcNumber) {
          _gmcNumberController.text = profile.gmcNumber;
        }
      } else if (profile == null && !_isEditing) {
        // Clear controllers if no profile
        _displayNameController.clear();
        _gmcNumberController.clear();
      }
    });
    
    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textOnLight,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textOnLight,
          ),
          onPressed: () => context.go('/'),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: Icon(
                Icons.edit,
                color: MetanoiaDesignSystem.textOnLight,
              ),
              onPressed: () {
                // Initialize controllers before entering edit mode
                profileAsync.whenData((profile) {
                  if (profile != null) {
                    _displayNameController.text = profile.displayName;
                    _gmcNumberController.text = profile.gmcNumber;
                  }
                });
                setState(() => _isEditing = true);
              },
            ),
          if (_isEditing)
            IconButton(
              icon: Icon(
                Icons.close,
                color: MetanoiaDesignSystem.textOnLight,
              ),
              onPressed: () {
                // Reset to profile values when canceling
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
                // Profile section
                Container(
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
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      color: MetanoiaDesignSystem.textSecondary,
                                      size: 20,
                                    ),
                                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                    Text(
                                      'Full Name',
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
                                    _displayNameController.text.isEmpty 
                                      ? 'Not set' 
                                      : _displayNameController.text,
                                    style: MetanoiaDesignSystem.bodyLarge.copyWith(
                                      color: MetanoiaDesignSystem.textPrimary,
                                      fontWeight: MetanoiaDesignSystem.medium,
                                    ),
                                  ),
                                ),
                              ],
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
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.badge,
                                      color: MetanoiaDesignSystem.textSecondary,
                                      size: 20,
                                    ),
                                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                    Text(
                                      'GMC Number',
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
                                    _gmcNumberController.text.isEmpty 
                                      ? 'Not set' 
                                      : _gmcNumberController.text,
                                    style: MetanoiaDesignSystem.bodyLarge.copyWith(
                                      color: MetanoiaDesignSystem.textPrimary,
                                      fontWeight: MetanoiaDesignSystem.medium,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        SizedBox(height: MetanoiaDesignSystem.spacingLG),
                        
                        // Default year
                        if (profile != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    color: MetanoiaDesignSystem.textSecondary,
                                    size: 20,
                                  ),
                                  SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                  Text(
                                    'Default Year',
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
                                  profile.defaultYear,
                                  style: MetanoiaDesignSystem.bodyLarge.copyWith(
                                    color: MetanoiaDesignSystem.textPrimary,
                                    fontWeight: MetanoiaDesignSystem.medium,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        
                        // Save/Cancel buttons
                        if (_isEditing) ...[
                          SizedBox(height: MetanoiaDesignSystem.spacingLG),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    // Reset to profile values when canceling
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
                  ),
                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                
                // Years section
                Container(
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
                              icon: Icon(
                                Icons.add,
                                color: MetanoiaDesignSystem.accentTeal,
                              ),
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
                                        border: Border.all(
                                          color: MetanoiaDesignSystem.borderLight,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.event,
                                            color: MetanoiaDesignSystem.accentTeal,
                                            size: 20,
                                          ),
                                          SizedBox(width: MetanoiaDesignSystem.spacingMD),
                                          Text(
                                            year,
                                            style: MetanoiaDesignSystem.titleSmall.copyWith(
                                              color: MetanoiaDesignSystem.textPrimary,
                                              fontWeight: MetanoiaDesignSystem.medium,
                                            ),
                                          ),
                                          const Spacer(),
                                          Icon(
                                            Icons.chevron_right,
                                            color: MetanoiaDesignSystem.textSecondary,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )).toList(),
                              ),
                          loading: () => Center(
                            child: CircularProgressIndicator(
                              color: MetanoiaDesignSystem.accentTeal,
                            ),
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
                  ),
                ),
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





