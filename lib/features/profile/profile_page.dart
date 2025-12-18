import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import 'profile_model.dart';
import 'year_editor.dart';
import '../../shared/widgets/bottom_nav_bar.dart';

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
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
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
              icon: const Icon(Icons.close),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile section
                Card(
                  color: Colors.white, // White background for card
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Clinician Information',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Display name
                        _isEditing
                          ? TextField(
                              controller: _displayNameController,
                              style: const TextStyle(color: Colors.black87),
                              decoration: InputDecoration(
                                labelText: 'Full Name',
                                labelStyle: const TextStyle(color: Colors.black54),
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.person, color: Colors.black54),
                                enabledBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black26),
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black54),
                                ),
                              ),
                            )
                          : ListTile(
                              leading: const Icon(Icons.person, color: Colors.black87),
                              title: const Text(
                                'Full Name',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                              subtitle: Text(
                                _displayNameController.text.isEmpty 
                                  ? 'Not set' 
                                  : _displayNameController.text,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                        const SizedBox(height: 16),
                        
                        // GMC number
                        _isEditing
                          ? TextField(
                              controller: _gmcNumberController,
                              style: const TextStyle(color: Colors.black87),
                              decoration: InputDecoration(
                                labelText: 'GMC Number',
                                labelStyle: const TextStyle(color: Colors.black54),
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.badge, color: Colors.black54),
                                enabledBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black26),
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black54),
                                ),
                              ),
                            )
                          : ListTile(
                              leading: const Icon(Icons.badge, color: Colors.black87),
                              title: const Text(
                                'GMC Number',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                              subtitle: Text(
                                _gmcNumberController.text.isEmpty 
                                  ? 'Not set' 
                                  : _gmcNumberController.text,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                        const SizedBox(height: 16),
                        
                        // Default year
                        if (profile != null)
                          ListTile(
                            leading: const Icon(
                              Icons.calendar_today,
                              color: Colors.black87,
                            ),
                            title: const Text(
                              'Default Year',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              profile.defaultYear,
                              style: const TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                            contentPadding: EdgeInsets.zero,
                          ),
                        
                        // Save/Cancel buttons
                        if (_isEditing) ...[
                          const SizedBox(height: 16),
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
                                    foregroundColor: Colors.black87,
                                    side: const BorderSide(color: Colors.black54),
                                  ),
                                  child: const Text('Cancel', style: TextStyle(color: Colors.black87)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(
                                  onPressed: _isSaving ? null : _saveProfile,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF0C2F37),
                                    foregroundColor: Colors.white,
                                  ),
                                  child: _isSaving
                                    ? const SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Save'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Years section
                Card(
                  color: Colors.white, // White background for card
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Appraisal Years',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => _createNewYear(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        availableYears.when(
                          data: (years) => years.isEmpty
                            ? const Text(
                                'No years configured yet',
                                style: TextStyle(
                                  color: Colors.black54,
                                ),
                              )
                            : Column(
                                children: years.map((year) => ListTile(
                                  leading: const Icon(
                                    Icons.event,
                                    color: Colors.black87,
                                  ),
                                  title: Text(
                                    year,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: Colors.black87,
                                  ),
                                  onTap: () => _editYear(context, year),
                                  contentPadding: EdgeInsets.zero,
                                )).toList(),
                              ),
                          loading: () => const CircularProgressIndicator(),
                          error: (_, __) => Text(
                            'Error loading years',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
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





