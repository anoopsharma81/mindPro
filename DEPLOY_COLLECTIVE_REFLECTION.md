# Deploy Collective Reflection Firebase Function

## Quick Deploy

The `generateCollectiveReflection` function is ready to deploy. Run:

```bash
cd /Users/gbc/code/mindPro
firebase login --reauth
firebase deploy --only functions:generateCollectiveReflection
```

## What Was Changed

1. ✅ Added `generateCollectiveReflection` function to `functions/src/apiFunctions.ts`
2. ✅ Exported function in `functions/src/index.ts`
3. ✅ Updated API service to use only Firebase Functions (removed HTTP backend fallback)
4. ✅ Function builds successfully

## Function Details

- **Name**: `generateCollectiveReflection`
- **Region**: `europe-west2` (London)
- **Timeout**: 120 seconds
- **Memory**: 512MB
- **Secrets**: `OPENAI_API_KEY` (must be set)
- **Model**: GPT-4o-mini

## Verify Deployment

After deployment, verify the function exists:

```bash
firebase functions:list
```

You should see `generateCollectiveReflection` in the list.

## Test the Function

Once deployed, the Collective Reflection page should work automatically. The app is configured to use Firebase Functions at:
- `https://europe-west2-mindclon-dev.cloudfunctions.net`

## Troubleshooting

If deployment fails:
1. Make sure you're logged in: `firebase login --reauth`
2. Check Firebase project: `firebase use`
3. Verify secrets are set: `firebase functions:secrets:access OPENAI_API_KEY`
4. Check function logs: `firebase functions:log --only generateCollectiveReflection`







