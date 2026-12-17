import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/models/summary_dashboard_model.dart';
import '../pages/summary_dashboard_details_page.dart';

class SummaryDashboardView extends StatelessWidget {
  final DashboardSummaryModel? summary;
  final bool isLoading;
  final VoidCallback? onRetry;

  const SummaryDashboardView({
    super.key,
    required this.summary,
    this.isLoading = false,
    this.onRetry,
  });

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  void _openDetails(
    BuildContext context, {
    required String title,
    required String apiType,
    required double total,
    required Color accentColor,
    required IconData icon,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SummaryDashboardDetailsPage(
          title: title,
          apiType: apiType,
          summaryTotal: total,
          accentColor: accentColor,
          icon: icon,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && summary == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (summary == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.analytics_outlined,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 10),
            const Text(
              'Unable to load dashboard summary.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      );
    }

    final data = summary!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SummaryCard(
          title: 'Total Payables',
          subtitle: 'Tap to view payable accounts',
          amountText: _currencyFormat.format(data.totalPayables),
          icon: Icons.arrow_upward_rounded,
          accentColor: const Color(0xFFDC2626),
          onTap: () => _openDetails(
            context,
            title: 'Total Payables',
            apiType: 'Payable',
            total: data.totalPayables,
            accentColor: const Color(0xFFDC2626),
            icon: Icons.arrow_upward_rounded,
          ),
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          title: 'Total Receivables',
          subtitle: 'Tap to view receivable accounts',
          amountText: _currencyFormat.format(data.totalReceivables),
          icon: Icons.arrow_downward_rounded,
          accentColor: const Color(0xFF059669),
          onTap: () => _openDetails(
            context,
            title: 'Total Receivables',
            apiType: 'Receivables',
            total: data.totalReceivables,
            accentColor: const Color(0xFF059669),
            icon: Icons.arrow_downward_rounded,
          ),
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          title: 'SubContract Payables',
          subtitle: 'Tap to view sub-contract details',
          amountText: _currencyFormat.format(data.totalProjects),
          icon: Icons.apartment_rounded,
          accentColor: AppColors.primary,
          onTap: () => _openDetails(
            context,
            title: 'SubContract Payables',
            apiType: 'SubContract',
            total: data.totalProjects,
            accentColor: AppColors.primary,
            icon: Icons.apartment_rounded,
          ),
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          title: 'Daily Wage',
          subtitle: 'Tap to view labour group breakdown',
          amountText: _currencyFormat.format(data.dailyWage),
          icon: Icons.engineering_rounded,
          accentColor: const Color(0xFFD97706),
          onTap: () => _openDetails(
            context,
            title: 'Daily Wage',
            apiType: 'DailyWage',
            total: data.dailyWage,
            accentColor: const Color(0xFFD97706),
            icon: Icons.engineering_rounded,
          ),
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          title: 'Profit',
          amountText: _currencyFormat.format(data.profit),
          icon: Icons.trending_up_rounded,
          accentColor: const Color(0xFF7C3AED),
          onTap: null,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String amountText;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  const _SummaryCard({
    required this.title,
    this.subtitle,
    required this.amountText,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isClickable = onTap != null;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      amountText,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isClickable)
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
