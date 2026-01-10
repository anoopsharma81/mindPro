# Extract Figma Values - Step by Step

To see your Figma design changes in the app, we need to extract the actual values from Figma and update the design system.

## 🎯 Quick Steps

### 1. Open Your Figma File
https://www.figma.com/make/eAJM8kCnmWJB4RRpjOEpAC/Metanoia-app

### 2. Extract These Values

#### Colors (Most Important!)
1. Select any colored element in Figma
2. Check the right sidebar → **Fill** section
3. Copy the hex color (e.g., `#004d73`)
4. Tell me which color it is (primary, background, text, etc.)

#### Typography
1. Select any text element
2. Check right sidebar for:
   - Font size (e.g., 16px, 24px)
   - Font weight (Regular, Medium, Bold)
   - Line height
3. Tell me the text style (headline, body, label, etc.)

#### Spacing
1. Select any element with padding/margin
2. Check spacing values
3. Note the spacing scale used

### 3. Share the Values

**Option A: Share specific values**
Tell me:
- "Primary color: #123456"
- "Background: #789ABC"
- "Headline font size: 32px"
- etc.

**Option B: Share screenshots**
Take screenshots of Figma showing:
- Color styles panel
- Typography styles
- Spacing values

### 4. I'll Update the Design System

Once you share the values, I'll update `lib/core/design_system.dart` and the changes will appear immediately!

---

## 🔍 What to Look For in Figma

### Colors to Extract:
- ✅ Primary color (main brand color)
- ✅ Background color
- ✅ Text colors (primary, secondary)
- ✅ Button colors
- ✅ Accent colors

### Typography to Extract:
- ✅ Font family name
- ✅ Headline sizes (Large, Medium, Small)
- ✅ Body text sizes
- ✅ Font weights

### Spacing:
- ✅ Common padding values
- ✅ Margin between elements
- ✅ Border radius values

---

## 💡 Quick Test

After I update the values, run:
```bash
flutter run -d chrome
```

You should see the changes immediately!




