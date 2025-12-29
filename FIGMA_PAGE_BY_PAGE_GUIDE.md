# Figma Design → Flutter: Page-by-Page Implementation Guide

This guide walks you through converting your Figma designs to Flutter code, one page at a time.

---

## 🎯 Overview

**Process for Each Page:**
1. **Extract** design tokens from Figma
2. **Identify** components and layouts
3. **Update** design system (if needed)
4. **Implement** the page in Flutter
5. **Test** and refine

---

## 📋 Step-by-Step Process

### Step 1: Select a Page in Figma

Choose one page/screen to work on (e.g., Dashboard, Login, Reflections List).

### Step 2: Extract Design Tokens

For each page, extract these values:

#### A. Colors
1. Select each colored element
2. Check **Fill** section in right sidebar
3. Copy hex color (e.g., `#008b8b`)
4. Note what it's used for (background, text, button, etc.)

**Example:**
```
Dashboard Page Colors:
- Background gradient: #0C2F37 → #008b8b
- Text primary: #F5F3F0
- Primary button: #008b8b
- Card background: rgba(245, 243, 240, 0.15)
```

#### B. Typography
1. Select each text element
2. Check right sidebar for:
   - Font family (e.g., "Inter")
   - Font size (e.g., 24px, 16px)
   - Font weight (Regular, Medium, Bold)
   - Line height (e.g., 1.5)
   - Letter spacing (e.g., 0.5px)

**Example:**
```
Dashboard Typography:
- Greeting: Inter, 28px, SemiBold, line-height 1.3
- Card title: Inter, 18px, SemiBold
- Card subtitle: Inter, 14px, Regular
- Link text: Inter, 14px, Regular
```

#### C. Spacing
1. Select elements with padding/margin
2. Check **Layout** section in right sidebar
3. Note padding and margin values

**Example:**
```
Dashboard Spacing:
- Card padding: 24px
- Gap between greeting and card: 64px
- Gap between card and links: 24px
- Link spacing: 16px
```

#### D. Components
1. Identify reusable components:
   - Buttons (primary, secondary)
   - Cards
   - Input fields
   - Navigation items
   - Icons

2. Note their styles:
   - Border radius
   - Shadows
   - Colors
   - Sizes

**Example:**
```
Dashboard Components:
- Primary card: 16px radius, translucent background
- Add button: 56px circle, teal background
- Link: 14px text, arrow icon
```

### Step 3: Update Design System (If Needed)

If you find new colors, typography, or styles:

1. Open `lib/core/design_system.dart`
2. Add new values or update existing ones
3. Keep it organized by category

**Example:**
```dart
// If you find a new color
static const Color cardBackground = Color(0x26F5F3F0); // 15% opacity white

// If you find a new text style
static TextStyle get cardTitle => GoogleFonts.inter(
  fontSize: 18,
  fontWeight: semiBold,
  height: 1.3,
);
```

### Step 4: Implement the Page

#### A. Create/Update Page File

1. Open the corresponding Flutter page file
2. Import design system:
   ```dart
   import '../../core/design_system.dart';
   ```

#### B. Build Layout Structure

Start with the overall layout:

```dart
@override
Widget build(BuildContext context) {
  return GradientScaffold(
    appBar: AppBar(...), // If needed
    body: Padding(
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
      child: Column(
        children: [
          // Page content here
        ],
      ),
    ),
  );
}
```

#### C. Add Components One by One

Build each component using design system values:

```dart
// Example: Card component
Container(
  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
  decoration: MetanoiaDesignSystem.primaryActionCardDecoration,
  child: Row(
    children: [
      // Add button
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: MetanoiaDesignSystem.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(...),
      ),
      // Text content
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Title',
              style: MetanoiaDesignSystem.titleMedium.copyWith(
                fontWeight: MetanoiaDesignSystem.semiBold,
              ),
            ),
            Text(
              'Subtitle',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
)
```

### Step 5: Test and Refine

1. Run the app: `flutter run -d chrome`
2. Compare with Figma side-by-side
3. Adjust spacing, colors, typography as needed
4. Hot reload (`r` key) to see changes quickly

---

## 📱 Page-by-Page Checklist

Use this checklist for each page:

### ✅ Pre-Implementation
- [ ] Selected page in Figma
- [ ] Extracted all colors
- [ ] Extracted all typography
- [ ] Extracted all spacing values
- [ ] Identified all components
- [ ] Updated design system (if needed)

### ✅ Implementation
- [ ] Created/updated page file
- [ ] Imported design system
- [ ] Built layout structure
- [ ] Added all components
- [ ] Applied correct colors
- [ ] Applied correct typography
- [ ] Applied correct spacing
- [ ] Added interactions (onTap, etc.)

### ✅ Testing
- [ ] Ran app and compared with Figma
- [ ] Checked on different screen sizes
- [ ] Verified colors match
- [ ] Verified typography matches
- [ ] Verified spacing matches
- [ ] Tested interactions

---

## 🎨 Common Patterns

### Pattern 1: Card with Icon and Text

```dart
Container(
  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
  decoration: MetanoiaDesignSystem.translucentCardDecoration,
  child: Row(
    children: [
      // Icon container
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: MetanoiaDesignSystem.primary,
          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        ),
        child: Icon(...),
      ),
      SizedBox(width: MetanoiaDesignSystem.spacingMD),
      // Text content
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title', style: ...),
            Text('Subtitle', style: ...),
          ],
        ),
      ),
    ],
  ),
)
```

### Pattern 2: Action Link

```dart
InkWell(
  onTap: () => context.go('/route'),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        'Link text',
        style: MetanoiaDesignSystem.bodyMedium.copyWith(
          color: MetanoiaDesignSystem.textSecondary,
        ),
      ),
      SizedBox(width: MetanoiaDesignSystem.spacingXS),
      Icon(
        Icons.arrow_forward,
        size: 16,
        color: MetanoiaDesignSystem.textSecondary,
      ),
    ],
  ),
)
```

### Pattern 3: Button

```dart
ElevatedButton(
  onPressed: () {},
  style: MetanoiaDesignSystem.primaryButtonStyle,
  child: Text(
    'Button Text',
    style: MetanoiaDesignSystem.labelLarge,
  ),
)
```

---

## 📚 Example: Dashboard Page

### Step 1: Extract from Figma

**Colors:**
- Background: Gradient #0C2F37 → #008b8b
- Text: #F5F3F0
- Card: rgba(245, 243, 240, 0.15)
- Button: #008b8b

**Typography:**
- Greeting: 28px, SemiBold
- Card title: 18px, SemiBold
- Card subtitle: 14px, Regular
- Links: 14px, Regular

**Spacing:**
- Card padding: 24px
- Gap greeting→card: 64px
- Gap card→links: 24px

**Components:**
- Primary card with add button
- Secondary action links

### Step 2: Update Design System

Already done! ✅

### Step 3: Implement

Already done! ✅ See `lib/features/dashboard/dashboard_page.dart`

---

## 🔄 Workflow Tips

### 1. Start with One Page
Don't try to do everything at once. Complete one page fully before moving to the next.

### 2. Extract First, Code Later
Spend time extracting all values from Figma before coding. This prevents going back and forth.

### 3. Use Design System
Always use design system values instead of hardcoding. This ensures consistency.

### 4. Test Frequently
Run the app often and compare with Figma. Catch issues early.

### 5. Document Changes
If you add new design tokens, document them in the design system file.

---

## 🆘 Troubleshooting

### Colors Don't Match?
- Check hex format: Figma `#008b8b` → Flutter `Color(0xFF008b8b)`
- Verify opacity: Figma `rgba(245, 243, 240, 0.15)` → Flutter `.withOpacity(0.15)`

### Typography Doesn't Look Right?
- Check font family is loaded (Google Fonts)
- Verify font size is in pixels (not points)
- Check line height is ratio (not pixels)

### Spacing is Off?
- Verify spacing values match Figma exactly
- Check if padding/margin is applied correctly
- Use design system spacing constants

### Components Don't Match?
- Compare border radius values
- Check shadow values
- Verify colors and opacity

---

## 📝 Quick Reference

### Extract from Figma:
1. **Colors**: Right sidebar → Fill → Copy hex
2. **Typography**: Right sidebar → Text → Note size/weight/line-height
3. **Spacing**: Right sidebar → Layout → Check padding/margin
4. **Components**: Note border radius, shadows, sizes

### Update Design System:
- Add to `lib/core/design_system.dart`
- Keep organized by category
- Use descriptive names

### Implement Page:
- Import design system
- Use design system values
- Build components step by step
- Test frequently

---

## ✅ Next Steps

1. **Choose a page** to implement next
2. **Extract values** from Figma
3. **Update design system** if needed
4. **Implement** the page
5. **Test** and refine
6. **Repeat** for next page

---

**Remember**: Take it one page at a time. Quality over speed! 🎨

