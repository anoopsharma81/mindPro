# How to Select Pages in Figma

This guide helps you navigate your Figma file and identify which pages/screens to implement.

---

## 🎯 Your App Pages (Complete List)

Based on your Flutter app, here are all the pages you should look for in Figma:

### ✅ **Priority 1: Core Pages** (Start Here)
1. **Dashboard** (`/`) - Home screen with greeting and "Begin reflection" card
2. **Login** (`/login`) - Authentication screen
3. **Reflections List** (`/reflections`) - List of all reflections
4. **Reflection Edit** (`/reflections/new` or `/reflections/:id`) - Create/edit reflection

### ✅ **Priority 2: Main Features**
5. **Collective Reflection** (`/collective-reflection`) - Create collective reflection
6. **Saved Collective Reflections** (`/collective-reflection/saved`) - List of saved collective reflections
7. **CPD List** (`/cpd`) - List of CPD entries
8. **CPD Edit** (`/cpd/new` or `/cpd/:id`) - Create/edit CPD entry
9. **Search** (`/search`) - Search page
10. **Profile** (`/profile`) - User profile page

### ✅ **Priority 3: Secondary Pages**
11. **Sign Up** (`/signup`) - Registration screen
12. **Settings** (`/settings`) - App settings
13. **Notifications** (`/notifications`) - Notifications list
14. **Export** (`/export`) - Export page
15. **Metanoia Reflections List** (`/metanoia`) - Metanoia-specific reflections
16. **Learning Loop** (`/reflections/:id/learning-loop`) - Learning loop analysis

---

## 📱 How to Find Pages in Figma

### Method 1: Using the Layers Panel (Left Sidebar)

1. **Open your Figma file**: https://www.figma.com/make/eAJM8kCnmWJB4RRpjOEpAC/Metanoia-app

2. **Look at the left sidebar** - You'll see:
   ```
   📁 Pages (top level)
     📄 Page 1
     📄 Page 2
     📄 Mobile Screens
     📄 Desktop Screens
   ```

3. **Click on a page** to see its frames/artboards:
   ```
   📄 Mobile Screens
     📱 Dashboard
     📱 Login
     📱 Reflections List
     📱 Reflection Edit
   ```

4. **Click on a frame** (e.g., "Dashboard") to select it

### Method 2: Using Frames/Artboards

1. **Look for frames** on the canvas - These are usually:
   - Named frames (e.g., "Dashboard", "Login")
   - Mobile-sized frames (375x812px for iPhone)
   - Desktop-sized frames (1440x1024px for web)

2. **Click directly on a frame** on the canvas to select it

3. **Check the frame name** in the top toolbar or layers panel

### Method 3: Using Figma's Navigation

1. **Use the canvas zoom** to see all frames at once
2. **Look for frame names** - Usually displayed above each frame
3. **Use the frame picker** (if available) - Dropdown in top toolbar

---

## 🔍 Identifying Pages in Figma

### Look for These Indicators:

1. **Frame Names**: 
   - "Dashboard", "Home", "Main Screen"
   - "Login", "Sign In", "Authentication"
   - "Reflections", "Reflections List"
   - "Create Reflection", "Edit Reflection"

2. **Frame Sizes**:
   - Mobile: 375x812px (iPhone), 360x640px (Android)
   - Tablet: 768x1024px (iPad)
   - Desktop: 1440x1024px, 1920x1080px

3. **Visual Content**:
   - **Dashboard**: Greeting, "Begin reflection" card, navigation
   - **Login**: Email/password fields, sign-in button
   - **Reflections List**: List of cards, search bar, FAB button
   - **Reflection Edit**: Form fields, save button

---

## 📋 Recommended Order

### Start with these pages (in order):

1. ✅ **Dashboard** - Already done! (You've seen this in Figma)
2. **Reflections List** - Main content page
3. **Reflection Edit** - Form page
4. **Login** - Authentication (if different from current)
5. **Collective Reflection** - Feature page
6. **CPD List** - Feature page
7. **Search** - Utility page
8. **Profile** - Settings page

---

## 🎨 What to Look For in Each Page

When you select a page in Figma, check for:

### Visual Elements:
- [ ] Background colors/gradients
- [ ] Text styles (headings, body, labels)
- [ ] Buttons (primary, secondary)
- [ ] Cards/containers
- [ ] Icons
- [ ] Images/illustrations

### Layout:
- [ ] Padding/margins
- [ ] Spacing between elements
- [ ] Alignment (left, center, right)
- [ ] Grid/column structure

### Components:
- [ ] Navigation bar (top/bottom)
- [ ] App bar/header
- [ ] Cards
- [ ] Input fields
- [ ] Buttons
- [ ] Lists

---

## 💡 Quick Tips

### Tip 1: Use Figma's Frame Outliner
- Enable "Show frame outlines" to see all frames clearly
- Helps identify page boundaries

### Tip 2: Check Frame Names
- Frames are usually named after the page (e.g., "Dashboard", "Login")
- Look for naming patterns in your Figma file

### Tip 3: Use Figma's Pages Feature
- Some Figma files organize screens into separate "Pages"
- Check the Pages panel (top left) to switch between page groups

### Tip 4: Look for Prototype Links
- If your Figma has prototypes, click through to see page flow
- Helps understand which pages connect to which

---

## 🚀 Next Steps

1. **Open your Figma file**
2. **Navigate to find pages** using the methods above
3. **Select one page** (start with Dashboard or Reflections List)
4. **Extract design tokens** using `FIGMA_EXTRACTION_TEMPLATE.md`
5. **Implement the page** using `FIGMA_PAGE_BY_PAGE_GUIDE.md`

---

## 📝 Page Selection Checklist

Before starting implementation:

- [ ] Opened Figma file
- [ ] Found the page I want to implement
- [ ] Selected the page frame
- [ ] Identified all visual elements
- [ ] Ready to extract design tokens

---

## 🆘 Can't Find a Page?

If you can't find a specific page in Figma:

1. **Check different pages** in the Pages panel
2. **Look for variations** (e.g., "Dashboard v2", "Dashboard Final")
3. **Check if it's in a different frame size** (mobile vs desktop)
4. **Ask your designer** for the exact frame name
5. **Use the search** in Figma (Cmd/Ctrl + F) to search for page names

---

**Ready to start?** Select a page in Figma and move to Step 2: Extract Design Tokens! 🎨



