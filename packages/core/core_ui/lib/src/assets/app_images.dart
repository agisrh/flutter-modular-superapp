import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Asset image & vector helper for Super App.
abstract final class AppImages {
  static const String _package = 'core_ui';

  // ── Asset Paths ────────────────────────────────────────────────────
  static const String emptyStateEmptySvg =
      'assets/images/empty_state_empty.svg';
  static const String emptyStateNoSearchResultSvg =
      'assets/images/empty_state_no_search_result.svg';
  static const String emptyStateErrorSvg =
      'assets/images/empty_state_error.svg';
  static const String emptyStateOfflineSvg =
      'assets/images/empty_state_offline.svg';
  static const String emptyStateNoPermissionSvg =
      'assets/images/empty_state_no_permission.svg';
  static const String emptyStateMaintenanceSvg =
      'assets/images/empty_state_maintenance.svg';
  static const String emptyStateNoModuleSvg =
      'assets/images/empty_state_no_module.svg';

  // ── Vector Builders ────────────────────────────────────────────────
  /// Renders one of the shared empty-state vector illustrations.
  static Widget emptyState(
    String assetPath, {
    double? width,
    double? height = 148,
    BoxFit fit = BoxFit.contain,
    AlignmentGeometry alignment = Alignment.center,
  }) {
    return SvgPicture.asset(
      assetPath,
      package: _package,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
    );
  }
}
