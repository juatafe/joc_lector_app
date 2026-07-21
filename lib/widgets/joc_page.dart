import 'package:flutter/material.dart';

import '../theme/joc_colors.dart';
import 'responsive_layout.dart';

class JocPage extends StatelessWidget {
  const JocPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.floatingActionButton,
    this.padding = const EdgeInsets.all(24),
    this.contentType = AppContentType.general,
    this.contentMaxWidth,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final EdgeInsets padding;
  final AppContentType contentType;
  final double? contentMaxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JocColors.cream,
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: JocColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: actions,
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Stack(
          children: [
            const _JocBackgroundDecorations(),
            AppContentContainer(
              type: contentType,
              maxWidth: contentMaxWidth,
              verticalPadding: padding.vertical / 2,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _JocBackgroundDecorations extends StatelessWidget {
  const _JocBackgroundDecorations();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -80,
            left: -70,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: JocColors.lightGreen.withValues(alpha: 0.28),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -70,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: JocColors.lightGreen.withValues(alpha: 0.22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
