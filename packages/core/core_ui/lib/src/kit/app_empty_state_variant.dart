import '../assets/app_images.dart';

/// Semantic variants determining the illustration shown by [AppEmptyState].
enum AppEmptyStateVariant {
  empty(AppImages.emptyStateEmptySvg),
  noModule(AppImages.emptyStateNoModuleSvg),
  noSearchResult(AppImages.emptyStateNoSearchResultSvg),
  error(AppImages.emptyStateErrorSvg),
  offline(AppImages.emptyStateOfflineSvg),
  noPermission(AppImages.emptyStateNoPermissionSvg),
  maintenance(AppImages.emptyStateMaintenanceSvg);

  const AppEmptyStateVariant(this.assetPath);

  final String assetPath;
}
