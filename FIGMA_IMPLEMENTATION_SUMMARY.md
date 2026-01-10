# Figma Design Implementation - Complete Setup ✅

## What's Been Done

I've set up a complete design system infrastructure to help you convert your Figma designs to Flutter code.

### 📁 Files Created

1. **`lib/core/design_system.dart`** - Central design system file
   - Contains all design tokens (colors, typography, spacing, etc.)
   - Easy to update with Figma values
   - Used throughout the app

2. **`FIGMA_DESIGN_GUIDE.md`** - Comprehensive guide
   - Step-by-step instructions for extracting tokens from Figma
   - Detailed explanations for each design element
   - Tips and best practices

3. **`FIGMA_QUICK_START.md`** - Quick reference
   - 3-step process to get started
   - Common conversions (Figma → Flutter)
   - Testing checklist

4. **`figma_tokens_template.json`** - Template file
   - JSON structure for organizing extracted tokens
   - Can be used as a reference or filled out manually

### 🔧 Files Updated

1. **`lib/app.dart`** - Now uses design system
   - Theme now pulls from `MetanoiaDesignSystem`
   - All colors, typography, and styles centralized

2. **`lib/shared/widgets/gradient_background.dart`** - Uses design system
   - Gradient now uses `MetanoiaDesignSystem.backgroundGradient`

---

## 🎯 Next Steps for You

### 1. Extract Design Tokens from Figma (10-15 minutes)

Open your Figma file: https://www.figma.com/make/eAJM8kCnmWJB4RRpjOEpAC/Metanoia-app

**Extract these values:**

#### Colors
- Primary colors (main brand color)
- Background colors
- Text colors
- Accent colors
- Semantic colors (success, warning, error)

#### Typography
- Font family name
- Font sizes for each text style
- Font weights
- Line heights
- Letter spacing

#### Spacing & Layout
- Spacing scale (4px, 8px, 16px, etc.)
- Border radius values

#### Effects
- Shadow definitions
- Gradient definitions

### 2. Update Design System (5 minutes)

Open `lib/core/design_system.dart` and replace placeholder values with your Figma values.

**Example:**
```dart
// Find this line:
static const Color primary = Color(0xFF008b8b); // Teal - update from Figma

// Replace with your Figma color:
static const Color primary = Color(0xFF123456); // Your actual color
```

### 3. Test & Refine (5 minutes)

```bash
flutter run
```

Compare your app screens with Figma designs and adjust values as needed.

---

## 📋 Quick Reference

### Where to Find Values in Figma

1. **Colors**: Right sidebar → Fill section → Copy hex code
2. **Typography**: Right sidebar → Text section → Note size, weight, line height
3. **Spacing**: Right sidebar → Layout section → Check padding/margin
4. **Radius**: Right sidebar → Corner radius value
5. **Shadows**: Right sidebar → Effects section → Check shadow properties

### Common Conversions

| Figma | Flutter |
|-------|---------|
| `#FF004d73` | `Color(0xFF004d73)` |
| `Regular` weight | `FontWeight.w400` |
| `Medium` weight | `FontWeight.w500` |
| `Bold` weight | `FontWeight.w700` |
| `24px` line height (16px font) | `height: 1.5` |
| `8px` radius | `BorderRadius.circular(8.0)` |

---

## 🎨 Design System Structure

The design system (`lib/core/design_system.dart`) is organized into sections:

- **Colors**: All color definitions
- **Typography**: Text styles (display, headline, title, body, label)
- **Spacing**: Consistent spacing scale
- **Border Radius**: Corner radius values
- **Shadows**: Elevation/shadow definitions
- **Gradients**: Gradient definitions
- **Component Styles**: Pre-configured button, input, card styles

---

## ✅ Benefits

1. **Centralized**: All design values in one place
2. **Consistent**: Same values used throughout the app
3. **Easy Updates**: Change once, applies everywhere
4. **Type-Safe**: Compile-time checking of design values
5. **Maintainable**: Easy to update when designs change

---

## 🚀 How It Works

1. **Design System** (`design_system.dart`) defines all tokens
2. **App Theme** (`app.dart`) uses design system values
3. **Components** automatically use theme values
4. **Update design system** → Changes apply app-wide

---

## 📚 Documentation

- **`FIGMA_DESIGN_GUIDE.md`** - Detailed extraction guide
- **`FIGMA_QUICK_START.md`** - Quick reference
- **`figma_tokens_template.json`** - Token template

---

## 🆘 Troubleshooting

### App doesn't look right?
- Check that you updated values in `design_system.dart`
- Verify hex color format: `#RRGGBB` → `0xFFRRGGBB`
- Hot restart the app (`R` key) after theme changes

### Can't find a value in Figma?
- Check the right sidebar when element is selected
- Look for "Styles" panel if design tokens are set up
- Use "Inspect" mode for detailed specs

### Want to see changes immediately?
- Use Hot Reload (`r` key) for most changes
- Use Hot Restart (`R` key) for theme changes

---

## ✨ You're All Set!

The infrastructure is ready. Just:
1. Extract tokens from Figma
2. Update `lib/core/design_system.dart`
3. Test and refine

**The design system is now connected to your app theme!** 🎉

---

**Last Updated**: Setup complete
**Status**: Ready for Figma token extraction
**Next Action**: Extract tokens from Figma and update `design_system.dart`




