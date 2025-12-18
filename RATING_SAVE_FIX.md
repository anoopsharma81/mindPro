# Rating Save Fix - Firebase Functions Internal Error

**Issue**: `failed to save rating [firebase functions internal]`  
**Status**: ✅ **Fixed**

---

## Problem

When trying to save a reflection rating, the Firebase Function was failing with an internal error because:

1. **Wrong Firestore path**: The function was using `users/{uid}/reflections/{rid}` but the actual path is `profiles/{uid}/years/{year}/reflections/{rid}`
2. **Missing year parameter**: The function wasn't using the `year` parameter that was being passed
3. **Update on non-existent document**: Using `.update()` fails if the document doesn't exist

---

## Root Cause

**File**: `functions/src/apiFunctions.ts` - `reinforce` function

**Before (incorrect path)**:
```typescript
await admin.firestore()
  .collection('users')           // ❌ Wrong collection
  .doc(context.auth.uid)
  .collection('reflections')    // ❌ Missing years/{year} in path
  .doc(rid)
  .update({                      // ❌ Fails if document doesn't exist
    userRating: rating,          // ❌ Wrong field name
    ratedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
```

**Actual Firestore structure**:
```
profiles/{uid}/years/{year}/reflections/{rid}
```

---

## Fix Applied

**File**: `functions/src/apiFunctions.ts`

**Changes**:
1. ✅ Fixed path to use `profiles/{uid}/years/{year}/reflections/{rid}`
2. ✅ Added document existence check before updating
3. ✅ Changed from `.update()` to `.set()` with merge
4. ✅ Fixed field name from `userRating` to `rating`

**After (correct)**:
```typescript
const reflectionRef = admin.firestore()
  .collection('profiles')        // ✅ Correct collection
  .doc(context.auth.uid)
  .collection('years')           // ✅ Added years collection
  .doc(year)                      // ✅ Using year parameter
  .collection('reflections')
  .doc(rid);

// Check if document exists first
const doc = await reflectionRef.get();
if (!doc.exists) {
  throw new functions.https.HttpsError(
    'not-found',
    `Reflection ${rid} not found for year ${year}`
  );
}

// Update the rating using set with merge
await reflectionRef.set({
  rating: rating,                // ✅ Correct field name
  ratedAt: admin.firestore.FieldValue.serverTimestamp(),
}, { merge: true });             // ✅ Merge instead of update
```

---

## Deployment Required

The fix is in the code, but you need to **deploy the updated function** to Firebase:

### Option 1: Deploy Only the Reinforce Function (Recommended)

```bash
cd functions
npm run build
firebase deploy --only functions:reinforce
```

### Option 2: Deploy All Functions

```bash
cd functions
npm run build
firebase deploy --only functions
```

### Option 3: Using the Deploy Script

```bash
./DEPLOY_COMMANDS.sh
```

---

## Verification

After deployment, test the rating save:

1. **Open the app** and navigate to a reflection
2. **Rate the reflection** (1-5 stars)
3. **Save the reflection**
4. **Check Firebase Console** → Firestore → `profiles/{uid}/years/{year}/reflections/{rid}`
   - Should see `rating` field updated
   - Should see `ratedAt` timestamp

---

## Testing

### Test the Function Directly

You can test the function using Firebase Console:

1. Go to Firebase Console → Functions
2. Find `reinforce` function
3. Click "Test" tab
4. Use this test data:
```json
{
  "year": "2025",
  "rid": "your-reflection-id",
  "rating": 5
}
```

### Check Function Logs

```bash
firebase functions:log --only reinforce
```

Look for:
- ✅ "Rating saved" success messages
- ❌ Any error messages

---

## Files Modified

- ✅ `functions/src/apiFunctions.ts` - Fixed `reinforce` function

---

## Summary

✅ **Fixed Firestore path** to match actual structure  
✅ **Added year parameter** to path  
✅ **Added document existence check**  
✅ **Changed to set with merge** instead of update  
✅ **Fixed field name** from `userRating` to `rating`

**Next Step**: Deploy the updated function to Firebase.

---

**Fixed**: $(date)  
**Status**: Ready to deploy







