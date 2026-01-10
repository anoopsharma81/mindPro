# Structured Reflection Display Guide

## Overview

All reflections in the MindPro app now use a **consistent, structured format** with glassmorphism design and color-coded sections. This applies to:
- ✅ Metanoia AI-improved reflections
- ✅ All stored reflections (existing and new)
- ✅ Reflection viewing/editing pages
- ✅ Exported reflections
- ✅ Collective reflections

## Design Pattern

### Reusable Widget

**Location:** `lib/features/reflections/presentation/widgets/structured_reflection_display.dart`

**Usage:**
```dart
import 'package:metanoia_flutter/features/reflections/presentation/widgets/structured_reflection_display.dart';

// In your widget build method:
StructuredReflectionDisplay(
  content: reflection.what, // or any reflection text
  showTitle: true, // optional, show title above content
  title: reflection.title, // optional title
)
```

### Structured Sections

The widget automatically detects and displays these sections with color-coded glassmorphism:

#### 1. 🔵 **INPUT** (Blue)
- **Icon:** FileText (description icon)
- **Color:** Blue 500 → Blue 600 gradient
- **Border:** Blue 300 at 30% opacity
- **Icon Container:** Blue 400 at 30% opacity
- **Purpose:** Data and information gathering

#### 2. 🟣 **PATTERN RECOGNITION** (Purple)
- **Icon:** Eye (remove_red_eye icon)
- **Color:** Purple 500 → Purple 600 gradient
- **Border:** Purple 300 at 30% opacity
- **Icon Container:** Purple 400 at 30% opacity
- **Purpose:** Observation and pattern detection

#### 3. 🟠 **ANALYTICAL REASONING** (Amber/Orange)
- **Icon:** BrainCircuit (psychology icon)
- **Color:** Amber 500 → Orange 600 gradient
- **Border:** Amber 300 at 30% opacity
- **Icon Container:** Amber 400 at 30% opacity
- **Purpose:** Cognitive analysis and logic

#### 4. 🔴 **BIAS FILTER** (Rose/Red)
- **Icon:** ShieldAlert (shield icon)
- **Color:** Rose 500 → Red 600 gradient
- **Border:** Rose 300 at 30% opacity
- **Icon Container:** Rose 400 at 30% opacity
- **Purpose:** Caution and protection against cognitive errors

#### 5. 🟢 **CLINICAL DECISION** (Emerald/Green)
- **Icon:** CircleCheck (check_circle icon)
- **Color:** Emerald 500 → Green 600 gradient
- **Border:** Emerald 300 at 30% opacity
- **Icon Container:** Emerald 400 at 30% opacity
- **Purpose:** Approval and decision-making

#### 6. 🔷 **LEARNING POINTS** (Indigo)
- **Icon:** Lightbulb (lightbulb icon)
- **Color:** Indigo 500 → Indigo 600 gradient
- **Border:** Indigo 300 at 30% opacity
- **Icon Container:** Indigo 400 at 30% opacity
- **Purpose:** Insights and knowledge capture

## Text Format Detection

The widget uses regex patterns to detect structured sections in reflection text:

### Structured Format
```
1. INPUT
The doctor encountered a patient presenting with progressive weakness...

2. PATTERN RECOGNITION
The doctor likely recognized a pattern of progressive weakness in the patient...

3. ANALYTICAL REASONING
The systematic approach involved considering conditions that manifest as progressive weakness...

4. BIAS FILTER
- Anchoring Bias: Avoid fixating solely on the initial diagnosis...
- Confirmation Bias: Continue the search for information...

Clinical Decision:
The recommended approach involves confirming the diagnosis through a comprehensive neurological examination...

Learning Points:
• Thoroughly evaluate patients presenting with progressive weakness
• Utilize a systematic approach combining pattern recognition and analytical reasoning
• Engage in multidisciplinary collaboration
```

### Fallback for Plain Text
If no structured sections are detected, the content is displayed in a simple glassmorphism container with proper styling.

## Glassmorphism Design Specifications

### Background Gradients
- All sections use **diagonal gradients** (topLeft → bottomRight)
- Gradient colors at **20% opacity** for glassmorphism effect
- Creates depth and modern layered look over teal background

### Borders
- All borders use **30% opacity** of the lighter variant color
- Consistent border radius from design system

### Icon Containers
- Colored background at **30% opacity**
- White icons for high contrast
- Rounded corners (radiusSM)
- 20px icon size

### Typography
- **Section titles:** bodySmall, 600 weight, 13px, textPrimary
- **Content:** bodySmall, textPrimary at 95% opacity, 1.6 line height
- **Learning Points title:** bodyMedium, 600 weight

## Usage Examples

### In Edit Page
```dart
// Display saved reflection content
if (reflection.what.isNotEmpty) {
  StructuredReflectionDisplay(
    content: reflection.what,
  )
}
```

### In List/Detail View
```dart
// Show full reflection with title
StructuredReflectionDisplay(
  content: reflection.what,
  showTitle: true,
  title: reflection.title,
)
```

### In Metanoia Improvement (Already Implemented)
```dart
// AFTER section in selfplay_runner.dart
StructuredReflectionDisplay(
  content: result['improved'] as String,
)
```

### In Export
The same parsing logic can be used to generate structured exports (Markdown, PDF, etc.)

## Benefits

### 🎨 **Consistency**
- Same visual design across all reflection views
- Users know what to expect
- Professional, polished look

### 🧠 **Cognitive Framework**
- Color coding helps users understand the reflection structure
- Visual hierarchy guides reading
- Encourages structured thinking

### ♻️ **Reusability**
- Single widget handles all reflection display
- Easy to maintain and update
- Reduces code duplication

### 🔮 **Future-Proof**
- All new reflections automatically use this format
- Existing reflections work seamlessly
- Easy to extend with new sections

## Metanoia AI Integration

When Metanoia AI improves a reflection, it automatically structures the output using these sections. The `StructuredReflectionDisplay` widget then:
1. Detects the structured format
2. Parses each section
3. Applies appropriate color coding
4. Renders with glassmorphism effects

## Maintenance

### Adding New Sections
To add a new section type:

1. Add regex pattern in `_hasStructuredSections()`
2. Add parsing logic in `_buildStructuredContent()`
3. Create new `_buildSection()` call with colors
4. Document in this guide

### Updating Colors
All colors are defined inline for clarity. To update:
1. Find the section in `structured_reflection_display.dart`
2. Update the Color() values
3. Update this documentation

### Styling Changes
All styling uses `MetanoiaDesignSystem` for consistency. Update spacing, radius, or typography through the design system.

## Testing

To test the structured display:

1. **Create a new reflection** with plain text → Should show plain container
2. **Run Metanoia improvement** → Should show structured sections with colors
3. **View improved reflection** → Structure should persist
4. **Test each section type** → Verify colors and icons match
5. **Test Learning Points** → Should have special Indigo styling

## Migration Notes

### Existing Reflections
- Plain text reflections display in simple glassmorphism container
- No migration needed - works automatically
- Encourage users to run Metanoia to add structure

### Future Enhancements
- [ ] Add structure editor for manual structuring
- [ ] Template library with pre-structured sections
- [ ] Export structured reflections to various formats
- [ ] Analytics on which sections users focus on most
- [ ] AI suggestions for improving specific sections

---

**Last Updated:** December 2025  
**Version:** 1.0.0  
**Maintainer:** MindPro Development Team


