# Collective Reflection Export Feature

## ✅ Feature Implemented

Added export functionality to collective reflections, matching the three-dot menu pattern used in individual reflections.

---

## Changes Made

### 1. Saved Collective Reflections Page
**File**: `lib/features/collective_reflection/presentation/saved_collective_reflections_page.dart`

#### Added Imports:
- `dart:typed_data` - For byte array handling
- `package:flutter/foundation.dart` - For `kIsWeb` platform detection
- `package:share_plus/share_plus.dart` - For mobile sharing
- `package:cross_file/cross_file.dart` - For cross-platform file handling
- `package:file_saver/file_saver.dart` - For web file saving

#### Added Export Function:
```dart
Future<void> _exportCollectiveReflection(CollectiveReflection cr) async
```
- Builds markdown content with title, date range, reflection count, and content
- Creates filename: `collective_reflection_YYYY-MM-DD_<id>.md`
- On web: Uses `FileSaver` to download the file
- On mobile: Uses share sheet to share the markdown file
- Shows success/error snackbars

#### Updated Menu:
Added "Export" option to the three-dot PopupMenu:
- Icon: `Icons.share`
- Positioned between "View" and "Rename"
- Matches the design pattern of individual reflections

---

### 2. Collective Reflection Detail Page
**File**: `lib/features/collective_reflection/presentation/collective_reflection_detail_page.dart`

#### Added Imports:
Same imports as above for export functionality

#### Added Export Function:
```dart
Future<void> _exportCollectiveReflection() async
```
- Same export logic as the list page
- Exports the currently viewed collective reflection

#### Updated AppBar:
Replaced individual edit/delete icon buttons with PopupMenuButton:
- **Before**: Separate edit and delete icon buttons
- **After**: Three-dot menu with Export, Rename, and Delete options
- Consistent UX with the list page

---

## Features

### Export Format
The exported markdown file includes:
```markdown
# [Title]

**Date Range:** [Date Range]
**Reflections:** [Count]
**Created:** [Creation Date]

---

## Content

[Full collective reflection content]
```

### Platform Support
- ✅ **Web**: Downloads .md file directly
- ✅ **iOS**: Opens share sheet for exporting
- ✅ **Android**: Opens share sheet for exporting

### User Experience
- ✅ Consistent three-dot menu pattern
- ✅ Same icon (share) as individual reflections
- ✅ Success feedback with checkmark emoji
- ✅ Error handling with user-friendly messages
- ✅ Available from both list and detail views

---

## UI Location

### Saved Collective Reflections List Page
```
[Collective Reflection Card]
  Title: "My Collective Reflection"
  Date Range: Jan 1 - Dec 31, 2024
  3 reflections • Jan 1, 2024 10:00 AM
  Content preview...
                                        [⋮]
                                         │
                                         ├─ View
                                         ├─ Export  ← NEW
                                         ├─ Rename
                                         └─ Delete
```

### Collective Reflection Detail Page
```
AppBar:
  [← Back]  Collective Reflection  [⋮]
                                     │
                                     ├─ Export  ← NEW
                                     ├─ Rename
                                     └─ Delete
```

---

## Testing Checklist

### List Page Export
- [ ] Open Saved Collective Reflections page
- [ ] Tap ⋮ on a collective reflection
- [ ] Select "Export"
- [ ] Verify file is downloaded/shared
- [ ] Check file content is correct

### Detail Page Export
- [ ] Open a collective reflection
- [ ] Tap ⋮ in app bar
- [ ] Select "Export"
- [ ] Verify file is downloaded/shared
- [ ] Check file content is correct

### Platform Testing
- [ ] Test on web (should download file)
- [ ] Test on iOS (should show share sheet)
- [ ] Test on Android (should show share sheet)

### Error Handling
- [ ] Test with network issues
- [ ] Verify error messages appear
- [ ] Check logs for error details

---

## Technical Details

### Export Function Flow
1. Build markdown content with StringBuffer
2. Convert string to UTF-8 bytes
3. Generate filename with date and ID
4. Platform check (web vs mobile)
5. Save/share file accordingly
6. Show success/error feedback

### File Naming Convention
```
collective_reflection_YYYY-MM-DD_<first8chars>.md
```
Example: `collective_reflection_2024-01-10_a3b4c5d6.md`

### Error Logging
All export errors are logged with:
- Error message
- Stack trace
- User-friendly error display

---

## Consistency with Individual Reflections

This implementation maintains consistency with the existing reflection export feature:
- ✅ Same three-dot menu pattern
- ✅ Same share icon
- ✅ Same success/error messages
- ✅ Same platform detection logic
- ✅ Same markdown export format
- ✅ Same file naming pattern

---

## Files Modified

1. `lib/features/collective_reflection/presentation/saved_collective_reflections_page.dart`
   - Added imports
   - Added `_exportCollectiveReflection()` method
   - Updated PopupMenu to include Export option

2. `lib/features/collective_reflection/presentation/collective_reflection_detail_page.dart`
   - Added imports
   - Added `_exportCollectiveReflection()` method
   - Replaced icon buttons with PopupMenu
   - Added Export, Rename, Delete menu items

---

## No Breaking Changes

- ✅ All existing functionality preserved
- ✅ No changes to data models
- ✅ No changes to repositories
- ✅ Backward compatible
- ✅ No linting errors

---

## Ready to Test

The feature is fully implemented and ready for testing on all platforms (web, iOS, Android).
