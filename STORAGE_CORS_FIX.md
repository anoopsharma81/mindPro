# Fix Firebase Storage CORS for Flutter Web

## Problem

The `EncodingError: The source image cannot be decoded` error occurs when loading profile pictures on Flutter web. This is caused by **CORS (Cross-Origin Resource Sharing)** restrictions.

## Solution

Configure CORS on your Firebase Storage bucket to allow cross-origin requests.

## Quick Fix (Automated Script)

1. **Install Google Cloud SDK** (if not already installed):
   ```bash
   # macOS
   brew install google-cloud-sdk
   
   # Or download from: https://cloud.google.com/sdk/docs/install
   ```

2. **Authenticate with Google Cloud**:
   ```bash
   gcloud auth login
   gcloud config set project mindclon-dev
   ```

3. **Run the CORS fix script**:
   ```bash
   ./fix_storage_cors.sh
   ```

## Manual Fix (Alternative)

If you prefer to do it manually:

1. **Create a CORS configuration file** (`cors-config.json`):
   ```json
   [
     {
       "origin": ["*"],
       "method": ["GET", "HEAD", "OPTIONS"],
       "responseHeader": ["Content-Type", "Authorization"],
       "maxAgeSeconds": 3600
     }
   ]
   ```

2. **Apply the configuration**:
   ```bash
   gsutil cors set cors-config.json gs://mindclon-dev.appspot.com
   ```

3. **Verify it worked**:
   ```bash
   gsutil cors get gs://mindclon-dev.appspot.com
   ```

## What This Does

- Allows all origins (`"origin": ["*"]`) to request images
- Permits GET, HEAD, and OPTIONS methods
- Includes necessary response headers
- Sets cache time to 1 hour

## Security Note

Using `"origin": ["*"]` allows any website to load your images. If you want to restrict it to your Flutter web app only, replace `"*"` with your specific domain, e.g.:
```json
"origin": ["https://your-app.web.app", "https://your-app.firebaseapp.com", "http://localhost"]
```

## Verify the Fix

After applying CORS:

1. **Hot restart your Flutter app** (not just hot reload)
2. **Upload a new profile picture**
3. **Check if the image displays correctly**

The image should now load without the `EncodingError`.

## Troubleshooting

### "gsutil: command not found"
- Install Google Cloud SDK (see above)

### "Access Denied" or "Permission Denied"
- Make sure you're authenticated: `gcloud auth login`
- Make sure you have the correct project: `gcloud config set project mindclon-dev`
- You need to be a Firebase project owner or have Storage Admin permissions

### "Bucket not found"
- Check your Firebase project ID in Firebase Console
- Update `PROJECT_ID` in `fix_storage_cors.sh` if needed

### Still seeing the error after fixing CORS?
- Clear your browser cache
- Hard refresh the page (Cmd+Shift+R on Mac, Ctrl+Shift+R on Windows)
- Try uploading a new profile picture (old corrupted files won't be fixed)
