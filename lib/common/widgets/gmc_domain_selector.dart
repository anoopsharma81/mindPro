import 'dart:ui';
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
  
  /// Get card background gradient colors (very soft, subtle teal-tinted gradients)
  List<Color> _getCardBackgroundColors(GmcDomain domain) {
    switch (domain) {
      case GmcDomain.knowledge:
        // Very soft teal-blue gradient
        return [
          const Color(0xFF1a5a7a).withOpacity(0.15), // Very soft
          const Color(0xFF1a4a6a).withOpacity(0.08), // Extremely subtle
        ];
      case GmcDomain.safety:
        // Very soft darker teal gradient
        return [
          const Color(0xFF2a5a5a).withOpacity(0.15), // Very soft
          const Color(0xFF2a4a4a).withOpacity(0.08), // Extremely subtle
        ];
      case GmcDomain.communication:
        // Very soft teal-blue gradient
        return [
          const Color(0xFF2a5565).withOpacity(0.15), // Very soft
          const Color(0xFF1a4555).withOpacity(0.08), // Extremely subtle
        ];
      case GmcDomain.trust:
        // Very soft green-teal gradient
        return [
          const Color(0xFF2a5a5a).withOpacity(0.15), // Very soft
          const Color(0xFF1a4a4a).withOpacity(0.08), // Extremely subtle
        ];
    }
  }
  
  /// Get solid icon container background color (no gradient)
  Color _getIconSolidColor(GmcDomain domain) {
    switch (domain) {
      case GmcDomain.knowledge:
        return const Color(0xFF8B5CF6); // Solid purple
      case GmcDomain.safety:
        return const Color(0xFFFF5722); // Solid orange-red
      case GmcDomain.communication:
        return const Color(0xFF2196F3); // Solid blue
      case GmcDomain.trust:
        return const Color(0xFF10B981); // Solid emerald green
    }
  }
  
  Color _getShadowGlowColor(GmcDomain domain) {
    // Use icon solid color for shadow glow
    switch (domain) {
      case GmcDomain.knowledge:
        return const Color(0xFF8B5CF6).withOpacity(0.5); // Purple glow
      case GmcDomain.safety:
        return const Color(0xFFFF5722).withOpacity(0.5); // Orange-red glow
      case GmcDomain.communication:
        return const Color(0xFF2196F3).withOpacity(0.5); // Blue glow
      case GmcDomain.trust:
        return const Color(0xFF10B981).withOpacity(0.5); // Emerald green glow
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
            // Calculate box width based on available space with 4-unit (16px) gaps
            final spacing = 16.0; // 4-unit gap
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
                  cardBackgroundColors: _getCardBackgroundColors(domain),
                  iconSolidColor: _getIconSolidColor(domain),
                  shadowGlowColor: _getShadowGlowColor(domain),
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

class _DomainCard extends StatefulWidget {
  final GmcDomain domain;
  final bool isSelected;
  final IconData icon;
  final List<Color> cardBackgroundColors; // Teal gradient for card background
  final Color iconSolidColor; // Solid color for icon container
  final Color shadowGlowColor;
  final double width;
  final VoidCallback onTap;
  
  const _DomainCard({
    required this.domain,
    required this.isSelected,
    required this.icon,
    required this.cardBackgroundColors,
    required this.iconSolidColor,
    required this.shadowGlowColor,
    required this.width,
    required this.onTap,
  });
  
  @override
  State<_DomainCard> createState() => _DomainCardState();
}

class _DomainCardState extends State<_DomainCard>
    with TickerProviderStateMixin {
  late AnimationController _selectionController;
  late AnimationController _hoverController;
  late AnimationController _checkmarkController;
  late Animation<double> _cardScaleAnimation;
  late Animation<double> _iconScaleAnimation;
  late Animation<double> _checkmarkScaleAnimation;
  bool _isHovered = false;
  
  @override
  void initState() {
    super.initState();
    // Main selection animation for card and icon
    _selectionController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    // Hover animation for icon (105% scale)
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _cardScaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate( // Reduced from 1.05 to 1.02
      CurvedAnimation(parent: _selectionController, curve: Curves.easeOut),
    );
    
    _iconScaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate( // Reduced from 1.1 to 1.08
      CurvedAnimation(parent: _selectionController, curve: Curves.easeOut),
    );
    
    // Separate checkmark animation with zoom-in effect
    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _checkmarkScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkmarkController, curve: Curves.elasticOut),
    );
    
    if (widget.isSelected) {
      _selectionController.value = 1.0;
      _checkmarkController.value = 1.0;
    }
  }
  
  @override
  void didUpdateWidget(_DomainCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _selectionController.forward();
        _checkmarkController.forward(); // Zoom-in animation
      } else {
        _selectionController.reverse();
        _checkmarkController.reverse();
      }
    }
  }
  
  @override
  void dispose() {
    _selectionController.dispose();
    _hoverController.dispose();
    _checkmarkController.dispose();
    super.dispose();
  }
  
  void _handleHoverEnter() {
    setState(() => _isHovered = true);
    _hoverController.forward();
  }
  
  void _handleHoverExit() {
    setState(() => _isHovered = false);
    _hoverController.reverse();
  }
  
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHoverEnter(),
      onExit: (_) => _handleHoverExit(),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _selectionController,
            _hoverController,
            _checkmarkController,
          ]),
          builder: (context, child) {
            // Combine selection and hover effects for card scale
            final cardScale = widget.isSelected
                ? _cardScaleAnimation.value // 102% when selected
                : (_isHovered ? 1.01 : 1.0); // Reduced hover from 1.02 to 1.01
            
            return Transform.scale(
              scale: cardScale,
              child: Container(
                width: widget.width,
                height: 150, // Fixed height for consistent card size
                decoration: BoxDecoration(
                  // Very soft teal-tinted gradient background for card
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.cardBackgroundColors,
                  ),
                  borderRadius: BorderRadius.circular(24), // Smooth rounded corners
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08), // Extremely subtle border
                    width: 1.0,
                  ),
                  // Enhanced shadows with color-specific glows and white glow when selected
                  boxShadow: [
                    // White glow when selected (shadow-2xl effect)
                    if (widget.isSelected)
                      BoxShadow(
                        color: Colors.white.withOpacity(0.3),
                        blurRadius: 24,
                        spreadRadius: 0,
                        offset: const Offset(0, 0),
                      ),
                    // Color-specific glow
                    BoxShadow(
                      color: widget.shadowGlowColor,
                      blurRadius: widget.isSelected ? 24 : 12,
                      spreadRadius: widget.isSelected ? 3 : 0,
                      offset: const Offset(0, 4),
                    ),
                    // Depth shadow
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: widget.isSelected ? 12 : 8,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24), // Clip to prevent overflow
                child: Stack(
                  children: [
                    // Subtle decorative blur circles overlay for depth (reduced opacity)
                    Positioned(
                      top: -20,
                      right: -15,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.shadowGlowColor.withOpacity(0.1), // Much more subtle
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -15,
                      left: -10,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.shadowGlowColor.withOpacity(0.08), // Much more subtle
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                    padding: const EdgeInsets.all(24), // p-6 padding (24px)
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min, // Prevent overflow
                      children: [
                        // Properly sized icon box matching reference image
                        Transform.scale(
                          scale: widget.isSelected
                              ? _iconScaleAnimation.value // 108% when selected
                              : (_isHovered
                                  ? 1.0 + (_hoverController.value * 0.04) // 104% on hover (reduced from 105%)
                                  : 1.0),
                          child: Container(
                            width: 56, // Reduced to 56x56px to match reference
                            height: 56, // Reduced to 56x56px to match reference
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16), // Rounded corners (16px)
                              color: widget.iconSolidColor, // Solid color background (no gradient)
                              boxShadow: [
                                // Enhanced shadow-xl effects with vibrant glows
                                BoxShadow(
                                  color: widget.iconSolidColor.withOpacity(0.6),
                                  blurRadius: 16, // shadow-xl blur
                                  spreadRadius: 2,
                                  offset: const Offset(0, 4),
                                ),
                                BoxShadow(
                                  color: widget.iconSolidColor.withOpacity(0.4),
                                  blurRadius: 12,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                                // Additional depth shadow
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 8,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.icon,
                              size: 32, // Icon size 32px for 56px container
                              color: Colors.white,
                              shadows: [
                                // Enhanced drop shadow filter effect on icon for depth
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                                Shadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14), // Reduced from 16 to prevent overflow
                        // Domain name - white, centered with font-semibold (w600)
                        Flexible(
                          child: Text(
                            widget.domain.shortName,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600, // font-semibold
                              color: Colors.white,
                              height: 1.2, // Reduced from 1.3 to save space
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                    // Checkmark - white circle with green check (positioned inside card bounds)
                    if (widget.isSelected)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Transform.scale(
                          scale: _checkmarkScaleAnimation.value * 0.9, // Slightly smaller to prevent overflow
                          child: Container(
                            width: 28, // Slightly smaller
                            height: 28, // Slightly smaller
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 6,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 2),
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 18, // Slightly smaller icon
                              color: Color(0xFF10B981), // Green checkmark
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              ),
            );
          },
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
  
  Color _getIconSolidColor(GmcDomain domain) {
    switch (domain) {
      case GmcDomain.knowledge:
        return const Color(0xFF8B5CF6); // Solid purple
      case GmcDomain.safety:
        return const Color(0xFFFF5722); // Solid orange-red
      case GmcDomain.communication:
        return const Color(0xFF2196F3); // Solid blue
      case GmcDomain.trust:
        return const Color(0xFF10B981); // Solid emerald green
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (domains.isEmpty) return const SizedBox.shrink();
    
    return Wrap(
      spacing: compact ? 4 : 6,
      runSpacing: compact ? 4 : 6,
      children: domains.map((num) {
        final domain = GmcDomain.fromNumber(num);
        final iconColor = _getIconSolidColor(domain);
        
        return Container(
          padding: EdgeInsets.all(compact ? 4 : 6),
          decoration: BoxDecoration(
            color: iconColor,
            borderRadius: BorderRadius.circular(compact ? 6 : 8),
            boxShadow: [
              BoxShadow(
                color: iconColor.withOpacity(0.4),
                blurRadius: compact ? 4 : 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            _getIconForDomain(domain),
            size: compact ? 14 : 18,
            color: Colors.white,
          ),
        );
      }).toList(),
    );
  }
}

