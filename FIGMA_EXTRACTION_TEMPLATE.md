# Figma Extraction Template

Use this template to extract design tokens from each Figma page before implementing.

---

## Page: [Page Name]

### Colors

| Element | Figma Value | Flutter Value | Notes |
|---------|-------------|---------------|-------|
| Background | `#0C2F37` | `Color(0xFF0C2F37)` | Main background |
| Background Gradient End | `#008b8b` | `Color(0xFF008b8b)` | Gradient end |
| Text Primary | `#F5F3F0` | `Color(0xFFF5F3F0)` | Main text |
| Text Secondary | `#B8C5C9` | `Color(0xFFB8C5C9)` | Secondary text |
| Primary Button | `#008b8b` | `Color(0xFF008b8b)` | Primary actions |
| Card Background | `rgba(245, 243, 240, 0.15)` | `.withOpacity(0.15)` | Translucent cards |
| | | | |
| | | | |

### Typography

| Element | Font Family | Size | Weight | Line Height | Letter Spacing | Flutter Style |
|---------|-------------|------|--------|-------------|----------------|---------------|
| Page Title | Inter | 28px | SemiBold | 1.3 | 0 | `headlineMedium` |
| Card Title | Inter | 18px | SemiBold | 1.4 | 0 | `titleMedium` |
| Card Subtitle | Inter | 14px | Regular | 1.5 | 0.25 | `bodyMedium` |
| Link Text | Inter | 14px | Regular | 1.5 | 0.25 | `bodyMedium` |
| Button Text | Inter | 14px | Medium | 1.4 | 0.1 | `labelMedium` |
| | | | | | | |

### Spacing

| Element | Value | Flutter Constant | Notes |
|---------|-------|------------------|-------|
| Page Padding | 16px | `spacingMD` | Outer padding |
| Card Padding | 24px | `spacingLG` | Inner card padding |
| Gap Between Sections | 64px | `spacingXXXL` | Large gaps |
| Gap Between Elements | 24px | `spacingLG` | Medium gaps |
| Small Gap | 16px | `spacingMD` | Small gaps |
| | | | |

### Components

#### Component Name: [e.g., Primary Action Card]

**Visual Properties:**
- Border Radius: `16px` → `radiusLG`
- Background: Translucent white (15% opacity)
- Border: Light border (1px)
- Shadow: [if any]

**Layout:**
- Padding: `24px` all sides
- Gap between icon and text: `16px`

**Content:**
- Icon: [size, color]
- Title: [text style]
- Subtitle: [text style]

**Flutter Implementation:**
```dart
Container(
  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
  decoration: MetanoiaDesignSystem.primaryActionCardDecoration,
  child: Row(
    children: [
      // Icon
      Container(...),
      SizedBox(width: MetanoiaDesignSystem.spacingMD),
      // Text
      Expanded(...),
    ],
  ),
)
```

---

#### Component Name: [e.g., Secondary Link]

**Visual Properties:**
- No background
- Text color: Secondary
- Arrow icon: 16px

**Layout:**
- Horizontal alignment: Center
- Gap between text and icon: `4px`

**Flutter Implementation:**
```dart
InkWell(
  onTap: () => context.go('/route'),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(...),
      SizedBox(width: MetanoiaDesignSystem.spacingXS),
      Icon(...),
    ],
  ),
)
```

---

### Layout Structure

```
┌─────────────────────────┐
│      App Bar            │
├─────────────────────────┤
│                         │
│    Page Content         │
│    (Padding: 16px)       │
│                         │
│  ┌─────────────────┐   │
│  │   Component 1   │   │
│  └─────────────────┘   │
│                         │
│  ┌─────────────────┐   │
│  │   Component 2   │   │
│  └─────────────────┘   │
│                         │
├─────────────────────────┤
│   Bottom Navigation     │
└─────────────────────────┘
```

---

### Notes

- [ ] All colors extracted
- [ ] All typography extracted
- [ ] All spacing extracted
- [ ] All components identified
- [ ] Design system updated (if needed)
- [ ] Ready to implement

---

## Quick Conversion Reference

### Colors
- Figma: `#008b8b` → Flutter: `Color(0xFF008b8b)`
- Figma: `rgba(245, 243, 240, 0.15)` → Flutter: `Color(0xFFF5F3F0).withOpacity(0.15)`

### Typography
- Figma: Inter, 18px, SemiBold → Flutter: `MetanoiaDesignSystem.titleMedium.copyWith(fontWeight: MetanoiaDesignSystem.semiBold)`

### Spacing
- Figma: 24px → Flutter: `MetanoiaDesignSystem.spacingLG`
- Figma: 16px → Flutter: `MetanoiaDesignSystem.spacingMD`
- Figma: 64px → Flutter: `MetanoiaDesignSystem.spacingXXXL`

### Border Radius
- Figma: 16px → Flutter: `MetanoiaDesignSystem.radiusLG`
- Figma: 8px → Flutter: `MetanoiaDesignSystem.radiusMD`
- Figma: 50% (circle) → Flutter: `BorderRadius.circular(999)` or `BoxShape.circle`

---

**Copy this template for each page and fill it out before implementing!**

