# Figma Design Implementation Guide

This guide will help you extract design tokens from your Figma file and implement them in the Metanoia Flutter app.

## 📋 Quick Start

1. **Open your Figma file**: https://www.figma.com/make/eAJM8kCnmWJB4RRpjOEpAC/Metanoia-app
2. **Extract design tokens** (see sections below)
3. **Update `lib/core/design_system.dart`** with your Figma values
4. **Apply the design system** to your app theme

---

## 🎨 Step 1: Extract Colors from Figma

### Method 1: Using Figma's Design Tokens Panel

1. In Figma, look for a **"Design Tokens"** or **"Styles"** panel
2. Check for color styles (usually in the right sidebar)
3. Copy hex values (e.g., `#004d73`)

### Method 2: From Individual Elements

1. Select any element in Figma
2. Check the **Fill** section in the right sidebar
3. Copy the hex color code
4. Note if it's a gradient (you'll need start and end colors)

### Colors to Extract:

- **Primary Color**: Main brand color
- **Primary Dark**: Darker variant
- **Primary Light**: Lighter variant
- **Background**: Main background color
- **Surface**: Card/container background
- **Text Primary**: Main text color
- **Text Secondary**: Secondary text color
- **Accent Colors**: Any accent colors used
- **Semantic Colors**: Success, Warning, Error, Info

### Update in Code:

Edit `lib/core/design_system.dart`:

```dart
static const Color primary = Color(0xFF008b8b); // Replace with your Figma color
static const Color background = Color(0xFF0C2F37); // Replace with your Figma color
// ... etc
```

---

## 📝 Step 2: Extract Typography from Figma

### For Each Text Style:

1. Select a text element in Figma
2. Check the right sidebar for:
   - **Font Family** (e.g., "Inter", "Roboto")
   - **Font Size** (e.g., 16px, 24px)
   - **Font Weight** (e.g., Regular, Medium, Bold)
   - **Line Height** (e.g., 1.5, 24px)
   - **Letter Spacing** (e.g., 0.5px, -0.25px)

### Text Styles to Extract:

- Display Large/Medium/Small
- Headline Large/Medium/Small
- Title Large/Medium/Small
- Body Large/Medium/Small
- Label Large/Medium/Small

### Update in Code:

Edit `lib/core/design_system.dart`:

```dart
static TextStyle get headlineLarge => GoogleFonts.inter(
  fontSize: 32, // Update from Figma
  fontWeight: regular, // Update from Figma
  height: 1.3, // Update line height from Figma
  letterSpacing: 0, // Update from Figma
);
```

**Note**: If your Figma uses a different font, update the `fontFamily` constant and use the appropriate Google Fonts method.

---

## 📏 Step 3: Extract Spacing from Figma

### Method:

1. Select any element with padding/margin
2. Check the right sidebar for **Padding** or **Margin** values
3. Note the spacing scale (usually 4px or 8px increments)

### Common Spacing Values:

- XS: 4px
- SM: 8px
- MD: 16px
- LG: 24px
- XL: 32px
- XXL: 48px

### Update in Code:

```dart
static const double spacingMD = 16.0; // Update from Figma
```

---

## 🔲 Step 4: Extract Border Radius from Figma

### Method:

1. Select any element with rounded corners
2. Check the right sidebar for **Corner Radius**
3. Note the radius value (e.g., 8px, 12px, 16px)

### Update in Code:

```dart
static const double radiusMD = 12.0; // Update from Figma
```

---

## 🌈 Step 5: Extract Gradients from Figma

### Method:

1. Select an element with a gradient fill
2. Check the **Fill** section in the right sidebar
3. Note:
   - Gradient type (Linear, Radial, Angular)
   - Start color
   - End color
   - Direction/angle

### Update in Code:

```dart
static const LinearGradient backgroundGradient = LinearGradient(
  begin: Alignment.topLeft, // Update direction from Figma
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF004d73), // Start color from Figma
    Color(0xFF008b8b), // End color from Figma
  ],
);
```

---

## 🎯 Step 6: Extract Shadows/Elevation from Figma

### Method:

1. Select an element with a shadow effect
2. Check the **Effects** section in the right sidebar
3. Note:
   - Shadow color
   - Blur radius
   - X offset
   - Y offset
   - Spread (if applicable)

### Update in Code:

```dart
static List<BoxShadow> get shadowMD => [
  BoxShadow(
    color: Colors.black.withOpacity(0.1), // Update from Figma
    blurRadius: 8, // Update from Figma
    offset: const Offset(0, 4), // Update X, Y from Figma
  ),
];
```

---

## 🔧 Step 7: Apply Design System to App Theme

After updating `design_system.dart`, update `lib/app.dart` to use the design system:

```dart
import 'core/design_system.dart';

final theme = ThemeData(
  colorSchemeSeed: MetanoiaDesignSystem.primary,
  useMaterial3: true,
  scaffoldBackgroundColor: MetanoiaDesignSystem.background,
  textTheme: TextTheme(
    displayLarge: MetanoiaDesignSystem.displayLarge,
    displayMedium: MetanoiaDesignSystem.displayMedium,
    // ... etc
  ),
  // ... use other design system values
);
```

---

## 📱 Step 8: Update Component Styles

### Buttons

Check Figma for button styles:
- Primary button: Background color, text color, padding, border radius
- Secondary button: Border color, text color, padding
- Update `primaryButtonStyle` and `secondaryButtonStyle` in `design_system.dart`

### Input Fields

Check Figma for input field styles:
- Border color, focused border color, padding, border radius
- Update `inputDecorationTheme` in `design_system.dart`

### Cards

Check Figma for card styles:
- Background color, border, shadow, border radius
- Update `cardTheme` in `design_system.dart`

---

## 🚀 Step 9: Test and Refine

1. Run the app: `flutter run`
2. Compare with Figma designs
3. Adjust spacing, colors, typography as needed
4. Update `design_system.dart` and re-run

---

## 📚 Additional Resources

### Figma Plugins (Optional)

- **Figma Tokens**: Export design tokens as JSON
- **Figma to Flutter**: Generate Flutter code from Figma designs
- **Design Tokens**: Sync design tokens between Figma and code

### Manual Extraction Checklist

- [ ] Primary colors (3-5 colors)
- [ ] Background colors (2-3 colors)
- [ ] Text colors (3-4 colors)
- [ ] Accent colors (2-3 colors)
- [ ] Semantic colors (Success, Warning, Error, Info)
- [ ] Font family name
- [ ] Font sizes for all text styles
- [ ] Font weights for all text styles
- [ ] Line heights for all text styles
- [ ] Letter spacing for all text styles
- [ ] Spacing scale (XS to XXXL)
- [ ] Border radius values (XS to Round)
- [ ] Shadow definitions (SM to XL)
- [ ] Gradient definitions
- [ ] Button styles
- [ ] Input field styles
- [ ] Card styles

---

## 💡 Tips

1. **Start with colors**: Colors are the most visible change
2. **Then typography**: Font sizes and weights significantly impact the look
3. **Then spacing**: Consistent spacing makes the UI feel polished
4. **Test on device**: Always test on actual devices, not just emulators
5. **Take screenshots**: Compare Flutter app screenshots with Figma designs side-by-side

---

## 🆘 Need Help?

If you're stuck:
1. Share screenshots of your Figma design
2. Share specific values you've extracted
3. I can help update the code with your Figma values

---

**Last Updated**: Based on your Figma file structure
**Next Steps**: Extract tokens → Update `design_system.dart` → Apply to theme → Test




