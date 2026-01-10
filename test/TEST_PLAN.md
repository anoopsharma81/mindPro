# Comprehensive Test Plan for Metanoia NHS Appraisal Assistant

## Overview
This document outlines the complete testing strategy for Metanoia, covering functional tests, integration tests, end-to-end tests, and additional test categories needed for a production-ready NHS application.

## Current Test Coverage

### ✅ Completed Tests
- **Unit Tests**: Model tests (Reflection, Profile, CPD), PHI detector tests, Repository model tests
- **Widget Tests**: Login page, basic UI component tests
- **Functional Tests**: Authentication flows, reflection creation, CPD management, Workflow tests
- **Error Handling Tests**: PHI detection error handling, form validation edge cases

---

## Test Categories

### 1. Functional Tests ✅ (Partially Complete)

#### 1.1 Authentication & User Management
- ✅ Login page validation and UI
- ✅ Signup page validation and UI
- ⚠️ **TODO**: OAuth flows (Google, Apple)
- ⚠️ **TODO**: Profile creation after OAuth sign-in
- ⚠️ **TODO**: Password reset flow
- ⚠️ **TODO**: Email verification
- ⚠️ **TODO**: Session management and auto-logout

#### 1.2 Reflections Management
- ✅ Reflection edit page UI
- ✅ Reflections list page UI
- ⚠️ **TODO**: Create reflection workflow (full flow)
- ⚠️ **TODO**: Edit existing reflection
- ⚠️ **TODO**: Delete reflection
- ⚠️ **TODO**: Duplicate reflection
- ⚠️ **TODO**: Filter reflections by GMC domain
- ⚠️ **TODO**: Search reflections
- ⚠️ **TODO**: Tag management

#### 1.3 CPD Management
- ✅ CPD edit page UI
- ✅ CPD list page UI
- ⚠️ **TODO**: Create CPD entry workflow
- ⚠️ **TODO**: Edit CPD entry
- ⚠️ **TODO**: Delete CPD entry
- ⚠️ **TODO**: Filter CPD by type and domain
- ⚠️ **TODO**: CPD hours calculation and totals
- ⚠️ **TODO**: CPD import from photo/document

#### 1.4 Voice Features
- ⚠️ **TODO**: Voice recording start/stop
- ⚠️ **TODO**: Transcription accuracy
- ⚠️ **TODO**: Live transcription display
- ⚠️ **TODO**: Audio playback
- ⚠️ **TODO**: Microphone permission handling
- ⚠️ **TODO**: Recording duration limits

#### 1.5 AI Features
- ⚠️ **TODO**: Document extraction workflow
- ⚠️ **TODO**: Photo extraction workflow
- ⚠️ **TODO**: AI draft generation and review
- ⚠️ **TODO**: Self-play improvement flow
- ⚠️ **TODO**: Learning loop generation
- ⚠️ **TODO**: Auto-tagging for CPD

#### 1.6 Search & Navigation
- ✅ Search page UI
- ⚠️ **TODO**: Search functionality (reflections and CPD)
- ⚠️ **TODO**: Filter by content type
- ⚠️ **TODO**: Navigation between pages
- ⚠️ **TODO**: Deep linking

#### 1.7 Export Functionality
- ✅ Export page UI
- ⚠️ **TODO**: PDF export generation
- ⚠️ **TODO**: DOCX export generation
- ⚠️ **TODO**: Markdown export generation
- ⚠️ **TODO**: Export by year
- ⚠️ **TODO**: Share exported document

#### 1.8 Profile & Settings
- ✅ Profile page UI
- ✅ Edit profile information (`test/features/profile/profile_page_test.dart`)
- ✅ Year configuration management (`test/features/profile/year_editor_test.dart`)
- ✅ Notification settings (`test/features/settings/settings_page_test.dart`)
- ✅ Privacy settings (`test/features/settings/settings_page_test.dart`)
- ✅ Data deletion (`test/features/settings/settings_page_test.dart`)

---

### 2. Integration Tests ⚠️ (Partially Started)

#### 2.1 Authentication Flow
- ✅ Basic auth redirect logic
- ✅ Profile creation after signup (tested with fake Firestore)
- ✅ Profile retrieval after login (tested with fake Firestore)
- ✅ OAuth provider integration (Google, Apple - profile creation tested)
- ✅ Complete authentication flow structure tests
- ⚠️ **TODO**: Full Firebase Auth integration (requires AuthService refactoring for mocking)

#### 2.2 Data Persistence
- ✅ Comprehensive repository Firestore operations tests
- ✅ Save reflection to Firestore (tested directly with fake Firestore)
- ✅ Load reflections from Firestore
- ✅ Update reflection in Firestore
- ✅ Delete reflection from Firestore
- ✅ CPD repository Firestore operations
- ✅ Profile repository Firestore operations
- ⚠️ **TODO**: Offline persistence (Firestore offline mode)
- ⚠️ **TODO**: Sync when coming back online

#### 2.3 Reflection-CPD Linking
- ✅ Basic linking UI
- ⚠️ **TODO**: Create bidirectional link
- ⚠️ **TODO**: Display linked items
- ⚠️ **TODO**: Unlink items

#### 2.4 PHI Detection Integration
- ✅ PHI detection in text fields
- ⚠️ **TODO**: PHI warning dialog behavior
- ⚠️ **TODO**: PHI logging to backend

#### 2.5 API Integration
- ⚠️ **TODO**: Document extraction API
- ⚠️ **TODO**: AI generation API
- ⚠️ **TODO**: Transcription API
- ⚠️ **TODO**: Error handling for API failures
- ⚠️ **TODO**: Retry logic

---

### 3. End-to-End (E2E) Tests ❌ (Not Started)

#### 3.1 Complete User Journeys
- ❌ **TODO**: New user onboarding flow
  - Signup → Onboarding → Create first reflection → View dashboard
- ❌ **TODO**: Create reflection workflow
  - Dashboard → New Reflection → Fill form → Save → View in list
- ❌ **TODO**: CPD tracking workflow
  - Dashboard → CPD → Add entry → Link to reflection → View totals
- ❌ **TODO**: Voice note workflow
  - Dashboard → New Reflection → Voice note → Record → Transcribe → Review → Save
- ❌ **TODO**: Document extraction workflow
  - Dashboard → New Reflection → From document → Select photo → AI processing → Review → Save
- ❌ **TODO**: Export workflow
  - Dashboard → Export → Select year → Select format → Generate → Share
- ❌ **TODO**: Search workflow
  - Dashboard → Search → Enter query → Filter results → Open result

#### 3.2 Multi-step Flows
- ❌ **TODO**: Year-end appraisal preparation
  - Review reflections → Review CPD → Export → Share with appraiser
- ❌ **TODO**: Learning loop creation
  - Reflection → Generate Learning Loop → Review sections → Save

---

### 4. Performance Tests ❌ (Not Started)

#### 4.1 Load Testing
- ❌ **TODO**: App startup time (< 3 seconds)
- ❌ **TODO**: Page navigation performance
- ❌ **TODO**: List rendering with large datasets (1000+ reflections)
- ❌ **TODO**: Search performance with large datasets
- ❌ **TODO**: Export generation time for large documents

#### 4.2 Memory Testing
- ❌ **TODO**: Memory leaks in reflection list
- ❌ **TODO**: Memory usage during voice recording
- ❌ **TODO**: Memory usage during document processing
- ❌ **TODO**: Image caching and memory management

#### 4.3 Network Performance
- ❌ **TODO**: Offline mode performance
- ❌ **TODO**: Sync performance after offline changes
- ❌ **TODO**: API response time handling
- ❌ **TODO**: Large file upload/download

---

### 5. Security Tests ✅ (Complete)

#### 5.1 Authentication Security
- ✅ **COMPLETE**: Token expiration and refresh (`test/security/authentication_security_test.dart`)
- ✅ **COMPLETE**: Session hijacking prevention (`test/security/authentication_security_test.dart`)
- ✅ **COMPLETE**: Password strength validation (`test/security/authentication_security_test.dart`)
- ✅ **COMPLETE**: Rate limiting on login attempts (`test/security/authentication_security_test.dart`)

#### 5.2 Data Security
- ✅ **COMPLETE**: PHI data encryption at rest (`test/security/data_security_test.dart`)
- ✅ **COMPLETE**: PHI data encryption in transit (`test/security/data_security_test.dart`)
- ✅ **COMPLETE**: Secure storage of credentials (`test/security/data_security_test.dart`)
- ✅ **COMPLETE**: Data isolation between users (`test/security/data_security_test.dart`)

#### 5.3 Privacy & Compliance
- ✅ **COMPLETE**: GDPR compliance (data deletion) (`test/security/privacy_compliance_test.dart`)
- ✅ **COMPLETE**: NHS Information Governance compliance (`test/security/privacy_compliance_test.dart`)
- ✅ **COMPLETE**: PHI detection accuracy (`test/security/privacy_compliance_test.dart`)
- ✅ **COMPLETE**: Audit logging for PHI access (`test/security/privacy_compliance_test.dart`)

---

### 6. Accessibility Tests ❌ (Not Started)

#### 6.1 Screen Reader Support
- ❌ **TODO**: VoiceOver (iOS) compatibility
- ❌ **TODO**: TalkBack (Android) compatibility
- ❌ **TODO**: Semantic labels for all interactive elements
- ❌ **TODO**: Form field labels

#### 6.2 Visual Accessibility
- ❌ **TODO**: Color contrast ratios (WCAG AA minimum)
- ❌ **TODO**: Text scaling support
- ❌ **TODO**: Focus indicators
- ❌ **TODO**: Keyboard navigation

#### 6.3 Motor Accessibility
- ❌ **TODO**: Touch target sizes (minimum 44x44 points)
- ❌ **TODO**: Gesture alternatives
- ❌ **TODO**: Timeout extensions

---

### 7. UI/UX Tests ❌ (Not Started)

#### 7.1 Visual Regression
- ❌ **TODO**: Screenshot comparison tests
- ❌ **TODO**: Responsive design testing
- ❌ **TODO**: Dark mode support
- ❌ **TODO**: Multi-device testing (phones, tablets)

#### 7.2 User Experience
- ❌ **TODO**: Empty state designs
- ❌ **TODO**: Loading state designs
- ❌ **TODO**: Error state designs
- ❌ **TODO**: Onboarding flow usability

---

### 8. Platform-Specific Tests ❌ (Not Started)

#### 8.1 iOS Testing
- ❌ **TODO**: iOS-specific UI components
- ❌ **TODO**: Apple Sign-In integration
- ❌ **TODO**: iOS notifications
- ❌ **TODO**: iOS file sharing

#### 8.2 Android Testing
- ❌ **TODO**: Android-specific UI components
- ❌ **TODO**: Google Sign-In integration
- ❌ **TODO**: Android notifications
- ❌ **TODO**: Android file sharing

#### 8.3 Web Testing
- ❌ **TODO**: Web-specific UI adaptations
- ❌ **TODO**: Web OAuth flows
- ❌ **TODO**: Browser compatibility
- ❌ **TODO**: PWA functionality

---

### 9. Error Handling Tests ⚠️ (Partially Started)

#### 9.1 Network Errors
- ⚠️ **TODO**: Offline error handling
- ⚠️ **TODO**: Network timeout handling
- ⚠️ **TODO**: API error responses
- ⚠️ **TODO**: Retry mechanisms

#### 9.2 Validation Errors
- ✅ Form validation tests
- ✅ PHI detection error handling tests
- ✅ Edge case handling (null, empty, long text, special chars)
- ⚠️ **TODO**: File upload errors
- ⚠️ **TODO**: Invalid data handling

#### 9.3 System Errors
- ⚠️ **TODO**: Permission denied handling
- ⚠️ **TODO**: Storage full handling
- ⚠️ **TODO**: Firebase quota exceeded

---

### 10. Regression Tests ❌ (Not Started)

#### 10.1 Critical Path Regression
- ❌ **TODO**: Smoke test suite
- ❌ **TODO**: Critical bug regression tests
- ❌ **TODO**: Known issue verification

---

## Test Execution Strategy

### Local Development
- Run unit and widget tests: `flutter test`
- Run specific test file: `flutter test test/features/auth/login_page_test.dart`
- Run with coverage: `flutter test --coverage`

### CI/CD Pipeline
- ✅ All tests must pass before merge
- ⚠️ **TODO**: Coverage threshold enforcement (target: 80%)
- ⚠️ **TODO**: E2E tests on staging environment
- ⚠️ **TODO**: Performance benchmarks

### Pre-Release Testing
- ⚠️ **TODO**: Full regression suite
- ⚠️ **TODO**: Platform-specific testing (iOS/Android/Web)
- ⚠️ **TODO**: Security audit
- ⚠️ **TODO**: Accessibility audit

---

## Test Data Management

### Test Fixtures Needed
- ✅ Sample reflections (various types)
- ✅ Sample CPD entries
- ✅ Sample user profiles
- ⚠️ **TODO**: Mock Firebase Auth responses
- ⚠️ **TODO**: Mock API responses
- ⚠️ **TODO**: Sample PHI content (for testing detection)

### Test Utilities Needed
- ✅ Mock Firebase services (fake_cloud_firestore setup complete)
- ✅ Firestore test helpers (FirestoreTestHelper, ReflectionTestData, etc.)
- ⚠️ **TODO**: Mock API services (Dio mocking with mockito)
- ✅ Test data builders (TestReflectionData, TestCpdData, TestProfileData)
- ✅ Test helpers (createTestApp, pumpAndSettleAll)
- ⚠️ **NOTE**: FirestoreService needs refactoring to accept Firestore instance for better testability

---

## Priority Recommendations

### High Priority (Before Production)
1. **Complete functional tests** for all critical user flows
2. **Integration tests** for Firebase and API interactions
3. **E2E tests** for complete user journeys
4. **Security tests** for PHI handling
5. **Error handling tests** for network and API failures

### Medium Priority (Post-Launch)
1. **Performance tests** for large datasets
2. **Accessibility tests** for WCAG compliance
3. **Visual regression tests** for UI consistency
4. **Platform-specific tests** for iOS/Android/Web

### Low Priority (Ongoing)
1. **Regression tests** for bug fixes
2. **Load testing** for scalability
3. **Usability testing** with real users

---

## Tools & Libraries Needed

### Current
- ✅ `flutter_test` - Built-in Flutter testing framework
- ✅ `mockito` - For mocking (needs setup)

### Recommended Additions
- ⚠️ **TODO**: `integration_test` - For E2E tests
- ⚠️ **TODO**: `golden_toolkit` - For visual regression tests
- ⚠️ **TODO**: `patrol` or `maestro` - For advanced E2E testing
- ⚠️ **TODO**: `flutter_test_helpers` - For test utilities
- ⚠️ **TODO**: `fake_firebase_cloud_firestore` - For Firebase mocking

---

## Test Coverage Goals

| Category | Current | Target | Status |
|----------|---------|--------|--------|
| Unit Tests | ~40% | 90% | ⚠️ |
| Widget Tests | ~25% | 80% | ⚠️ |
| Integration Tests | ~15% | 70% | ⚠️ |
| E2E Tests | 0% | 50% | ❌ |
| Overall Coverage | ~35% | 80% | ⚠️ |

---

## Next Steps

1. **Immediate** (This Sprint):
   - ✅ Created test infrastructure (helpers, data builders)
   - ✅ Added repository model tests (structure)
   - ✅ Added workflow tests (structure)
   - ✅ Added error handling tests
   - ⚠️ **IN PROGRESS**: Add mock setup for Firebase services (fake_cloud_firestore)
   - ⚠️ **TODO**: Complete integration test infrastructure

2. **Short-term** (Next Sprint):
   - Write E2E tests for critical flows
   - Add error handling tests
   - Set up CI/CD test execution

3. **Medium-term** (Next Month):
   - Performance testing setup
   - Security testing
   - Accessibility audit

4. **Long-term** (Ongoing):
   - Visual regression tests
   - Load testing
   - User acceptance testing

---

## Notes

- All tests should be deterministic (no random failures)
- Tests should run in parallel when possible
- Use dependency injection for testability
- Mock external services (Firebase, APIs)
- Use test data builders for complex objects
- Keep tests fast (< 30 seconds for full suite)

