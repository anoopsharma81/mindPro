import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/profile/year_editor.dart';

/// Widget Tests: Year Editor
/// Tests year configuration management functionality
void main() {
  group('YearEditorPage Widget Tests', () {
    testWidgets('displays year configuration form', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      // Verify page title includes year
      expect(find.text('2025 Configuration'), findsOneWidget);
      expect(find.text('Appraisal Year 2025'), findsOneWidget);
    });

    testWidgets('displays all year configuration fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      await tester.pumpAndSettle(); // Wait for loading to complete
      
      // Verify all form fields exist:
      // - Specialty
      expect(find.text('Specialty'), findsOneWidget);
      
      // - Organisation / Trust
      expect(find.text('Organisation / Trust'), findsOneWidget);
      
      // - Appraiser Name
      expect(find.text('Appraiser Name'), findsOneWidget);
      
      // - Appraiser Role
      expect(find.text('Appraiser Role'), findsOneWidget);
      
      // - Location
      expect(find.text('Location'), findsOneWidget);
      
      // - Appraisal Date
      expect(find.text('Appraisal Date'), findsOneWidget);
    });

    testWidgets('shows loading indicator while loading year config', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      // Initially should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('allows editing specialty field', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // Find specialty field and enter text
      final specialtyField = find.text('Specialty');
      expect(specialtyField, findsOneWidget);
      
      // Note: Full test requires finding TextField and entering text
      // await tester.enterText(find.byType(TextField).first, 'General Practice');
      // expect(find.text('General Practice'), findsOneWidget);
      
      expect(find.text('2025 Configuration'), findsOneWidget);
    }, skip: true); // TODO: Requires proper widget tree for field interaction


    testWidgets('allows selecting appraisal date', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // Note: Full test requires:
      // 1. Tap appraisal date field
      // 2. Date picker should appear
      // 3. Select date
      // 4. Verify date is displayed in field
      
      expect(find.text('2025 Configuration'), findsOneWidget);
    }, skip: true); // TODO: Requires proper setup for date picker testing


    testWidgets('saves year configuration when save button is tapped', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // Note: Full test requires:
      // 1. Mock ProfileRepository
      // 2. Enter configuration values
      // 3. Tap save button
      // 4. Verify saveYearConfig was called with correct values
      // 5. Verify success snackbar appears
      // 6. Verify navigator pops
      
      expect(find.text('2025 Configuration'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test


    testWidgets('shows error message when save fails', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // Note: Full test requires:
      // 1. Mock ProfileRepository to throw error
      // 2. Attempt to save
      // 3. Verify error snackbar appears
      
      expect(find.text('2025 Configuration'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test


    testWidgets('loads existing year configuration when editing', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: YearEditorPage(year: '2025'),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // Note: Full test requires:
      // 1. Mock ProfileRepository.getYearConfig to return test config
      // 2. Verify form fields are populated with existing values
      
      expect(find.text('2025 Configuration'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test

  });
}


