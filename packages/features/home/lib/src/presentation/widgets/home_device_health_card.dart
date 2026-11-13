import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';
import 'package:home/src/presentation/widgets/device_health/device_status_indicator.dart';
import 'package:home/src/presentation/widgets/device_health/device_storage_donut.dart';

/// Compact dashboard card showing device status title, a circular storage
/// donut on the left, and network/GPS/camera indicators on the right.
class HomeDeviceHealthCard extends StatelessWidget {
  const HomeDeviceHealthCard({
    super.key,
    this.title,
    this.isOnline = true,
    this.isGpsEnabled = true,
    this.isCameraReady = true,
    this.storageUsedGb = 42,
    this.storageTotalGb = 64,
    this.onTap,
  });

  final String? title;
  final bool isOnline;
  final bool isGpsEnabled;
  final bool isCameraReady;
  final double storageUsedGb;
  final double storageTotalGb;
  final VoidCallback? onTap;

  double get _storageRatio {
    if (storageTotalGb <= 0) return 0;
    return (storageUsedGb / storageTotalGb).clamp(0.0, 1.0);
  }

  double get _storageFreeGb =>
      (storageTotalGb - storageUsedGb).clamp(0.0, storageTotalGb);

  bool get _isStorageCritical => _storageRatio >= 0.85;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Material(
      color: AppColors.surface.white,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardHeader(
                title: title ?? l10n.homeDeviceStatusTitle,
                textTheme: textTheme,
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.surface.field,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  DeviceStorageDonut(
                    freeGbLabel: '${_formatGb(_storageFreeGb)} GB',
                    usedRatio: _storageRatio,
                    isCritical: _isStorageCritical,
                  ),
                  const SizedBox(width: 20),
                  Expanded(child: _statusIndicators(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusIndicators(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DeviceStatusIndicator(
          icon: isOnline ? SolarIcons.wiFi : SolarIcons.wiFiOff,
          title: l10n.homeNetworkLabel,
          value: isOnline ? l10n.homeNetworkOnline : l10n.homeNetworkOffline,
          isActive: isOnline,
          activeTintColor: AppColors.green.tint,
          activeIconColor: AppColors.green.text,
        ),
        const SizedBox(height: 10),
        DeviceStatusIndicator(
          icon: SolarIcons.gps,
          title: l10n.homeGpsLabel,
          value: isGpsEnabled ? l10n.homeGpsActive : l10n.homeGpsOff,
          isActive: isGpsEnabled,
          activeTintColor: AppColors.orange.tint,
          activeIconColor: AppColors.orange.main,
        ),
        const SizedBox(height: 10),
        DeviceStatusIndicator(
          icon: isCameraReady ? SolarIcons.camera : SolarIcons.cameraOff,
          title: l10n.homeCameraLabel,
          value:
              isCameraReady ? l10n.homeCameraReady : l10n.homeCameraPermission,
          isActive: isCameraReady,
          activeTintColor: AppColors.red.tint,
          activeIconColor: AppColors.red.main,
        ),
      ],
    );
  }

  String _formatGb(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.title,
    required this.textTheme,
  });

  final String title;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SolarIcon(
          SolarIcons.cpuBolt,
          style: SolarIconStyle.boldDuotone,
          size: 24,
          color: AppColors.ink.c500,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.c700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
