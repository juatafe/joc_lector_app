import 'package:flutter/material.dart';

enum ResponsiveSize { mobile, tablet, desktop, wideDesktop }

enum AppContentType { general, form, authentication, longText, management }

abstract final class ResponsiveBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
  static const double wideDesktop = 1440;

  static ResponsiveSize fromWidth(double width) {
    if (width < tablet) return ResponsiveSize.mobile;
    if (width < desktop) return ResponsiveSize.tablet;
    if (width < wideDesktop) return ResponsiveSize.desktop;
    return ResponsiveSize.wideDesktop;
  }

  static ResponsiveSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppContentWidths {
  static const double general = 1200;
  static const double form = 720;
  static const double authentication = 560;
  static const double longText = 760;
  static const double management = 1200;
  static const double simpleDialog = 560;
  static const double listDialog = 860;

  static double forType(AppContentType type) => switch (type) {
    AppContentType.general => general,
    AppContentType.form => form,
    AppContentType.authentication => authentication,
    AppContentType.longText => longText,
    AppContentType.management => management,
  };
}

class AppContentContainer extends StatelessWidget {
  const AppContentContainer({
    super.key,
    required this.child,
    this.type = AppContentType.general,
    this.maxWidth,
    this.verticalPadding = AppSpacing.lg,
    this.alignment = Alignment.topCenter,
    this.applyHorizontalPadding = true,
  });

  final Widget child;
  final AppContentType type;
  final double? maxWidth;
  final double verticalPadding;
  final Alignment alignment;
  final bool applyHorizontalPadding;

  static double horizontalPaddingFor(double width) {
    final size = ResponsiveBreakpoints.fromWidth(width);
    return switch (size) {
      ResponsiveSize.mobile => AppSpacing.md,
      ResponsiveSize.tablet => AppSpacing.lg,
      ResponsiveSize.desktop || ResponsiveSize.wideDesktop => AppSpacing.xl,
    };
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = applyHorizontalPadding
            ? horizontalPaddingFor(constraints.maxWidth)
            : 0.0;
        return Align(
          alignment: alignment,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontal,
              vertical: verticalPadding,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth ?? AppContentWidths.forType(type),
              ),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        );
      },
    );
  }
}

class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    this.appBar,
    this.body,
    this.backgroundColor,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.contentType = AppContentType.general,
    this.contentMaxWidth,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final AppContentType contentType;
  final double? contentMaxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: body == null
          ? null
          : AppContentContainer(
              type: contentType,
              maxWidth: contentMaxWidth,
              verticalPadding: 0,
              applyHorizontalPadding: false,
              child: body!,
            ),
    );
  }
}

class ResponsiveButtons extends StatelessWidget {
  const ResponsiveButtons({
    super.key,
    required this.children,
    this.mobileBreakpoint = 480,
    this.spacing = AppSpacing.sm,
  });

  final List<Widget> children;
  final double mobileBreakpoint;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < mobileBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                children[index],
                if (index != children.length - 1) SizedBox(height: spacing),
              ],
            ],
          );
        }
        return Wrap(spacing: spacing, runSpacing: spacing, children: children);
      },
    );
  }
}

class ResponsiveGrid {
  const ResponsiveGrid._();

  static int columnsFor(
    double width, {
    double minimumTileWidth = 280,
    int maxColumns = 3,
  }) => (width / minimumTileWidth).floor().clamp(1, maxColumns);
}

class ResponsiveDialogBody extends StatelessWidget {
  const ResponsiveDialogBody({
    super.key,
    required this.child,
    this.list = false,
  });

  final Widget child;
  final bool list;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final outerMargin = screen.width < ResponsiveBreakpoints.tablet
        ? 32.0
        : 64.0;
    final limit = list
        ? AppContentWidths.listDialog
        : AppContentWidths.simpleDialog;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: (screen.width - outerMargin).clamp(0.0, limit).toDouble(),
        maxHeight: screen.height * 0.78,
      ),
      child: child,
    );
  }
}
