# 🔍 Search Feature Plan - Bottom Navigation Button

## Current Status
- **Location**: Bottom navigation bar (`lib/shared/widgets/bottom_nav_bar.dart`)
- **Status**: Button exists but shows "Search coming soon" snackbar
- **Line 44-49**: TODO comment for implementation

---

## 🎯 Recommended Best Use: **Universal Search Across All Content**

### Why This Approach?
1. **User Value**: Doctors need to find specific reflections, CPD entries, or learning loops quickly
2. **Efficiency**: Single search interface instead of searching each section separately
3. **Context**: Users often remember content but not which section it's in
4. **Professional Need**: During appraisal, doctors need to quickly locate specific learning evidence

---

## 📋 Feature Scope

### **Search Across:**
1. ✅ **Reflections** (already has search in list page)
   - Title, What, So What, Now What, Tags
   - Search method exists: `ReflectionRepository.search()`

2. ⚠️ **CPD Entries** (currently only has filters, no text search)
   - Title, Notes, Type
   - Need to add: `CpdRepository.search()` method

3. ⚠️ **Learning Loops** (if stored locally)
   - Pattern name, Observations, Action, Update rules
   - Need to check if learning loops are stored in repository

---

## 🎨 UI/UX Design

### **Search Page Layout:**

```
┌─────────────────────────────────┐
│  🔍 Search                      │
├─────────────────────────────────┤
│  [Search input field...]        │
│  [Recent searches]              │
│  [Quick filters: All | R | C]  │
├─────────────────────────────────┤
│  Results:                       │
│                                 │
│  📝 Reflections (3)             │
│  ┌───────────────────────────┐  │
│  │ Title: "Case study..."    │  │
│  │ Preview: "Patient..."     │  │
│  │ Tags: #clinical #learning  │  │
│  └───────────────────────────┘  │
│                                 │
│  📚 CPD (2)                     │
│  ┌───────────────────────────┐  │
│  │ Course: "Advanced..."     │  │
│  │ 5.0 hours | Jan 2024      │  │
│  └───────────────────────────┘  │
│                                 │
│  🧠 Learning Loops (1)          │
│  ┌───────────────────────────┐  │
│  │ Pattern: "Diagnostic..." │  │
│  │ Confidence: 85%          │  │
│  └───────────────────────────┘  │
└─────────────────────────────────┘
```

### **Key Features:**
1. **Unified Search Bar**
   - Auto-focus on page open
   - Real-time search as user types (debounced)
   - Clear button (X) when text entered

2. **Content Type Filters**
   - Tabs or chips: "All" | "Reflections" | "CPD" | "Learning Loops"
   - Show count for each type

3. **Result Grouping**
   - Group results by content type
   - Show count per type
   - Collapsible sections

4. **Result Cards**
   - **Reflections**: Title, preview (first 100 chars), tags, date
   - **CPD**: Title, type, hours, date
   - **Learning Loops**: Pattern name, confidence, date

5. **Empty States**
   - No search: "Start typing to search..."
   - No results: "No results found for '[query]'"
   - Show suggestions: "Try different keywords"

6. **Navigation**
   - Tap result → Navigate to detail/edit page
   - Deep link to specific content

---

## 🛠️ Implementation Plan

### **Phase 1: Basic Universal Search** (Recommended Start)

#### Step 1: Create Search Page
- **File**: `lib/features/search/presentation/search_page.dart`
- **Route**: `/search` (add to router)

#### Step 2: Add Search Methods to Repositories

**CPD Repository** (`lib/features/cpd/data/cpd_repository.dart`):
```dart
/// Search CPD entries by query
Future<List<CpdEntry>> search(String q) async {
  final s = q.trim().toLowerCase();
  final all = await list();
  if (s.isEmpty) return all;
  return all.where((e) =>
    e.title.toLowerCase().contains(s) ||
    (e.notes?.toLowerCase().contains(s) ?? false) ||
    e.type.name.toLowerCase().contains(s)
  ).toList();
}
```

**Learning Loop Repository** (if exists):
- Similar search method for learning loops

#### Step 3: Create Search Service
- **File**: `lib/features/search/services/search_service.dart`
- Combines searches from all repositories
- Returns grouped results by type

#### Step 4: Update Bottom Nav Bar
- Change `onTap` to navigate to `/search`
- Remove TODO comment

#### Step 5: Add Route
- Update `lib/router.dart` to include `/search` route

---

### **Phase 2: Enhanced Features** (Future)

1. **Search History**
   - Store recent searches locally
   - Quick access to previous searches

2. **Advanced Filters**
   - Date range
   - GMC domain
   - Tags
   - Type (for CPD)

3. **Search Suggestions**
   - Auto-complete based on existing content
   - Tag suggestions

4. **Full-Text Search**
   - If content grows large, consider Firestore full-text search
   - Or Algolia/Elasticsearch integration

5. **AI-Powered Search**
   - Semantic search (find related content even if keywords don't match)
   - "Find reflections similar to..."

---

## 📊 Alternative Use Cases (If Not Universal Search)

### **Option 2: Quick Actions Search**
- Search for actions: "Create reflection", "Add CPD", "Generate learning loop"
- Command palette style (like VS Code Cmd+P)
- **Pros**: Fast navigation
- **Cons**: Less useful for finding existing content

### **Option 3: Tag/Filter Browser**
- Browse all tags, domains, types
- Visual filter interface
- **Pros**: Discover content
- **Cons**: Doesn't help find specific content

### **Option 4: AI Assistant Search**
- Natural language queries: "Show me reflections about diagnostic errors"
- AI interprets intent and finds relevant content
- **Pros**: Powerful, natural
- **Cons**: More complex, requires AI integration

---

## ✅ Recommendation: **Universal Search (Phase 1)**

### Why This Is Best:
1. ✅ **Immediate Value**: Solves real user need (finding content)
2. ✅ **Simple Implementation**: Reuses existing search methods
3. ✅ **Scalable**: Can add features incrementally
4. ✅ **Professional**: Matches expectations from other professional apps
5. ✅ **No AI Required**: Works offline, fast, reliable

### Implementation Priority:
- **High**: Universal search across Reflections + CPD
- **Medium**: Add Learning Loops if they're stored
- **Low**: Advanced filters, search history

---

## 🚀 Quick Start Implementation

### Files to Create:
1. `lib/features/search/presentation/search_page.dart`
2. `lib/features/search/services/search_service.dart`
3. `lib/features/search/models/search_result.dart` (optional, for type safety)

### Files to Modify:
1. `lib/shared/widgets/bottom_nav_bar.dart` - Update onTap
2. `lib/router.dart` - Add /search route
3. `lib/features/cpd/data/cpd_repository.dart` - Add search() method

### Estimated Effort:
- **Basic Implementation**: 2-3 hours
- **With Polish**: 4-5 hours

---

## 📝 Next Steps

1. ✅ Review this plan
2. ⏳ Create search page UI
3. ⏳ Add CPD search method
4. ⏳ Create search service
5. ⏳ Wire up navigation
6. ⏳ Test with real data
7. ⏳ Add empty states and error handling

---

## 💡 Future Enhancements

- **Search Analytics**: Track what users search for (privacy-respecting)
- **Smart Suggestions**: "You searched for X, did you mean Y?"
- **Export Search Results**: Save search results as PDF
- **Search Shortcuts**: Keyboard shortcuts for power users
- **Voice Search**: "Find reflections about..."

