# Deploy Web App to Firebase Hosting

## Quick Deploy (5 minutes)

### Step 1: Build Flutter Web App
```bash
flutter build web --release
```

This creates the production build in `build/web/`

### Step 2: Deploy to Firebase Hosting
```bash
firebase deploy --only hosting
```

That's it! Your app will be live at:
- `https://metanoia-a3035.web.app`
- `https://metanoia-a3035.firebaseapp.com`

---

## Detailed Steps

### Prerequisites

1. **Install Firebase CLI** (if not already installed):
```bash
npm install -g firebase-tools
```

2. **Login to Firebase**:
```bash
firebase login
```

3. **Verify Firebase Project**:
```bash
firebase use metanoia-a3035
```

### Build and Deploy

1. **Build the web app**:
```bash
flutter build web --release
```

This will:
- Compile your Flutter app to JavaScript
- Optimize for production
- Create files in `build/web/`

2. **Deploy to Firebase Hosting**:
```bash
firebase deploy --only hosting
```

You'll see output like:
```
✔  Deploy complete!

Project Console: https://console.firebase.google.com/project/metanoia-a3035/overview
Hosting URL: https://metanoia-a3035.web.app
```

### Verify Deployment

1. Visit: `https://metanoia-a3035.web.app`
2. Your app should load!
3. Test signup/login flow

---

## Update Email Verification URL

After deployment, update the email verification redirect URL:

1. Go to [Firebase Console → Authentication → Templates](https://console.firebase.google.com/project/metanoia-a3035/authentication/emails)
2. Click "Email address verification"
3. Set **Action URL** to: `https://metanoia-a3035.web.app/email-verification`
4. Save

This ensures verification emails redirect to your deployed app.

---

## Troubleshooting

### Error: "No Firebase project found"
```bash
firebase use metanoia-a3035
```

### Error: "Not logged in"
```bash
firebase login
```

### Error: "Build failed"
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter build web --release
```

### Error: "Deploy failed"
- Check that `build/web` directory exists
- Verify `firebase.json` is correct
- Check Firebase Console for project status

---

## Continuous Deployment

### Option 1: Manual (Current)
```bash
flutter build web --release
firebase deploy --only hosting
```

### Option 2: Automated Script
Create `deploy.sh`:
```bash
#!/bin/bash
echo "Building Flutter web app..."
flutter build web --release

echo "Deploying to Firebase Hosting..."
firebase deploy --only hosting

echo "✅ Deployment complete!"
echo "Visit: https://metanoia-a3035.web.app"
```

Make it executable:
```bash
chmod +x deploy.sh
./deploy.sh
```

---

## After Deployment

### Update Email Verification Settings

The code already uses the correct URL, but verify in Firebase Console:

1. [Authentication → Templates → Email address verification](https://console.firebase.google.com/project/metanoia-a3035/authentication/emails)
2. Action URL should be: `https://metanoia-a3035.web.app/email-verification`
3. Or use: `https://metanoia-a3035.firebaseapp.com/__/auth/action`

### Test Email Verification

1. Sign up on the deployed app
2. Check email (should arrive in 5-10 minutes)
3. Click verification link
4. Should redirect to your deployed app and auto-verify

---

## Next Steps

After deployment:
- ✅ App is live at `https://metanoia-a3035.web.app`
- ✅ Email verification will work with deployed URL
- ✅ Share the URL with users
- ✅ Monitor Firebase Console for usage
