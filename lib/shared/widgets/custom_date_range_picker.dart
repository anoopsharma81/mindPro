import 'package:flutter/material.dart';
import '../../core/design_system.dart';
import 'gradient_background.dart';

/// Custom date range picker matching Figma design
class CustomDateRangePicker extends StatefulWidget {
  final DateTimeRange? initialDateRange;
  final DateTime firstDate;
  final DateTime lastDate;
  final Function(DateTimeRange) onDateRangeSelected;

  const CustomDateRangePicker({
    super.key,
    this.initialDateRange,
    required this.firstDate,
    required this.lastDate,
    required this.onDateRangeSelected,
  });

  @override
  State<CustomDateRangePicker> createState() => _CustomDateRangePickerState();
}

class _CustomDateRangePickerState extends State<CustomDateRangePicker> {
  late DateTime _displayedMonth;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  DateTimeRange? _selectedRange;

  @override
  void initState() {
    super.initState();
    _displayedMonth = widget.initialDateRange?.start ?? DateTime.now();
    _selectedStartDate = widget.initialDateRange?.start;
    _selectedEndDate = widget.initialDateRange?.end;
    if (_selectedStartDate != null && _selectedEndDate != null) {
      _selectedRange = DateTimeRange(start: _selectedStartDate!, end: _selectedEndDate!);
    }
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      if (_selectedStartDate == null || 
          (_selectedStartDate != null && _selectedEndDate != null)) {
        // Start new selection
        _selectedStartDate = date;
        _selectedEndDate = null;
        _selectedRange = null;
      } else if (_selectedStartDate != null && _selectedEndDate == null) {
        // Complete selection
        if (date.isBefore(_selectedStartDate!)) {
          _selectedEndDate = _selectedStartDate;
          _selectedStartDate = date;
        } else {
          _selectedEndDate = date;
        }
        _selectedRange = DateTimeRange(start: _selectedStartDate!, end: _selectedEndDate!);
      }
    });
  }

  void _selectToday() {
    final today = DateTime.now();
    setState(() {
      _selectedStartDate = today;
      _selectedEndDate = today;
      _selectedRange = DateTimeRange(start: today, end: today);
    });
  }

  void _applySelection() {
    if (_selectedRange != null) {
      widget.onDateRangeSelected(_selectedRange!);
      Navigator.of(context).pop();
    }
  }

  bool _isDateInRange(DateTime date) {
    if (_selectedRange == null) return false;
    return date.isAfter(_selectedRange!.start.subtract(const Duration(days: 1))) &&
           date.isBefore(_selectedRange!.end.add(const Duration(days: 1)));
  }

  bool _isDateSelected(DateTime date) {
    if (_selectedStartDate == null) return false;
    final dateOnly = DateTime(date.year, date.month, date.day);
    final startOnly = DateTime(_selectedStartDate!.year, _selectedStartDate!.month, _selectedStartDate!.day);
    final endOnly = _selectedEndDate != null 
        ? DateTime(_selectedEndDate!.year, _selectedEndDate!.month, _selectedEndDate!.day)
        : null;
    
    return dateOnly == startOnly || dateOnly == endOnly;
  }

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final lastDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    // Convert weekday: 1=Monday -> 1, 7=Sunday -> 0
    final firstWeekday = firstDayOfMonth.weekday == 7 ? 0 : firstDayOfMonth.weekday;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.chevron_left,
            color: MetanoiaDesignSystem.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Select Date Range',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
            fontWeight: MetanoiaDesignSystem.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: GradientBackground(
        child: Padding(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          child: Column(
            children: [
              // Calendar Card
              Container(
                decoration: MetanoiaDesignSystem.translucentCardDecoration,
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                child: Column(
                  children: [
                    // Month/Year Navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.chevron_left,
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                          onPressed: _previousMonth,
                        ),
                        Text(
                          '${_getMonthName(_displayedMonth.month)} ${_displayedMonth.year}',
                          style: MetanoiaDesignSystem.titleLarge.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                            fontWeight: MetanoiaDesignSystem.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.chevron_right,
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                          onPressed: _nextMonth,
                        ),
                      ],
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    
                    // Days of week header
                    Row(
                      children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                          .map((day) => Expanded(
                                child: Center(
                                  child: Text(
                                    day,
                                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                                      color: MetanoiaDesignSystem.textSecondary,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    
                    // Calendar grid
                    ...List.generate(6, (weekIndex) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingXS),
                        child: Row(
                          children: List.generate(7, (dayIndex) {
                            final dateIndex = weekIndex * 7 + dayIndex - firstWeekday + 1;
                            
                            if (dateIndex < 1 || dateIndex > daysInMonth) {
                              return Expanded(child: SizedBox());
                            }
                            
                            final date = DateTime(_displayedMonth.year, _displayedMonth.month, dateIndex);
                            final isSelected = _isDateSelected(date);
                            final isInRange = _isDateInRange(date);
                            final isToday = date.year == DateTime.now().year &&
                                          date.month == DateTime.now().month &&
                                          date.day == DateTime.now().day;
                            
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _selectDate(date),
                                child: Container(
                                  height: 40,
                                  margin: EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? MetanoiaDesignSystem.accentTeal.withOpacity(0.3)
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: isSelected
                                        ? Border.all(
                                            color: MetanoiaDesignSystem.textSecondary.withOpacity(0.5),
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$dateIndex',
                                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                        color: isSelected
                                            ? MetanoiaDesignSystem.textPrimary
                                            : MetanoiaDesignSystem.textSecondary,
                                        fontWeight: isSelected
                                            ? MetanoiaDesignSystem.semiBold
                                            : MetanoiaDesignSystem.regular,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selectToday,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MetanoiaDesignSystem.primaryDark,
                        foregroundColor: MetanoiaDesignSystem.textPrimary,
                        padding: EdgeInsets.symmetric(
                          vertical: MetanoiaDesignSystem.spacingMD,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Today',
                        style: MetanoiaDesignSystem.labelLarge.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                          fontWeight: MetanoiaDesignSystem.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingMD),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _selectedRange != null ? _applySelection : null,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selectedRange != null
                            ? MetanoiaDesignSystem.accentTeal.withOpacity(0.15)
                            : Colors.transparent,
                        foregroundColor: MetanoiaDesignSystem.textPrimary,
                        side: BorderSide(
                          color: MetanoiaDesignSystem.borderLight,
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: MetanoiaDesignSystem.spacingMD,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                        ),
                      ),
                      child: Text(
                        'Apply',
                        style: MetanoiaDesignSystem.labelLarge.copyWith(
                          color: _selectedRange != null
                              ? MetanoiaDesignSystem.textPrimary.withOpacity(0.9)
                              : MetanoiaDesignSystem.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}

