import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../profile/data/models/employee_details_model.dart';
import '../../../profile/data/services/employee_service.dart';
import '../../data/services/leave_service.dart';
import '../widgets/apply_leave_dialog.dart';

class ApplyLeavePage extends StatefulWidget {
  const ApplyLeavePage({super.key});

  @override
  State<ApplyLeavePage> createState() => _ApplyLeavePageState();
}

class _ApplyLeavePageState extends State<ApplyLeavePage> {
  final _employeeService = EmployeeService();
  final _leaveService = LeaveService();
  List<LeaveBalanceItem>? _leaveBalances;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBalances();
  }

  Future<void> _loadBalances() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final results = await Future.wait([
      _leaveService.fetchLeaveMasterTypes(),
      _employeeService.fetchEmployeeDashboard(date: today),
    ]);

    final masterTypes = results[0] as List<LeaveBalanceItem>;
    final details = results[1] as EmployeeDetailsModel?;
    final dashboardBalances = details?.leaveBalances ?? const <LeaveBalanceItem>[];

    final List<LeaveBalanceItem> balances;
    if (masterTypes.isEmpty) {
      // Fallback to EmployeeDashBoard if LeaveMaster returns empty
      balances = List<LeaveBalanceItem>.from(dashboardBalances);
    } else {
      // Use LeaveMaster as the primary list of leave types and pull counts
      // from EmployeeDashBoard when available.
      balances = masterTypes.map((master) {
        final masterNameLower = master.leaveName.trim().toLowerCase();
        LeaveBalanceItem? matched;
        for (final bal in dashboardBalances) {
          final sameId = master.leaveId > 0 && bal.leaveId == master.leaveId;
          final sameName = bal.leaveName.trim().toLowerCase() == masterNameLower;
          if (sameId || sameName) {
            matched = bal;
            break;
          }
        }

        if (matched == null) {
          return master;
        }

        return LeaveBalanceItem(
          leaveId: master.leaveId > 0 ? master.leaveId : matched.leaveId,
          leaveName: master.leaveName,
          opening: matched.opening,
          taken: matched.taken,
          closing: master.isLossOfPay ? 0.0 : matched.closing,
        );
      }).toList();
    }

    if (mounted) {
      setState(() {
        _leaveBalances = balances;
        _isLoading = false;
      });
    }
  }

  void _openApplyLeaveModal({
    required String leaveId,
    required String leaveName,
    double? balance,
  }) {
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ApplyLeaveDialog(
        initialLeaveId: leaveId,
        initialLeaveName: leaveName,
        initialBalance: balance,
      ),
    ).then((result) {
      if (result == true) {
        _loadBalances();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text(
          'Apply Leave',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadBalances,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Leave',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose a leave type to apply',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_leaveBalances == null || _leaveBalances!.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          size: 52,
                          color: AppColors.textMuted.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No Leave Categories Available',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'No active leave balances were found for your profile.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._leaveBalances!.map((b) {
                  final nameLower = b.leaveName.toLowerCase();
                  final isSick = nameLower.contains('sick');
                  final isCasual = nameLower.contains('casual');
                  final icon = isSick
                      ? Icons.local_hospital_outlined
                      : (isCasual
                          ? Icons.flight_takeoff_rounded
                          : Icons.calendar_month_outlined);
                  final color = isSick
                      ? const Color(0xFF0D9488)
                      : (isCasual
                          ? const Color(0xFF1E88E5)
                          : const Color(0xFF7C3AED));

                  final hasKnownBalance = !b.isLossOfPay && b.closing >= 0;
                  final val = b.closing < 0 ? 0.0 : b.closing;
                  final balanceText = b.isLossOfPay
                      ? 'Unpaid'
                      : (!hasKnownBalance
                            ? ''
                            : ((val % 1 == 0)
                                  ? '${val.toInt()} ${val == 1 ? "Day" : "Days"}'
                                  : '$val Days'));

                  final formattedTitle = b.leaveName.split(' ').map((word) {
                    if (word.isEmpty) return word;
                    return word[0].toUpperCase() + word.substring(1).toLowerCase();
                  }).join(' ');

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _LeaveCategoryCard(
                      title: formattedTitle,
                      balanceText: balanceText,
                      icon: icon,
                      color: color,
                      onTap: () => _openApplyLeaveModal(
                        leaveId: b.leaveId.toString(),
                        leaveName: formattedTitle,
                        balance: (!b.isLossOfPay && b.closing >= 0)
                            ? b.closing
                            : null,
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaveCategoryCard extends StatelessWidget {
  final String title;
  final String balanceText;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _LeaveCategoryCard({
    required this.title,
    required this.balanceText,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: color.withValues(alpha: 0.2),
                          ),
                        ),
                        child: balanceText.isNotEmpty
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Balance: ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    balanceText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: color,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                'Tap to Apply',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
