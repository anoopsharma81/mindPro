# Jira Ticket: Add GDPR Disclosure to Mobile App

## Summary
Implement GDPR disclosure screen in onboarding flow for new user accounts to ensure compliance with UK GDPR requirements.

## Issue Type
**Feature** / **Compliance**

## Priority
**High** (Legal/Compliance requirement)

## Description

### Background
The Metanoia app processes personal data (names, emails, GMC numbers, reflections, CPD records) for UK NHS clinicians. Under UK GDPR, we must provide transparent information about data processing and user rights. While we have a comprehensive privacy policy accessible from Settings, we need to proactively show GDPR information to new users during account creation.

### Requirements
- Show GDPR disclosure screen to new users (first login after account creation)
- Display key GDPR information: data collection, usage, user rights, privacy policy link
- Allow users to acknowledge understanding (optional checkbox)
- Non-blocking approach - users can proceed with or without acknowledgment
- Only show once per account (during initial onboarding)
- Track acknowledgment status for audit purposes

### User Story
**As a** new user creating an account  
**I want to** see GDPR disclosure information during onboarding  
**So that** I understand how my data is protected and what my rights are

## Implementation Details

### Files Created
1. `lib/services/gdpr_disclosure_service.dart` - Service to manage GDPR acknowledgment status
2. `lib/services/onboarding_service.dart` - Service to track onboarding completion
3. `lib/features/onboarding/gdpr_disclosure_page.dart` - GDPR disclosure UI component
4. `lib/features/onboarding/onboarding_providers.dart` - Riverpod providers for services

### Files Modified
1. `lib/features/onboarding/onboarding_page.dart` - Added GDPR disclosure as first step
2. `lib/router.dart` - Added onboarding completion check and routing logic
3. `lib/main.dart` - Initialize Hive boxes for GDPR and onboarding storage
4. `lib/features/settings/settings_page.dart` - Added GDPR acknowledgment status display
5. `lib/features/auth/signup_page.dart` - Redirect new users to onboarding

### Technical Implementation

#### GDPR Disclosure Service
- Uses Hive for local storage (privacy-friendly, device-based)
- Tracks acknowledgment status, timestamp, and version
- Methods: `hasAcknowledged()`, `saveAcknowledgment()`, `getAcknowledgmentTimestamp()`

#### Onboarding Service
- Tracks onboarding completion status
- Prevents showing onboarding to returning users
- Methods: `hasCompletedOnboarding()`, `markOnboardingComplete()`

#### GDPR Disclosure Page
- Full-screen informational disclosure
- Key sections:
  - Data Protection & Privacy overview
  - User Rights (access, rectification, erasure, portability)
  - What We Collect / Don't Collect
  - Data Storage & Security
  - Link to full Privacy Policy
- Optional acknowledgment checkbox
- "Continue" button (always enabled - non-blocking)

#### Router Logic
- Checks onboarding completion before allowing dashboard access
- Redirects new users to `/onboarding` if not completed
- Respects onboarding completion (no infinite loops)
- Forces onboarding for accounts < 1 hour old (unless just completed)

### Flow Diagram
```
New Account Creation
    ↓
Signup Complete
    ↓
Redirect to /onboarding
    ↓
Check GDPR Status
    ├─ Not Acknowledged + Account < 1 hour old → Show GDPR Disclosure
    └─ Already Acknowledged OR Account > 1 hour old → Skip to Feature Tour
    ↓
GDPR Disclosure (if shown)
    ├─ User acknowledges (optional)
    └─ Continue to Feature Tour
    ↓
Feature Tour (6 steps)
    ↓
Complete Onboarding
    ↓
Save Completion Status
    ↓
Navigate to Dashboard
```

## Acceptance Criteria

### Functional Requirements
- [ ] GDPR disclosure appears for new accounts (created within last hour)
- [ ] GDPR disclosure does NOT appear for returning users
- [ ] Users can proceed with or without checking acknowledgment checkbox
- [ ] Privacy policy link opens full policy page
- [ ] Onboarding flow continues after GDPR disclosure
- [ ] "Get Started" button completes onboarding and navigates to dashboard
- [ ] Returning users bypass onboarding (including GDPR)
- [ ] GDPR acknowledgment status persists across app restarts

### Technical Requirements
- [ ] GDPR status stored locally using Hive (not in Firestore)
- [ ] Onboarding completion tracked locally
- [ ] Router properly redirects based on onboarding status
- [ ] No infinite redirect loops
- [ ] Error handling for storage operations
- [ ] Logging for debugging (can be removed in production)

### UI/UX Requirements
- [ ] GDPR disclosure matches app design system (GradientScaffold)
- [ ] Content is scrollable for smaller screens
- [ ] Clear visual hierarchy
- [ ] Accessible (readable text, proper contrast)
- [ ] Settings page shows GDPR acknowledgment status (if acknowledged)

### Compliance Requirements
- [ ] Information aligns with existing Privacy Policy
- [ ] Covers all required GDPR rights
- [ ] Clear explanation of data controller/processor relationship
- [ ] Non-blocking approach (informational, not mandatory consent)
- [ ] Audit trail (timestamp stored if acknowledged)

## Testing

### Test Cases

#### TC1: New Account - GDPR Display
1. Create new account via email/password signup
2. **Expected**: Redirected to onboarding, GDPR disclosure shown first
3. Click "Continue" (with or without checkbox)
4. **Expected**: Proceeds to feature tour

#### TC2: New Account - OAuth Signup
1. Create new account via Google/Apple sign-in
2. **Expected**: Redirected to onboarding, GDPR disclosure shown first
3. Complete onboarding
4. **Expected**: Navigates to dashboard

#### TC3: Returning User
1. Log in with existing account (created > 1 hour ago)
2. **Expected**: No GDPR disclosure, goes directly to dashboard (or onboarding if not completed)

#### TC4: Get Started Button
1. Complete onboarding flow
2. Click "Get Started" on last step
3. **Expected**: Saves completion, navigates to dashboard, no redirect loop

#### TC5: Acknowledgment Persistence
1. Create new account
2. Check acknowledgment checkbox and continue
3. Log out and log back in
4. **Expected**: GDPR not shown again (already acknowledged)

#### TC6: Settings Display
1. Acknowledge GDPR during onboarding
2. Go to Settings page
3. **Expected**: Shows "GDPR Disclosure - Acknowledged [Date]"

#### TC7: Privacy Policy Link
1. On GDPR disclosure page
2. Click "Full Privacy Policy" link
3. **Expected**: Opens Privacy Policy page

## Dependencies
- `hive` and `hive_flutter` (already in dependencies)
- Existing Privacy Policy page
- Existing design system components

## Notes
- GDPR disclosure is **informational** (Option B approach), not mandatory consent
- Users can always access Privacy Policy from Settings
- Acknowledgment is stored locally (device-based), not in Firestore
- Account age check (1 hour) ensures only truly new accounts see GDPR
- Router logic prevents infinite redirect loops

## Related Issues
- Privacy Policy implementation (already exists)
- Onboarding flow (already exists, enhanced with GDPR)

## Labels
`compliance`, `gdpr`, `onboarding`, `privacy`, `legal`, `mobile`

## Components
- `lib/services/gdpr_disclosure_service.dart`
- `lib/services/onboarding_service.dart`
- `lib/features/onboarding/gdpr_disclosure_page.dart`
- `lib/features/onboarding/onboarding_page.dart`
- `lib/router.dart`

## Estimated Story Points
**5 points** (Medium complexity - new services, UI component, routing logic, testing)

## Definition of Done
- [ ] Code implemented and reviewed
- [ ] All acceptance criteria met
- [ ] Unit tests written (if applicable)
- [ ] Manual testing completed (all test cases passed)
- [ ] No console errors or warnings
- [ ] Documentation updated
- [ ] GDPR acknowledgment visible in Settings (if acknowledged)
- [ ] Works on iOS, Android, and Web platforms
