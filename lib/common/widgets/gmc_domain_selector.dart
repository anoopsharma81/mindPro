import 'package:flutter/material.dart';
import '../models/gmc_domain.dart';

/// Multi-select widget for GMC domains with large card design matching Figma
class GmcDomainSelector extends StatelessWidget {
  final List<int> selectedDomains;
  final ValueChanged<List<int>> onChanged;
  
  const GmcDomainSelector({
    super.key,
    required this.selectedDomains,
    required this.onChanged,
  });
  
  IconData _getIconForDomain(GmcDomain domain) {
    switch (domain) {
      case GmcDomain.knowledge:
        return Icons.menu_book; // Book/knowledge icon
      case GmcDomain.safety:
        return Icons.shield; // Shield for safety
      case GmcDomain.communication:
        return Icons.chat_bubble; // Chat bubble for communication
      case GmcDomain.trust:
        return Icons.handshake; // Handshake for trust
    }
  }
  
  Color _getBackgroundColor(GmcDomain domain) {
    switch (domain) {
      case GmcDomain.knowledge:
        return const Color(0xFF7C3AED); // Purple 600-700
      case GmcDomain.safety:
        return const Color(0xFF8B4513); // Rust/Brown-Red
      case GmcDomain.communication:
        return const Color(0xFF1E3A4C); // Dark Teal/Slate
      case GmcDomain.trust:
        return const Color(0xFF065F46); // Dark Green 800-900
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GMC Domains',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Which areas of Good Medical Practice does this reflection address?',
          style: TextStyle(
            fontSize: 15,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            // Calculate box width based on available space
            final spacing = 18.0;
            final boxWidth = (constraints.maxWidth - spacing) / 2;
            
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: GmcDomain.values.map((domain) {
                final isSelected = selectedDomains.contains(domain.number);
                return _DomainCard(
                  domain: domain,
                  isSelected: isSelected,
                  icon: _getIconForDomain(domain),
                  backgroundColor: _getBackgroundColor(domain),
                  width: boxWidth,
                  onTap: () {
                    final newDomains = List<int>.from(selectedDomains);
                    if (isSelected) {
                      newDomains.remove(domain.number);
                    } else {
                      newDomains.add(domain.number);
                    }
                    newDomains.sort();
                    onChanged(newDomains);
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _DomainCard extends StatelessWidget {
  final GmcDomain domain;
  final bool isSelected;
  final IconData icon;
  final Color backgroundColor;
  final double width;
  final VoidCallback onTap;
  
  const _DomainCard({
    required this.domain,
    required this.isSelected,
    required this.icon,
    required this.backgroundColor,
    required this.width,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 150, // Fixed height for consistent card size
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(24), // Large rounded corners (rounded-3xl)
          border: Border.all(
            color: Colors.white.withOpacity(0.15), // Subtle lighter border
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(24), // Generous padding (p-6)
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon - centered at top
                  Icon(
                    icon,
                    size: 44, // Medium-large icon (40-48px)
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 16),
                  // Domain name - white, centered
                  Text(
                    domain.shortName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            // Checkmark - white circle with green check in top-right corner
            if (isSelected)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 20,
                    color: Color(0xFF10B981), // Green checkmark
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Display widget for GMC domain chips (read-only)
class GmcDomainChips extends StatelessWidget {
  final List<int> domains;
  final bool compact;
  
  const GmcDomainChips({
    super.key,
    required this.domains,
    this.compact = false,
  });
  
  @override
  Widget build(BuildContext context) {
    if (domains.isEmpty) return const SizedBox.shrink();
    
    return Wrap(
      spacing: compact ? 3 : 4,
      runSpacing: compact ? 3 : 4,
      children: domains.map((num) {
        final domain = GmcDomain.fromNumber(num);
        return Chip(
          label: Text(
            compact ? domain.number.toString() : domain.shortName,
            style: TextStyle(
              fontSize: compact ? 10 : 12,
              fontWeight: compact ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
          backgroundColor: domain.backgroundColor,
          side: BorderSide(color: domain.borderColor, width: compact ? 0.5 : 1),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          padding: compact 
            ? const EdgeInsets.symmetric(horizontal: 4, vertical: 0)
            : null,
          labelPadding: compact
            ? const EdgeInsets.symmetric(horizontal: 2, vertical: 0)
            : null,
        );
      }).toList(),
    );
  }
}

