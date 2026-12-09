import 'package:flutter/material.dart';
import 'package:netsales/widgets/feedback/custom_skeleton.dart';

import '../enums/dashboard_metric_state.dart';

/// Localizable non-data presentations for a KPI card.
class DashboardMetricStateView extends StatelessWidget {
  const DashboardMetricStateView({
    required this.state,
    required this.emptyMessage,
    required this.errorMessage,
    required this.retryLabel,
    this.onRetry,
    super.key,
  });

  final DashboardMetricState state;
  final String emptyMessage;
  final String errorMessage;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      DashboardMetricState.loading => const _MetricSkeleton(),
      DashboardMetricState.empty => _StateMessage(
        icon: Icons.query_stats_rounded,
        message: emptyMessage,
      ),
      DashboardMetricState.error => _ErrorMessage(
        message: errorMessage,
        retryLabel: retryLabel,
        onRetry: onRetry,
      ),
      DashboardMetricState.data => const SizedBox.shrink(),
    };
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({
    required this.message,
    required this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.error_outline_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(retryLabel),
          ),
        ],
      ],
    ),
  );
}

class _MetricSkeleton extends StatelessWidget {
  const _MetricSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomSkeleton.group(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomSkeleton(width: 75, height: 12),
              const CustomSkeleton(
                width: 24,
                height: 24,
                shape: CustomSkeletonShape.rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const CustomSkeleton(width: 100, height: 20),
          const SizedBox(height: 8),
          const CustomSkeleton(width: 60, height: 10),
        ],
      ),
    );
  }
}
