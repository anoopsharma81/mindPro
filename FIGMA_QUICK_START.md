# Figma Design → Flutter App: Quick Start Guide

## 🚀 3-Step Process

### Step 1: Extract Design Tokens from Figma (5-10 minutes)

1. **Open your Figma file**: https://www.figma.com/make/eAJM8kCnmWJB4RRpjOEpAC/Metanoia-app

2. **Extract Colors**:
   - Select any colored element
   - Copy hex values from the Fill section
   - Update `lib/core/design_system.dart` colors section

3. **Extract Typography**:
   - Select text elements
   - Note: Font family, size, weight, line height
   - Update text styles in `design_system.dart`

4. **Extract Spacing & Radius**:
   - Check padding/margin values
   - Check corner radius values
   - Update spacing and radius constants

### Step 2: Update Design System File (2-5 minutes)

Open `lib/core/design_system.dart` and replace the placeholder values with your Figma values.

**Example**:
```dart
// Before (placeholder)
static const Color primary = Color(0xFF008b8b);

// After (from Figma)
static const Color primary = Color(0xFF123456); // Your Figma color
```

### Step 3: Test & Refine (5 minutes)

```bash
flutter run
```

Compare your app with Figma designs and adjust as needed.

---

## 📋 Extraction Checklist

### Colors (from Figma Styles Panel or Elements)
- [ ] Primary color
- [ ] Primary dark/light variants
- [ ] Background colors
- [ ] Surface colors
- [ ] Text colors (primary, secondary, tertiary)
- [ ] Accent colors
- [ ] Semantic colors (success, warning, error)

### Typography (from Text Elements)
- [ ] Font family name
- [ ] Font sizes (for each text style)
- [ ] Font weights (300, 400, 500, 600, 700)
- [ ] Line heights
- [ ] Letter spacing

### Spacing (from Padding/Margin)
- [ ] Spacing scale (4px, 8px, 16px, 24px, etc.)

### Border Radius (from Corner Radius)
- [ ] Small radius (buttons)
- [ ] Medium radius (cards)
- [ ] Large radius (modals)

### Shadows (from Effects)
- [ ] Shadow colors
- [ ] Blur radius
- [ ] X/Y offsets

### Gradients (from Fill Effects)
- [ ] Gradient colors
- [ ] Gradient direction

---

## 🎯 Common Figma → Flutter Conversions

### Colors
- Figma: `#FF004d73` → Flutter: `Color(0xFF004d73)`
- Figma: `rgba(0, 77, 115, 1)` → Flutter: `Color(0xFF004d73)`

### Font Weights
- Figma: "Regular" → Flutter: `FontWeight.w400`
- Figma: "Medium" → Flutter: `FontWeight.w500`
- Figma: "Bold" → Flutter: `FontWeight.w700`
- Figma: "Light" → Flutter: `FontWeight.w300`

### Line Height
- Figma: "24px" with "16px" font → Flutter: `height: 1.5` (24/16)
- Figma: "Auto" → Flutter: `height: 1.2` (default)

### Border Radius
- Figma: "8px" → Flutter: `BorderRadius.circular(8.0)`
- Figma: "50%" → Flutter: `BorderRadius.circular(999.0)`

---

## 📱 Testing Your Changes

After updating `design_system.dart`:

1. **Hot Reload**: Press `r` in terminal (or save file)
2. **Check each screen**:
   - Login page
   - Dashboard
   - Reflections list
   - Reflection edit
   - CPD pages

3. **Compare side-by-side**:
   - Take screenshot of Flutter app
   - Compare with Figma design
   - Adjust values as needed

---

## 🆘 Need Help?

### Can't find a value in Figma?
- Check the **right sidebar** when element is selected
- Look for **"Styles"** panel (if design tokens are set up)
- Check **"Inspect"** mode for detailed specs

### Value doesn't look right?
- Double-check hex color format: `#RRGGBB` → `0xFFRRGGBB`
- Verify font size is in pixels (not points)
- Check line height is ratio (not pixels)

### Want to see changes immediately?
- Use Flutter's **Hot Reload** (`r` key)
- Or **Hot Restart** (`R` key) for theme changes

---

## 📚 Next Steps

1. ✅ Extract tokens from Figma
2. ✅ Update `lib/core/design_system.dart`
3. ✅ Test app
4. ✅ Refine based on comparison
5. ✅ Update component styles (buttons, inputs, cards)

**You're all set!** The design system is now connected to your app theme. Any changes to `design_system.dart` will automatically apply throughout the app.




