import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../reflections/data/reflection_repository.dart';
import '../../reflections/data/reflection.dart';
import '../../../common/models/gmc_domain.dart';

class CognitiveGraphPage extends ConsumerStatefulWidget {
  const CognitiveGraphPage({super.key});

  @override
  ConsumerState<CognitiveGraphPage> createState() => _CognitiveGraphPageState();
}

class _CognitiveGraphPageState extends ConsumerState<CognitiveGraphPage> {
  List<Reflection> _reflections = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReflections();
  }

  Future<void> _loadReflections() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(reflectionRepositoryProvider);
      final reflections = await repo.list();
      
      if (!mounted) return;
      setState(() {
        _reflections = reflections;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Calculate connections between reflections based on shared tags/domains
  List<Connection> _calculateConnections() {
    final connections = <Connection>[];
    for (int i = 0; i < _reflections.length; i++) {
      for (int j = i + 1; j < _reflections.length; j++) {
        final r1 = _reflections[i];
        final r2 = _reflections[j];
        
        // Connect if they share tags or domains
        bool hasSharedTag = r1.tags.any((tag) => r2.tags.contains(tag));
        bool hasSharedDomain = false;
        if (r1.domains != null && r2.domains != null) {
          hasSharedDomain = r1.domains!.any((domain) => r2.domains!.contains(domain));
        }
        
        if (hasSharedTag || hasSharedDomain) {
          connections.add(Connection(i, j));
        }
      }
    }
    return connections;
  }

  // Extract unique themes from tags
  Set<String> _extractThemes() {
    final themes = <String>{};
    for (final reflection in _reflections) {
      themes.addAll(reflection.tags);
    }
    return themes;
  }

  @override
  Widget build(BuildContext context) {
    final connections = _calculateConnections();
    final themes = _extractThemes();

    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Cognitive Graph',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
            fontWeight: MetanoiaDesignSystem.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textPrimary,
          ),
          onPressed: () => context.go('/'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: MetanoiaDesignSystem.accentTeal,
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: MetanoiaDesignSystem.semanticError,
                        ),
                        SizedBox(height: MetanoiaDesignSystem.spacingMD),
                        Text(
                          'Error loading reflections',
                          style: MetanoiaDesignSystem.titleMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                        SizedBox(height: MetanoiaDesignSystem.spacingSM),
                        Text(
                          _error!,
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            color: MetanoiaDesignSystem.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: MetanoiaDesignSystem.spacingLG),
                        ElevatedButton(
                          onPressed: _loadReflections,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MetanoiaDesignSystem.accentTeal,
                          ),
                          child: Text(
                            'Retry',
                            style: MetanoiaDesignSystem.labelLarge.copyWith(
                              color: MetanoiaDesignSystem.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : _reflections.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.psychology_outlined,
                              size: 64,
                              color: MetanoiaDesignSystem.textSecondary,
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingMD),
                            Text(
                              'No reflections yet',
                              style: MetanoiaDesignSystem.titleMedium.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingSM),
                            Text(
                              'Create reflections to see your cognitive graph',
                              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                color: MetanoiaDesignSystem.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingLG),
                            ElevatedButton(
                              onPressed: () => context.go('/reflections/input-method'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: MetanoiaDesignSystem.accentTeal,
                              ),
                              child: Text(
                                'Create Reflection',
                                style: MetanoiaDesignSystem.labelLarge.copyWith(
                                  color: MetanoiaDesignSystem.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        // Legend - framed by horizontal lines
                        Column(
                          children: [
                            // Top horizontal line
                            Container(
                              height: 1,
                              color: MetanoiaDesignSystem.borderLight.withOpacity(0.3),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: MetanoiaDesignSystem.spacingLG,
                                vertical: MetanoiaDesignSystem.spacingMD,
                              ),
                              child: Wrap(
                                spacing: MetanoiaDesignSystem.spacingMD,
                                runSpacing: MetanoiaDesignSystem.spacingSM,
                                alignment: WrapAlignment.center,
                                children: GmcDomain.values.map((domain) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: domain.color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: MetanoiaDesignSystem.spacingXS),
                                      Text(
                                        domain.shortName,
                                        style: MetanoiaDesignSystem.bodySmall.copyWith(
                                          color: MetanoiaDesignSystem.textSecondary,
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                            // Bottom horizontal line
                            Container(
                              height: 1,
                              color: MetanoiaDesignSystem.borderLight.withOpacity(0.3),
                            ),
                          ],
                        ),

                        // Instruction Box
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MetanoiaDesignSystem.spacingLG,
                            vertical: MetanoiaDesignSystem.spacingSM,
                          ),
                          child: Container(
                            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                            decoration: BoxDecoration(
                              color: MetanoiaDesignSystem.surfaceDark.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                              border: Border.all(
                                color: MetanoiaDesignSystem.borderLight.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Drag nodes to explore • Click to select • Connections show shared themes',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),

                        // Network Graph Visualization
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                            child: CognitiveNetworkGraph(
                              reflections: _reflections,
                              connections: connections,
                              onNodeTap: (reflection) {
                                context.go('/reflections/${reflection.id}');
                              },
                            ),
                          ),
                        ),

                        // Statistics Footer
                        Container(
                          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                          decoration: BoxDecoration(
                            color: MetanoiaDesignSystem.surfaceDark.withOpacity(0.1),
                            border: Border(
                              top: BorderSide(
                                color: MetanoiaDesignSystem.borderLight.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Text(
                                '${_reflections.length} Reflections',
                                style: MetanoiaDesignSystem.bodySmall.copyWith(
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                              ),
                              Text(
                                '${connections.length} Connections',
                                style: MetanoiaDesignSystem.bodySmall.copyWith(
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                              ),
                              Text(
                                '${themes.length} Themes',
                                style: MetanoiaDesignSystem.bodySmall.copyWith(
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}

class Connection {
  final int fromIndex;
  final int toIndex;

  Connection(this.fromIndex, this.toIndex);
}

class CognitiveNetworkGraph extends StatefulWidget {
  final List<Reflection> reflections;
  final List<Connection> connections;
  final Function(Reflection)? onNodeTap;

  const CognitiveNetworkGraph({
    super.key,
    required this.reflections,
    required this.connections,
    this.onNodeTap,
  });

  @override
  State<CognitiveNetworkGraph> createState() => _CognitiveNetworkGraphState();
}

class _CognitiveNetworkGraphState extends State<CognitiveNetworkGraph> {
  List<NodePosition>? _nodePositions;
  int? _selectedNodeIndex;
  Offset? _dragStart;
  int? _draggedNodeIndex;
  int? _tappedNodeIndex; // Track which node was tapped

  @override
  void initState() {
    super.initState();
    // Positions will be initialized in build() when we have constraints
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Initialize positions on first build
        _nodePositions ??= List.generate(
          widget.reflections.length,
          (index) => NodePosition(offset: Offset.zero),
        );

        // Center the graph
        if (_nodePositions!.isEmpty) {
          return Center(
            child: Text(
              'No reflections to display',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
          );
        }

        // Adjust positions to center in available space
        final centerX = constraints.maxWidth / 2;
        final centerY = constraints.maxHeight / 2;
        final radius = math.min(constraints.maxWidth, constraints.maxHeight) * 0.35;

        // Initialize positions if not set (first build)
        if (_nodePositions![0].offset == Offset.zero) {
          _initializeNodesWithConstraints(centerX, centerY, radius);
        }

        return GestureDetector(
          onTapDown: _handleTapDown,
          onPanStart: _handlePanStart,
          onPanUpdate: _handlePanUpdate,
          onPanEnd: _handlePanEnd,
          onTap: _handleTap,
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: NetworkGraphPainter(
              reflections: widget.reflections,
              connections: widget.connections,
              nodePositions: _nodePositions!.map((np) => np.offset).toList(),
              selectedNodeIndex: _selectedNodeIndex,
            ),
          ),
        );
      },
    );
  }

  void _initializeNodesWithConstraints(double centerX, double centerY, double radius) {
    _nodePositions = List.generate(
      widget.reflections.length,
      (index) {
        final angle = (2 * math.pi * index) / widget.reflections.length;
        return NodePosition(
          offset: Offset(
            centerX + radius * math.cos(angle),
            centerY + radius * math.sin(angle),
          ),
        );
      },
    );
  }

  void _handlePanStart(DragStartDetails details) {
    final localPosition = details.localPosition;
    if (_nodePositions == null) return;
    
    // Clear tapped node index since this is a drag, not a tap
    _tappedNodeIndex = null;
    
    // Find which node was touched
    for (int i = 0; i < _nodePositions!.length; i++) {
      final nodePos = _nodePositions![i].offset;
      final distance = (localPosition - nodePos).distance;
      if (distance < 30) { // Node radius + padding
        setState(() {
          _draggedNodeIndex = i;
          _selectedNodeIndex = i; // Select node when dragging starts
          _dragStart = localPosition;
        });
        break;
      }
    }
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_draggedNodeIndex != null && _dragStart != null && _nodePositions != null) {
      setState(() {
        final delta = details.localPosition - _dragStart!;
        final currentPos = _nodePositions![_draggedNodeIndex!].offset;
        _nodePositions![_draggedNodeIndex!] = NodePosition(
          offset: currentPos + delta,
        );
        _dragStart = details.localPosition;
      });
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() {
      _draggedNodeIndex = null;
      _dragStart = null;
    });
    // Reset tapped node index after drag ends
    _tappedNodeIndex = null;
  }

  void _handleTapDown(TapDownDetails details) {
    final localPosition = details.localPosition;
    if (_nodePositions == null) return;
    
    // Find which node was tapped
    for (int i = 0; i < _nodePositions!.length; i++) {
      final nodePos = _nodePositions![i].offset;
      final distance = (localPosition - nodePos).distance;
      if (distance < 30) {
        _tappedNodeIndex = i;
        setState(() {
          _selectedNodeIndex = i;
        });
        break;
      }
    }
  }

  void _handleTap() {
    // Navigate to reflection detail if a node was tapped (and not dragged)
    if (_tappedNodeIndex != null &&
        _draggedNodeIndex == null && // Only navigate if it wasn't a drag
        _tappedNodeIndex! < widget.reflections.length &&
        widget.onNodeTap != null) {
      widget.onNodeTap!(widget.reflections[_tappedNodeIndex!]);
    }
    _tappedNodeIndex = null; // Reset after handling
  }
}

class NodePosition {
  Offset offset;

  NodePosition({required this.offset});
}

class NetworkGraphPainter extends CustomPainter {
  final List<Reflection> reflections;
  final List<Connection> connections;
  final List<Offset> nodePositions;
  final int? selectedNodeIndex;

  NetworkGraphPainter({
    required this.reflections,
    required this.connections,
    required this.nodePositions,
    this.selectedNodeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw connections (edges) first
    final connectionPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (final connection in connections) {
      if (connection.fromIndex < nodePositions.length &&
          connection.toIndex < nodePositions.length) {
        final from = nodePositions[connection.fromIndex];
        final to = nodePositions[connection.toIndex];
        canvas.drawLine(from, to, connectionPaint);
      }
    }

    // Draw nodes
    for (int i = 0; i < reflections.length && i < nodePositions.length; i++) {
      final reflection = reflections[i];
      final position = nodePositions[i];
      final isSelected = selectedNodeIndex == i;

      // Determine node color based on primary domain
      Color nodeColor;
      if (reflection.domains != null && reflection.domains!.isNotEmpty) {
        final domain = GmcDomain.fromNumber(reflection.domains!.first);
        nodeColor = domain.color;
      } else {
        nodeColor = MetanoiaDesignSystem.textSecondary;
      }

      // Determine node size (larger if selected or has more domains)
      double nodeRadius = 16.0;
      if (isSelected) {
        nodeRadius = 20.0;
      } else if (reflection.domains != null && reflection.domains!.length > 1) {
        nodeRadius = 18.0;
      }

      // Draw node
      final nodePaint = Paint()
        ..color = nodeColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(position, nodeRadius, nodePaint);

      // Draw border if selected
      if (isSelected) {
        final borderPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;
        canvas.drawCircle(position, nodeRadius + 2, borderPaint);
      }

      // Draw node label (domain number if available)
      if (reflection.domains != null && reflection.domains!.isNotEmpty) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${reflection.domains!.first}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            position.dx - textPainter.width / 2,
            position.dy - textPainter.height / 2,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(NetworkGraphPainter oldDelegate) {
    return oldDelegate.nodePositions != nodePositions ||
        oldDelegate.selectedNodeIndex != selectedNodeIndex;
  }
}
