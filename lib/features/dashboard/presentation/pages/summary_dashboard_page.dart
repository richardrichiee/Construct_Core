import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/models/summary_dashboard_model.dart';
import '../../data/services/summary_dashboard_service.dart';
import '../widgets/summary_dashboard_view.dart';

class SummaryDashboardPage extends StatefulWidget {
  final String title;

  const SummaryDashboardPage({
    super.key,
    this.title = 'Business Summary',
  });

  @override
  State<SummaryDashboardPage> createState() => _SummaryDashboardPageState();
}

class _SummaryDashboardPageState extends State<SummaryDashboardPage> {
  final _service = SummaryDashboardService();
  bool _isLoading = true;
  DashboardSummaryModel? _summary;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.fetchSummary();
      if (!mounted) return;
      setState(() {
        _summary = data;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _summary = null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: SummaryDashboardView(
            summary: _summary,
            isLoading: _isLoading,
            onRetry: _loadSummary,
          ),
        ),
      ),
    );
  }
}
