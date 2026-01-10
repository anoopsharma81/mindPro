# Web Voice Reflection - Missing Reflections Issue 🐛

## Problem
After saving a voice reflection on web, all other reflections disappear from the reflections page. Only the new voice reflection is visible. This doesn't happen on mobile.

## Root Cause
The issue is caused by **Firestore offline persistence caching** on web combined with state not refreshing properly after navigation.

### What Happens:
1. User saves voice reflection → Goes to Firestore successfully ✅
2. User navigates to `/reflections` page
3. Page calls `_load()` → `setState(()=>_items=[])` (clears list) 
4. Calls `repo.list()` to load from Firestore
5. **Problem**: Firestore query on web might be:
   - Reading from stale offline cache
   - Not including previously saved reflections in the cache
   - Falling back to Hive which only has the newest voice reflection

## Solutions

### Solution 1: Force Reload on Navigation (Quick Fix)
Update the reflections list page to force a fresh data load when navigating back from voice transcription.

**File**: `lib/features/reflections/presentation/reflections_list_page.dart`

```dart
@override
void didChangeDependencies() {
  super.didChangeDependencies();
  // Reload when coming back from another page
  _load();
}
```

### Solution 2: Invalidate State After Saving (Better Fix)
After saving the voice reflection, invalidate the reflections provider to force a reload.

**File**: `lib/features/reflections/presentation/voice_transcription_review_page.dart`

```dart
// After creating the reflection (line 195)
await repo.create(
  title: 'Voice Note - ${now.day}/${now.month}/${now.year}',
  what: transcription,
  soWhat: '',
  nowWhat: '',
  tags: [],
);

// ADD THIS: Invalidate Riverpod state to force reload
ref.invalidate(reflectionRepositoryProvider);

// Clean up temporary file...
```

### Solution 3: Use StreamProvider for Real-time Updates (Best Fix)
Instead of manually loading reflections, use Firestore snapshots for real-time updates.

**File**: `lib/features/reflections/data/reflection_repository.dart`

```dart
/// Stream all reflections for realtime updates
Stream<List<Reflection>> streamList() {
  return _firestore
      .reflectionsFor(_year)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) {
          try {
            return Reflection.fromJson(doc.data());
          } catch (e) {
            Logger.error('Failed to parse reflection ${doc.id}', e, null);
            return null;
          }
        })
        .whereType<Reflection>()
        .toList();
  });
}
```

Then update the page to use StreamProvider instead of manual loading.

## Immediate Fix to Apply

Let me implement Solution 1 (quickest) + Solution 2 (ensures fresh data):
