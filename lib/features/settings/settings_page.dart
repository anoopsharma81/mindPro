import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import 'privacy_policy_page.dart';
import '../../services/notification_service.dart';
import '../../services/gdpr_disclosure_service.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/app_bar_with_profile.dart';
import '../../core/design_system.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _analyticsEnabled = false;
  bool _crashReportsEnabled = false;
  bool _remindersEnabled = false;
  int _reminderDay = 5; // Friday
  TimeOfDay _reminderTime = const TimeOfDay(hour: 18, minute: 0);
  bool _gdprAcknowledged = false;
  DateTime? _gdprAcknowledgmentDate;
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadGdprStatus();
  }
  
  Future<void> _loadGdprStatus() async {
    try {
      final gdprService = GdprDisclosureService();
      final acknowledged = await gdprService.hasAcknowledged();
      final timestamp = await gdprService.getAcknowledgmentTimestamp();
      
      if (mounted) {
        setState(() {
          _gdprAcknowledged = acknowledged;
          _gdprAcknowledgmentDate = timestamp;
        });
      }
    } catch (e) {
      // Ignore errors
    }
  }
  
  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    setState(() {
      _remindersEnabled = box.get('remindersEnabled', defaultValue: false);
      _reminderDay = box.get('reminderDay', defaultValue: 5);
      final hour = box.get('reminderHour', defaultValue: 18);
      final minute = box.get('reminderMinute', defaultValue: 0);
      _reminderTime = TimeOfDay(hour: hour, minute: minute);
    });
  }
  
  Future<void> _saveReminderSettings() async {
    final box = await Hive.openBox('settings');
    await box.put('remindersEnabled', _remindersEnabled);
    await box.put('reminderDay', _reminderDay);
    await box.put('reminderHour', _reminderTime.hour);
    await box.put('reminderMinute', _reminderTime.minute);
    
    final notificationService = ref.read(notificationServiceProvider);
    if (_remindersEnabled) {
      final hasPermission = await notificationService.requestPermissions();
      if (hasPermission) {
        await notificationService.scheduleWeeklyReminder(
          dayOfWeek: _reminderDay,
          hour: _reminderTime.hour,
          minute: _reminderTime.minute,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reminder scheduled')),
          );
        }
      } else {
        setState(() => _remindersEnabled = false);
        await box.put('remindersEnabled', false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notification permission required')),
          );
        }
      }
    } else {
      await notificationService.cancelWeeklyReminder();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder cancelled')),
        );
      }
    }
  }
  
  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Data?'),
        content: const Text(
          'This will permanently delete:\n\n'
          '• All reflections\n'
          '• All CPD entries\n'
          '• All year configurations\n'
          '• Your profile\n\n'
          'This action CANNOT be undone.\n\n'
          'Your account will remain active, but all data will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete All Data'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    try {
      final repo = ref.read(profileRepositoryProvider);
      final years = await repo.listYears();
      
      // Delete all years (includes reflections and CPD)
      for (final year in years) {
        await repo.deleteYear(year);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting data: $e')),
        );
      }
    }
  }
  
  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This will permanently delete:\n\n'
          '• Your account\n'
          '• All reflections\n'
          '• All CPD entries\n'
          '• All year configurations\n'
          '• Your profile\n\n'
          'This action CANNOT be undone.\n\n'
          'You will need to create a new account to use Metanoia again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    try {
      // Delete all data first
      await _deleteAllData();
      
      // Delete account
      final authService = ref.read(authServiceProvider);
      await authService.deleteAccount();
      
      if (mounted) {
        context.go('/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting account: $e')),
        );
      }
    }
  }
  
  String _getDayName(int day) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[day - 1];
  }
  
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    
    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Settings',
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textOnLight,
          ),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
        children: [
          // Account section
          Container(
            decoration: MetanoiaDesignSystem.translucentCardDecoration,
            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
            margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                  decoration: BoxDecoration(
                    color: MetanoiaDesignSystem.accentTeal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  ),
                  child: Icon(
                    Icons.person,
                    color: MetanoiaDesignSystem.accentTeal,
                    size: 24,
                  ),
                ),
                SizedBox(width: MetanoiaDesignSystem.spacingMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account',
                        style: MetanoiaDesignSystem.titleSmall.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                          fontWeight: MetanoiaDesignSystem.semiBold,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingXS),
                      Text(
                        user?.email ?? 'Not logged in',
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
          
          // Privacy & Data section
          Padding(
            padding: EdgeInsets.only(
              left: MetanoiaDesignSystem.spacingSM,
              bottom: MetanoiaDesignSystem.spacingSM,
              top: MetanoiaDesignSystem.spacingMD,
            ),
            child: Text(
              'Privacy & Data',
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                fontWeight: MetanoiaDesignSystem.bold,
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          
          Container(
            decoration: MetanoiaDesignSystem.translucentCardDecoration,
            padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingSM),
            margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.policy, color: MetanoiaDesignSystem.textSecondary),
                  title: Text(
                    'Privacy Policy',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: MetanoiaDesignSystem.medium,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                  trailing: Icon(Icons.chevron_right, color: MetanoiaDesignSystem.textSecondary),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PrivacyPolicyPage(),
                      ),
                    );
                  },
                ),
                
                if (_gdprAcknowledged && _gdprAcknowledgmentDate != null)
                  ListTile(
                    leading: Icon(Icons.verified_user, color: MetanoiaDesignSystem.accentTeal),
                    title: Text(
                      'GDPR Disclosure',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        fontWeight: MetanoiaDesignSystem.medium,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Acknowledged ${DateFormat('MMM d, yyyy').format(_gdprAcknowledgmentDate!)}',
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                    enabled: false,
                  ),
                
                SwitchListTile(
                  secondary: Icon(Icons.analytics, color: MetanoiaDesignSystem.textSecondary),
                  title: Text(
                    'Anonymous Analytics',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: MetanoiaDesignSystem.medium,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Help improve Metanoia with usage data',
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  ),
                  value: _analyticsEnabled,
                  activeColor: MetanoiaDesignSystem.accentTeal,
                  onChanged: (value) {
                    setState(() => _analyticsEnabled = value);
                    // TODO: Save preference
                  },
                ),
                
                SwitchListTile(
                  secondary: Icon(Icons.bug_report, color: MetanoiaDesignSystem.textSecondary),
                  title: Text(
                    'Crash Reports',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: MetanoiaDesignSystem.medium,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Send anonymous crash reports',
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  ),
                  value: _crashReportsEnabled,
                  activeColor: MetanoiaDesignSystem.accentTeal,
                  onChanged: (value) {
                    setState(() => _crashReportsEnabled = value);
                    // TODO: Save preference and configure Sentry
                  },
                ),
              ],
            ),
          ),
          
          // Reminders section
          Padding(
            padding: EdgeInsets.only(
              left: MetanoiaDesignSystem.spacingSM,
              bottom: MetanoiaDesignSystem.spacingSM,
              top: MetanoiaDesignSystem.spacingMD,
            ),
            child: Text(
              'Reminders',
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                fontWeight: MetanoiaDesignSystem.bold,
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          
          Container(
            decoration: MetanoiaDesignSystem.translucentCardDecoration,
            padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingSM),
            margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications, color: MetanoiaDesignSystem.textSecondary),
                  title: Text(
                    'Weekly Reflection Reminder',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: MetanoiaDesignSystem.medium,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                  subtitle: _remindersEnabled
                      ? Text(
                          '${_getDayName(_reminderDay)} at ${_reminderTime.format(context)}',
                          style: MetanoiaDesignSystem.bodySmall.copyWith(
                            color: MetanoiaDesignSystem.textSecondary,
                          ),
                        )
                      : Text(
                          'Never miss a reflection',
                          style: MetanoiaDesignSystem.bodySmall.copyWith(
                            color: MetanoiaDesignSystem.textSecondary,
                          ),
                        ),
                  value: _remindersEnabled,
                  activeColor: MetanoiaDesignSystem.accentTeal,
                  onChanged: (value) {
                    setState(() => _remindersEnabled = value);
                    _saveReminderSettings();
                  },
                ),
                
                if (_remindersEnabled) ...[
                  ListTile(
                    leading: const SizedBox(width: 40),
                    title: Text(
                      'Reminder Day',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        fontWeight: MetanoiaDesignSystem.medium,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    trailing: DropdownButton<int>(
                      value: _reminderDay,
                      dropdownColor: MetanoiaDesignSystem.surfaceDark,
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('Monday')),
                        DropdownMenuItem(value: 2, child: Text('Tuesday')),
                        DropdownMenuItem(value: 3, child: Text('Wednesday')),
                        DropdownMenuItem(value: 4, child: Text('Thursday')),
                        DropdownMenuItem(value: 5, child: Text('Friday')),
                        DropdownMenuItem(value: 6, child: Text('Saturday')),
                        DropdownMenuItem(value: 7, child: Text('Sunday')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _reminderDay = value);
                          _saveReminderSettings();
                        }
                      },
                    ),
                  ),
                  ListTile(
                    leading: const SizedBox(width: 40),
                    title: Text(
                      'Reminder Time',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        fontWeight: MetanoiaDesignSystem.medium,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _reminderTime,
                        );
                        if (time != null) {
                          setState(() => _reminderTime = time);
                          _saveReminderSettings();
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: MetanoiaDesignSystem.accentTeal,
                      ),
                      child: Text(_reminderTime.format(context)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Data management
          Padding(
            padding: EdgeInsets.only(
              left: MetanoiaDesignSystem.spacingSM,
              bottom: MetanoiaDesignSystem.spacingSM,
              top: MetanoiaDesignSystem.spacingMD,
            ),
            child: Text(
              'Data Management',
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                fontWeight: MetanoiaDesignSystem.bold,
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          
          Container(
            decoration: MetanoiaDesignSystem.translucentCardDecoration,
            padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingSM),
            margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.download, color: MetanoiaDesignSystem.textSecondary),
                  title: Text(
                    'Export All Data',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: MetanoiaDesignSystem.medium,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Download your complete portfolio',
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  ),
                  trailing: Icon(Icons.chevron_right, color: MetanoiaDesignSystem.textSecondary),
                  onTap: () {
                    context.go('/export');
                  },
                ),
                
                ListTile(
                  leading: Icon(
                    Icons.delete_forever,
                    color: MetanoiaDesignSystem.semanticError,
                  ),
                  title: Text(
                    'Delete All Data',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.semanticError,
                      fontWeight: MetanoiaDesignSystem.semiBold,
                    ),
                  ),
                  subtitle: Text(
                    'Remove all reflections and CPD entries',
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  ),
                  onTap: _deleteAllData,
                ),
              ],
            ),
          ),
          
          // Danger zone
          Padding(
            padding: EdgeInsets.only(
              left: MetanoiaDesignSystem.spacingSM,
              bottom: MetanoiaDesignSystem.spacingSM,
              top: MetanoiaDesignSystem.spacingMD,
            ),
            child: Text(
              'Danger Zone',
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                fontWeight: MetanoiaDesignSystem.bold,
                color: MetanoiaDesignSystem.semanticError,
              ),
            ),
          ),
          
          Container(
            decoration: BoxDecoration(
              color: MetanoiaDesignSystem.semanticError.withOpacity(0.1),
              borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
              border: Border.all(
                color: MetanoiaDesignSystem.semanticError.withOpacity(0.3),
              ),
            ),
            padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingSM),
            margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
            child: ListTile(
              leading: Icon(
                Icons.warning,
                color: MetanoiaDesignSystem.semanticError,
              ),
              title: Text(
                'Delete Account',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.semanticError,
                  fontWeight: MetanoiaDesignSystem.semiBold,
                ),
              ),
              subtitle: Text(
                'Permanently delete your account and all data',
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                ),
              ),
              onTap: _deleteAccount,
            ),
          ),
          
          SizedBox(height: MetanoiaDesignSystem.spacingXL),
          
          // App info
          Center(
            child: Column(
              children: [
                Text(
                  'Metanoia v1.0.0',
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                ),
                SizedBox(height: MetanoiaDesignSystem.spacingXS),
                Text(
                  'NHS Appraisal Assistant',
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingXL),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}

