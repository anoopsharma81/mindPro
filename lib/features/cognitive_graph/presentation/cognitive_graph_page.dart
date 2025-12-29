import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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

  // Calculate edges with strength based on shared tags/domains
  List<GraphEdge> _calculateEdges() {
    final edges = <GraphEdge>[];
    for (int i = 0; i < _reflections.length; i++) {
      for (int j = i + 1; j < _reflections.length; j++) {
        final r1 = _reflections[i];
        final r2 = _reflections[j];
        
        // Check for shared tags
        final sharedTags = r1.tags.where((tag) => r2.tags.contains(tag)).length;
        
        // Check for shared domains
        int sharedDomains = 0;
        if (r1.domains != null && r2.domains != null) {
          sharedDomains = r1.domains!.where((domain) => r2.domains!.contains(domain)).length;
        }
        
        final strength = sharedTags + sharedDomains;
        
        if (strength > 0) {
          edges.add(GraphEdge(sourceIndex: i, targetIndex: j, strength: strength));
        }
      }
    }
    return edges;
  }

  // Extract unique themes (tags + domain names)
  Set<String> _extractThemes() {
    final themes = <String>{};
    for (final reflection in _reflections) {
      themes.addAll(reflection.tags);
      if (reflection.domains != null) {
        for (final domainNum in reflection.domains!) {
          final domain = GmcDomain.fromNumber(domainNum);
          themes.add(domain.title);
        }
      }
    }
    return themes;
  }

  @override
  Widget build(BuildContext context) {
    final edges = _calculateEdges();
    final themes = _extractThemes();

    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Learning Graph',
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
                              'Create reflections to see your learning graph',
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
                        // Legend
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: MetanoiaDesignSystem.spacingMD,
                            vertical: MetanoiaDesignSystem.spacingSM,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.white.withOpacity(0.1),
                                width: 1,
                              ),
                            ),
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
                                      color: domain.color.withOpacity(0.6),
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

                        // Network Graph Visualization
                        Expanded(
                          child: LearningNetworkGraph(
                            reflections: _reflections,
                            edges: edges,
                            onNodeSelected: (reflection) {
                              // Selection handled internally
                            },
                            onViewReflection: (reflection) {
                              context.go('/reflections/${reflection.id}');
                            },
                          ),
                        ),

                        // Statistics Footer
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: MetanoiaDesignSystem.spacingMD,
                            vertical: MetanoiaDesignSystem.spacingSM,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            border: Border(
                              top: BorderSide(
                                color: Colors.white.withOpacity(0.1),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    '${_reflections.length}',
                                    style: MetanoiaDesignSystem.titleMedium.copyWith(
                                      color: MetanoiaDesignSystem.textPrimary,
                                      fontWeight: MetanoiaDesignSystem.medium,
                                    ),
                                  ),
                                  Text(
                                    'Reflections',
                                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                                      color: MetanoiaDesignSystem.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 1,
                                height: 32,
                                color: Colors.white.withOpacity(0.1),
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${edges.length}',
                                    style: MetanoiaDesignSystem.titleMedium.copyWith(
                                      color: MetanoiaDesignSystem.textPrimary,
                                      fontWeight: MetanoiaDesignSystem.medium,
                                    ),
                                  ),
                                  Text(
                                    'Connections',
                                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                                      color: MetanoiaDesignSystem.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 1,
                                height: 32,
                                color: Colors.white.withOpacity(0.1),
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${themes.length}',
                                    style: MetanoiaDesignSystem.titleMedium.copyWith(
                                      color: MetanoiaDesignSystem.textPrimary,
                                      fontWeight: MetanoiaDesignSystem.medium,
                                    ),
                                  ),
                                  Text(
                                    'Themes',
                                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                                      color: MetanoiaDesignSystem.textSecondary,
                                    ),
                                  ),
                                ],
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

class GraphEdge {
  final int sourceIndex;
  final int targetIndex;
  final int strength;

  GraphEdge({
    required this.sourceIndex,
    required this.targetIndex,
    required this.strength,
  });
}

class GraphNode {
  String id;
  double x;
  double y;
  double vx;
  double vy;
  Reflection reflection;
  double radius;

  GraphNode({
    required this.id,
    required this.x,
    required this.y,
    this.vx = 0,
    this.vy = 0,
    required this.reflection,
    required this.radius,
  });
}

class LearningNetworkGraph extends StatefulWidget {
  final List<Reflection> reflections;
  final List<GraphEdge> edges;
  final Function(Reflection)? onNodeSelected;
  final Function(Reflection)? onViewReflection;

  const LearningNetworkGraph({
    super.key,
    required this.reflections,
    required this.edges,
    this.onNodeSelected,
    this.onViewReflection,
  });

  @override
  State<LearningNetworkGraph> createState() => _LearningNetworkGraphState();
}

class _LearningNetworkGraphState extends State<LearningNetworkGraph> with SingleTickerProviderStateMixin {
  List<GraphNode> _nodes = [];
  GraphNode? _selectedNode;
  GraphNode? _hoveredNode;
  int? _draggedNodeIndex;
  bool _isDragging = false;
  late Ticker _ticker;
  Size _canvasSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_animate)..start();
  }

  @override
  void dispose() {
    _ticker.stop();
    _ticker.dispose();
    super.dispose();
  }

  void _initializeNodes(double width, double height) {
    _nodes = widget.reflections.asMap().entries.map((entry) {
      final index = entry.key;
      final reflection = entry.value;
      
      // Get contributor count (default to 0, check for collective-reflection tag)
      int contributorCount = 0;
      if (reflection.tags.contains('collective-reflection')) {
        // For collective reflections, we could count linked reflections
        // For now, default to 1
        contributorCount = 1;
      }
      
      // Radius: 25 + contributorCount * 5 (converted to logical pixels)
      final radius = (25.0 + contributorCount * 5.0) / 3.0; // Scale down for Flutter
      
      // Initial position in circle
      final angle = (2 * math.pi * index) / widget.reflections.length;
      final initialRadius = math.min(width, height) * 0.2;
      
      return GraphNode(
        id: reflection.id,
        x: width / 2 + initialRadius * math.cos(angle),
        y: height / 2 + initialRadius * math.sin(angle),
        reflection: reflection,
        radius: radius,
      );
    }).toList();
  }

  Color _getNodeColor(Reflection reflection, bool isHovered) {
    // Collective reflection - purple
    if (reflection.tags.contains('collective-reflection')) {
      return const Color(0xFF8B5CF6).withOpacity(isHovered ? 0.85 : 0.6);
    }
    
    // If has GMC domains, use first domain's color
    if (reflection.domains != null && reflection.domains!.isNotEmpty) {
      final domain = GmcDomain.fromNumber(reflection.domains!.first);
      return domain.color.withOpacity(isHovered ? 0.85 : 0.6);
    }
    
    // Default - teal
    return const Color(0xFF14B8A6).withOpacity(isHovered ? 0.85 : 0.6);
  }

  void _animate(Duration elapsed) {
    if (_nodes.isEmpty || !mounted || _canvasSize.isEmpty) return;
    
    setState(() {
      final width = _canvasSize.width;
      final height = _canvasSize.height;
      final centerX = width / 2;
      final centerY = height / 2;

      // Apply physics forces
      for (int i = 0; i < _nodes.length; i++) {
        final node = _nodes[i];
        
        // Skip if being dragged
        if (_isDragging && _draggedNodeIndex == i) continue;

        // Center force
        final dx = centerX - node.x;
        final dy = centerY - node.y;
        final distToCenter = math.sqrt(dx * dx + dy * dy);
        
        if (distToCenter > 0) {
          node.vx += (dx / distToCenter) * 0.01;
          node.vy += (dy / distToCenter) * 0.01;
        }

        // Repulsion between nodes
        for (int j = 0; j < _nodes.length; j++) {
          if (i == j) continue;
          
          final other = _nodes[j];
          final dx = other.x - node.x;
          final dy = other.y - node.y;
          final dist = math.sqrt(dx * dx + dy * dy);
          
          if (dist > 0 && dist < 200) {
            final force = (200 - dist) / dist * 0.5;
            node.vx -= (dx / dist) * force;
            node.vy -= (dy / dist) * force;
          }
        }

        // Edge attraction
        for (final edge in widget.edges) {
          if (edge.sourceIndex == i) {
            final target = _nodes[edge.targetIndex];
            final dx = target.x - node.x;
            final dy = target.y - node.y;
            final dist = math.sqrt(dx * dx + dy * dy);
            
            if (dist > 0) {
              final force = (dist - 100) / dist * 0.02 * edge.strength;
              node.vx += dx / dist * force;
              node.vy += dy / dist * force;
            }
          } else if (edge.targetIndex == i) {
            final source = _nodes[edge.sourceIndex];
            final dx = source.x - node.x;
            final dy = source.y - node.y;
            final dist = math.sqrt(dx * dx + dy * dy);
            
            if (dist > 0) {
              final force = (dist - 100) / dist * 0.02 * edge.strength;
              node.vx += dx / dist * force;
              node.vy += dy / dist * force;
            }
          }
        }

        // Apply velocity with damping
        node.x += node.vx;
        node.y += node.vy;
        node.vx *= 0.85;
        node.vy *= 0.85;

        // Keep within bounds
        node.x = math.max(node.radius, math.min(width - node.radius, node.x));
        node.y = math.max(node.radius, math.min(height - node.radius, node.y));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        
        if (_nodes.isEmpty && widget.reflections.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeNodes(constraints.maxWidth, constraints.maxHeight);
          });
        }

        return Stack(
          children: [
            // Canvas
            GestureDetector(
              onPanStart: _handlePanStart,
              onPanUpdate: _handlePanUpdate,
              onPanEnd: _handlePanEnd,
              onTapDown: _handleTapDown,
              onTapUp: _handleTapUp,
              child: MouseRegion(
                onHover: _handleMouseHover,
                onExit: (event) {
                  setState(() {
                    _hoveredNode = null;
                  });
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: NetworkGraphPainter(
                    nodes: _nodes,
                    edges: widget.edges,
                    selectedNode: _selectedNode,
                    hoveredNode: _hoveredNode,
                    getNodeColor: _getNodeColor,
                  ),
                ),
              ),
            ),

            // Info Panel
            Positioned(
              top: MetanoiaDesignSystem.spacingMD,
              left: MetanoiaDesignSystem.spacingMD,
              right: MetanoiaDesignSystem.spacingMD,
              child: Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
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

            // Selected Node Details Panel
            if (_selectedNode != null)
              Positioned(
                bottom: MetanoiaDesignSystem.spacingMD,
                left: MetanoiaDesignSystem.spacingMD,
                right: MetanoiaDesignSystem.spacingMD,
                child: _buildSelectedNodePanel(_selectedNode!),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSelectedNodePanel(GraphNode node) {
    final reflection = node.reflection;
    final dateFormat = DateFormat('d MMM yyyy', 'en_GB');

    return Container(
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reflection.title,
                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.medium,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingXS),
                    Text(
                      dateFormat.format(reflection.createdAt),
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: MetanoiaDesignSystem.textSecondary,
                ),
                onPressed: () {
                  setState(() {
                    _selectedNode = null;
                  });
                },
              ),
            ],
          ),
          if (reflection.tags.isNotEmpty) ...[
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            Wrap(
              spacing: MetanoiaDesignSystem.spacingSM,
              runSpacing: MetanoiaDesignSystem.spacingSM,
              children: reflection.tags.map((tag) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MetanoiaDesignSystem.spacingSM,
                    vertical: MetanoiaDesignSystem.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    tag,
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (reflection.domains != null && reflection.domains!.isNotEmpty) ...[
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            Wrap(
              spacing: MetanoiaDesignSystem.spacingSM,
              runSpacing: MetanoiaDesignSystem.spacingSM,
              children: reflection.domains!.map((domainNum) {
                final domain = GmcDomain.fromNumber(domainNum);
                final domainColor = domain.color;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MetanoiaDesignSystem.spacingSM,
                    vertical: MetanoiaDesignSystem.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: domainColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                    border: Border.all(
                      color: domainColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    domain.title,
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: domainColor.withOpacity(0.9),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onViewReflection?.call(reflection);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MetanoiaDesignSystem.accentTeal,
                padding: EdgeInsets.symmetric(
                  vertical: MetanoiaDesignSystem.spacingMD,
                ),
              ),
              child: Text(
                'View Full Reflection →',
                style: MetanoiaDesignSystem.labelMedium.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                  fontWeight: MetanoiaDesignSystem.medium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handlePanStart(DragStartDetails details) {
    final localPosition = details.localPosition;
    _isDragging = false;
    
    for (int i = 0; i < _nodes.length; i++) {
      final node = _nodes[i];
      final dx = node.x - localPosition.dx;
      final dy = node.y - localPosition.dy;
      final dist = math.sqrt(dx * dx + dy * dy);
      
      if (dist <= node.radius) {
        setState(() {
          _isDragging = true;
          _draggedNodeIndex = i;
          _selectedNode = node;
        });
        break;
      }
    }
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_isDragging && _draggedNodeIndex != null) {
      setState(() {
        final node = _nodes[_draggedNodeIndex!];
        node.x = details.localPosition.dx;
        node.y = details.localPosition.dy;
        node.vx = 0;
        node.vy = 0;
      });
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
      _draggedNodeIndex = null;
    });
  }

  void _handleTapDown(TapDownDetails details) {
    final localPosition = details.localPosition;
    
    for (final node in _nodes) {
      final dx = node.x - localPosition.dx;
      final dy = node.y - localPosition.dy;
      final dist = math.sqrt(dx * dx + dy * dy);
      
      if (dist <= node.radius) {
        setState(() {
          _selectedNode = node;
        });
        widget.onNodeSelected?.call(node.reflection);
        return;
      }
    }
    
    // Tap on empty space - deselect
    setState(() {
      _selectedNode = null;
    });
  }

  void _handleTapUp(TapUpDetails details) {
    // Handle tap up if needed
  }

  void _handleMouseHover(PointerEvent event) {
    final localPosition = event.localPosition;
    
    GraphNode? hovered;
    for (final node in _nodes) {
      final dx = node.x - localPosition.dx;
      final dy = node.y - localPosition.dy;
      final dist = math.sqrt(dx * dx + dy * dy);
      
      if (dist <= node.radius) {
        hovered = node;
        break;
      }
    }
    
    if (hovered != _hoveredNode) {
      setState(() {
        _hoveredNode = hovered;
      });
    }
  }
}

class NetworkGraphPainter extends CustomPainter {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final GraphNode? selectedNode;
  final GraphNode? hoveredNode;
  final Color Function(Reflection, bool) getNodeColor;
  static const ui.TextDirection _textDirection = ui.TextDirection.ltr;

  NetworkGraphPainter({
    required this.nodes,
    required this.edges,
    this.selectedNode,
    this.hoveredNode,
    required this.getNodeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw edges
    for (final edge in edges) {
      if (edge.sourceIndex >= nodes.length || edge.targetIndex >= nodes.length) continue;
      
      final source = nodes[edge.sourceIndex];
      final target = nodes[edge.targetIndex];
      
      final paint = Paint()
        ..color = Colors.white.withOpacity(0.1 + edge.strength * 0.1)
        ..strokeWidth = 1.0 + edge.strength * 0.5
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(
        Offset(source.x, source.y),
        Offset(target.x, target.y),
        paint,
      );
    }

    // Draw nodes
    for (final node in nodes) {
      final isSelected = selectedNode?.id == node.id;
      final isHovered = hoveredNode?.id == node.id;
      
      // Node circle
      final nodePaint = Paint()
        ..color = getNodeColor(node.reflection, isHovered || isSelected)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(node.x, node.y),
        node.radius,
        nodePaint,
      );
      
      // Border
      final borderPaint = Paint()
        ..color = (isSelected || isHovered)
            ? Colors.white.withOpacity(0.9)
            : Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (isSelected || isHovered) ? 3.0 : 2.0;
      
      canvas.drawCircle(
        Offset(node.x, node.y),
        node.radius,
        borderPaint,
      );

      // Draw contributor count if present (for collective reflections)
      if (node.reflection.tags.contains('collective-reflection')) {
        final textPainter = TextPainter(
          text: const TextSpan(
            text: '1', // Could be dynamic based on actual contributor count
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            node.x - textPainter.width / 2,
            node.y - textPainter.height / 2,
          ),
        );
      }

      // Draw label on hover or selection
      if (isHovered || isSelected) {
        final title = node.reflection.title.length > 30
            ? '${node.reflection.title.substring(0, 30)}...'
            : node.reflection.title;
        
        final textPainter = TextPainter(
          text: TextSpan(
            text: title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.95),
              fontSize: 11,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
          maxLines: 1,
        );
        textPainter.layout(maxWidth: 120);
        
        // Background for text
        final textWidth = textPainter.width;
        final textHeight = textPainter.height;
        final bgRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            node.x - textWidth / 2 - 4,
            node.y + node.radius + 8 - 2,
            textWidth + 8,
            textHeight + 4,
          ),
          Radius.circular(4),
        );
        
        final bgPaint = Paint()
          ..color = Colors.black.withOpacity(0.8)
          ..style = PaintingStyle.fill;
        
        canvas.drawRRect(bgRect, bgPaint);
        
        // Text
        textPainter.paint(
          canvas,
          Offset(
            node.x - textWidth / 2,
            node.y + node.radius + 10,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(NetworkGraphPainter oldDelegate) {
    return oldDelegate.nodes != nodes ||
        oldDelegate.edges != edges ||
        oldDelegate.selectedNode != selectedNode ||
        oldDelegate.hoveredNode != hoveredNode;
  }
}
