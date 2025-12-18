# How to Get Web Client ID for Google Sign-In

## Quick Steps (2 minutes)

### Step 1: Go to Firebase Console

**Direct Link:**
https://console.firebase.google.com/project/mindclon-dev/settings/general

### Step 2: Find Your Web App

1. **Scroll down** to **"Your apps"** section
2. **Look for Web app** (</> icon)
3. If you don't see one, click **"Add app"** → **Web** (</> icon)

### Step 3: Get Web Client ID

**Option A: From Firebase Console**
1. Click on your **Web app** in the list
2. Look for **"Web Client ID"** in the config
3. Should look like: `639783242016-xxxxxxxxxxxxx.apps.googleusercontent.com`

**Option B: From Google Cloud Console**
1. Go to: https://console.cloud.google.com/apis/credentials?project=mindclon-dev
2. Look for **OAuth 2.0 Client IDs**
3. Find the one for **Web application**
4. Copy the **Client ID**
5. Should start with: `639783242016-`

### Step 4: Update web/index.html

Replace line 38 in `web/index.html`:

```html
<!-- Change from: -->
<meta name="google-signin-client_id" content="639783242016-REPLACE_WITH_ACTUAL_WEB_CLIENT_ID.apps.googleusercontent.com">

<!-- To (with your actual client ID): -->
<meta name="google-signin-client_id" content="639783242016-xxxxxxxxxxxxx.apps.googleusercontent.com">
```

### Step 5: Restart App

```bash
# Hot restart (press 'R' in terminal)
# Or full restart:
flutter run
```

---

## What to Look For

✅ **Correct client ID:**
- Starts with `639783242016-` (your project number)
- Ends with `.apps.googleusercontent.com`
- Found in Firebase Console → Project Settings → General → Your apps → Web app

❌ **Wrong client ID:**
- Starts with `1083790628363-` (different project)
- Doesn't match your Firebase project number

---

## If You Don't Have a Web App

### Create One:

1. **Firebase Console** → **Project Settings** → **General**
2. **"Your apps"** section → **"Add app"** → **Web** (</> icon)
3. **Register app:**
   - App nickname: `Metanoia Web`
   - Click **"Register app"**
4. **Copy the config:**
   - Look for **"Web Client ID"** in the Firebase config
   - Copy it
5. **Add to `web/index.html`** (line 38)

---

## Verify It's Correct

After updating, the client ID should:
- ✅ Start with `639783242016-` (matches your project number)
- ✅ Match the Web Client ID in Firebase Console
- ✅ Be from the same project as your iOS app

**Then Google Sign-In will work!** ✅







