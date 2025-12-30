import 'package:flutter/material.dart';
import '../models/gmc_domain.dart';

/// Multi-select widget for GMC domains with large card design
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
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GMC Domains',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Which areas of Good Medical Practice does this reflection address?',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: GmcDomain.values.map((domain) {
            final isSelected = selectedDomains.contains(domain.number);
            return _DomainCard(
              domain: domain,
              isSelected: isSelected,
              icon: _getIconForDomain(domain),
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
        ),
      ],
    );
  }
}

class _DomainCard extends StatelessWidget {
  final GmcDomain domain;
  final bool isSelected;
  final IconData icon;
  final VoidCallback onTap;
  
  const _DomainCard({
    required this.domain,
    required this.isSelected,
    required this.icon,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: domain.color.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? Colors.white.withOpacity(0.5) 
                : domain.color.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Icon(
                    icon,
                    size: 32,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 12),
                  // Domain name
                  Text(
                    domain.shortName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Checkmark
            if (isSelected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 18,
                    color: domain.color,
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
      spacing: 4,
      runSpacing: 4,
      children: domains.map((num) {
        final domain = GmcDomain.fromNumber(num);
        return Chip(
          label: Text(
            compact ? domain.number.toString() : domain.shortName,
            style: const TextStyle(fontSize: 12),
          ),
          backgroundColor: domain.backgroundColor,
          side: BorderSide(color: domain.borderColor, width: 1),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }
}

