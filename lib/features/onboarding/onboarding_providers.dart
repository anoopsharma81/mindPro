import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/gdpr_disclosure_service.dart';
import '../../services/onboarding_service.dart';

/// Provider for GDPR disclosure service
final gdprDisclosureServiceProvider = Provider<GdprDisclosureService>((ref) {
  return GdprDisclosureService();
});

/// Provider for onboarding service
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService();
});

/// Provider to check if GDPR disclosure has been acknowledged
final hasGdprAcknowledgmentProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(gdprDisclosureServiceProvider);
  return await service.hasAcknowledged();
});

/// Provider to check if onboarding has been completed
final hasCompletedOnboardingProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(onboardingServiceProvider);
  return await service.hasCompletedOnboarding();
});
