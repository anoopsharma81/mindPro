import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../services/notification_service.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/app_bar_with_profile.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  bool _isLoading = false;
  bool? _notificationsEnabled;
  int _selectedDay = 1; // Monday
  int _selectedHour = 20; // 8 PM
  int _selectedMinute = 0;
  bool _weeklyReminderEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final notificationService = ref.read(notificationServiceProvider);
      final enabled = await notificationService.areNotificationsEnabled();
      
      setState(() {
        _notificationsEnabled = enabled;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _notificationsEnabled = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _requestPermissions() async {
    setState(() => _isLoading = true);
    
    try {
      final notificationService = ref.read(notificationServiceProvider);
      final granted = await notificationService.requestPermissions();
      
      if (mounted) {
        setState(() {
          _notificationsEnabled = granted;
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              granted 
                ? 'Notification permissions granted' 
                : 'Notification permissions denied. Please enable in device settings.',
            ),
            backgroundColor: granted ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to request permissions: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleWeeklyReminder(bool enabled) async {
    setState(() => _isLoading = true);
    
    try {
      final notificationService = ref.read(notificationServiceProvider);
      
      if (enabled) {
        await notificationService.scheduleWeeklyReminder(
          dayOfWeek: _selectedDay,
          hour: _selectedHour,
          minute: _selectedMinute,
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Weekly reminder scheduled'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await notificationService.cancelWeeklyReminder();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Weekly reminder cancelled'),
            ),
          );
        }
      }
      
      if (mounted) {
        setState(() {
          _weeklyReminderEnabled = enabled;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update reminder: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getDayName(int day) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[day - 1];
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Notifications',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Notification Status Card
                Card(
                  color: const Color(0xFF1A3A42),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _notificationsEnabled == true
                                  ? Icons.notifications_active
                                  : Icons.notifications_off,
                              color: _notificationsEnabled == true
                                  ? Colors.green
                                  : Colors.orange,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _notificationsEnabled == true
                                        ? 'Notifications Enabled'
                                        : 'Notifications Disabled',
                                    style: const TextStyle(
                                      color: Color(0xFFF5F3F0),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _notificationsEnabled == true
                                        ? 'You\'ll receive reminders and updates'
                                        : 'Enable to receive reminders and updates',
                                    style: TextStyle(
                                      color: const Color(0xFFF5F3F0).withOpacity(0.7),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (_notificationsEnabled != true) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _requestPermissions,
                              icon: const Icon(Icons.notifications),
                              label: const Text('Enable Notifications'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Weekly Reminder Section
                Text(
                  'Weekly Reminders',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFFF5F3F0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                Card(
                  color: const Color(0xFF1A3A42),
                  child: SwitchListTile(
                    title: const Text(
                      'Weekly Reflection Reminder',
                      style: TextStyle(color: Color(0xFFF5F3F0)),
                    ),
                    subtitle: _weeklyReminderEnabled
                        ? Text(
                            'Every ${_getDayName(_selectedDay)} at ${_formatTime(_selectedHour, _selectedMinute)}',
                            style: TextStyle(
                              color: const Color(0xFFF5F3F0).withOpacity(0.7),
                            ),
                          )
                        : const Text(
                            'Get reminded to reflect weekly',
                            style: TextStyle(
                              color: Color(0xFFF5F3F0),
                            ),
                          ),
                    value: _weeklyReminderEnabled && (_notificationsEnabled == true),
                    onChanged: (_notificationsEnabled == true)
                        ? (value) => _toggleWeeklyReminder(value)
                        : null,
                    activeColor: Colors.blue,
                  ),
                ),
                
                if (_weeklyReminderEnabled && (_notificationsEnabled == true)) ...[
                  const SizedBox(height: 16),
                  
                  // Day Selection
                  Card(
                    color: const Color(0xFF1A3A42),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Day of Week',
                            style: TextStyle(
                              color: Color(0xFFF5F3F0),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(7, (index) {
                              final day = index + 1;
                              final isSelected = _selectedDay == day;
                              return FilterChip(
                                label: Text(_getDayName(day)),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => _selectedDay = day);
                                  if (_weeklyReminderEnabled) {
                                    _toggleWeeklyReminder(false);
                                    Future.delayed(const Duration(milliseconds: 100), () {
                                      _toggleWeeklyReminder(true);
                                    });
                                  }
                                },
                                selectedColor: Colors.blue,
                                backgroundColor: const Color(0xFF0C2F37), // Dark background for unselected
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : const Color(0xFFF5F3F0),
                                ),
                                side: BorderSide(
                                  color: isSelected ? Colors.blue : const Color(0xFFF5F3F0).withOpacity(0.3),
                                  width: 1,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Time Selection
                  Card(
                    color: const Color(0xFF1A3A42),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Time',
                            style: TextStyle(
                              color: Color(0xFFF5F3F0),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  value: _selectedHour,
                                  decoration: const InputDecoration(
                                    labelText: 'Hour',
                                    labelStyle: TextStyle(color: Color(0xFFF5F3F0)),
                                    border: OutlineInputBorder(),
                                  ),
                                  style: const TextStyle(color: Color(0xFFF5F3F0)),
                                  dropdownColor: const Color(0xFF1A3A42),
                                  items: List.generate(24, (hour) {
                                    return DropdownMenuItem(
                                      value: hour,
                                      child: Text(
                                        hour.toString().padLeft(2, '0'),
                                        style: const TextStyle(color: Color(0xFFF5F3F0)),
                                      ),
                                    );
                                  }),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _selectedHour = value);
                                      if (_weeklyReminderEnabled) {
                                        _toggleWeeklyReminder(false);
                                        Future.delayed(const Duration(milliseconds: 100), () {
                                          _toggleWeeklyReminder(true);
                                        });
                                      }
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  value: _selectedMinute,
                                  decoration: const InputDecoration(
                                    labelText: 'Minute',
                                    labelStyle: TextStyle(color: Color(0xFFF5F3F0)),
                                    border: OutlineInputBorder(),
                                  ),
                                  style: const TextStyle(color: Color(0xFFF5F3F0)),
                                  dropdownColor: const Color(0xFF1A3A42),
                                  items: [0, 15, 30, 45].map((minute) {
                                    return DropdownMenuItem(
                                      value: minute,
                                      child: Text(
                                        minute.toString().padLeft(2, '0'),
                                        style: const TextStyle(color: Color(0xFFF5F3F0)),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _selectedMinute = value);
                                      if (_weeklyReminderEnabled) {
                                        _toggleWeeklyReminder(false);
                                        Future.delayed(const Duration(milliseconds: 100), () {
                                          _toggleWeeklyReminder(true);
                                        });
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 24),
                
                // Information Section
                Card(
                  color: const Color(0xFF1A3A42),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFFF5F3F0),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'About Notifications',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: const Color(0xFFF5F3F0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Notifications help you stay on track with your reflective practice and CPD activities. You can receive:',
                          style: TextStyle(
                            color: const Color(0xFFF5F3F0).withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildInfoItem('Weekly reflection reminders'),
                        _buildInfoItem('CPD activity nudges'),
                        _buildInfoItem('Appraisal deadline reminders'),
                        _buildInfoItem('Domain coverage updates'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Colors.green,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFFF5F3F0).withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

