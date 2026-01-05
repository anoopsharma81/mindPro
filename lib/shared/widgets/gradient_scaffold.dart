import 'package:flutter/material.dart';
import 'gradient_background.dart';

/// A Scaffold wrapper that automatically applies the beautiful gradient background
/// Deep ocean blue (#004d73) to teal (#008b8b)
class GradientScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  const GradientScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate top padding to account for AppBar height
    final appBarHeight = appBar?.preferredSize.height ?? 0.0;
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final totalTopPadding = appBarHeight + statusBarHeight;
    
    return Scaffold(
      backgroundColor: Colors.transparent, // Transparent so gradient shows through
      extendBodyBehindAppBar: true, // Allow body to extend behind AppBar
      appBar: appBar,
      body: GradientBackground(
        child: SafeArea(
          top: false, // Don't add SafeArea top padding, we'll handle it manually
          child: Padding(
            padding: EdgeInsets.only(top: totalTopPadding),
            child: body,
          ),
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}

