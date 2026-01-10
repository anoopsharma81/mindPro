import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/design_system.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});
  
  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).matchedLocation;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent, // Transparent to match theme gradient
        boxShadow: MetanoiaDesignSystem.shadowMD,
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: MetanoiaDesignSystem.spacingSM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavButton(
                icon: Icons.home,
                label: 'Home',
                route: '/',
                currentLocation: currentLocation,
                onTap: () => context.go('/'),
              ),
              _NavButton(
                icon: Icons.psychology,
                label: 'Reflections',
                route: '/reflections',
                currentLocation: currentLocation,
                onTap: () => context.go('/reflections'),
              ),
              _NavButton(
                icon: Icons.people,
                label: 'Collective Reflection',
                route: '/collective-reflection',
                currentLocation: currentLocation,
                onTap: () => context.go('/collective-reflection'),
              ),
              _NavButton(
                icon: Icons.search,
                label: 'Search',
                route: '/search',
                currentLocation: currentLocation,
                onTap: () => context.go('/search'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String currentLocation;
  final VoidCallback onTap;
  
  const _NavButton({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentLocation,
    required this.onTap,
  });
  
  bool get isActive {
    if (route == '/') {
      return currentLocation == '/';
    }
    return currentLocation.startsWith(route);
  }
  
  @override
  Widget build(BuildContext context) {
    final isActiveButton = isActive;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MetanoiaDesignSystem.spacingMD,
          vertical: MetanoiaDesignSystem.spacingSM,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26,
              color: isActiveButton
                  ? MetanoiaDesignSystem.primary
                  : const Color(0xFF6B8E8E), // Darker teal-gray for visibility
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingXS),
            Text(
              label,
              style: MetanoiaDesignSystem.labelSmall.copyWith(
                color: isActiveButton
                    ? MetanoiaDesignSystem.primary
                    : const Color(0xFF6B8E8E), // Darker teal-gray for visibility
                fontWeight: isActiveButton
                    ? MetanoiaDesignSystem.medium
                    : MetanoiaDesignSystem.regular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

