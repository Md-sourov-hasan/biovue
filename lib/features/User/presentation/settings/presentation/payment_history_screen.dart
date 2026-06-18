import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/settings/models/user_payment_history_models.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:flutter/material.dart';

class UserPaymentHistoryScreen extends StatelessWidget {
  const UserPaymentHistoryScreen({
    super.key,
    required this.report,
    required this.onBack,
  });

  final UserPaymentHistoryResponse report;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: UserSectionAppBar(
        backLabel: 'Back to Billing',
        onBack: onBack,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PaymentHeroCard(report: report),
              const SizedBox(height: 18),
              _LatestPaymentCard(entry: report.latestPayment),
              const SizedBox(height: 18),
              Text(
                'Payment History',
                style: appBoldStyle(
                  fontSize: 18,
                  lineHeight: 22,
                  color: AppColors.uiTitle,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Review your recent charges, unpaid sessions, and cancelled subscriptions.',
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 18,
                  color: AppColors.uiMuted,
                ),
              ),
              const SizedBox(height: 14),
              if (report.history.isEmpty)
                const _EmptyHistoryState()
              else
                ...report.history.map(
                  (UserPaymentHistoryEntry entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PaymentHistoryTile(entry: entry),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentHeroCard extends StatelessWidget {
  const _PaymentHeroCard({required this.report});

  final UserPaymentHistoryResponse report;

  @override
  Widget build(BuildContext context) {
    final UserPaymentHistoryUser? user = report.user;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFEFF8FF), Color(0xFFF2FBFB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7EAF9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Overview',
            style: appBoldStyle(
              fontSize: 22,
              lineHeight: 26,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            user == null
                ? 'Track your latest transactions and subscription activity.'
                : '${user.name} • ${user.email}',
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: AppColors.uiMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestPaymentCard extends StatelessWidget {
  const _LatestPaymentCard({required this.entry});

  final UserPaymentHistoryEntry? entry;

  @override
  Widget build(BuildContext context) {
    final UserPaymentHistoryEntry? latest = entry;
    if (latest == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFBED2FF)),
        ),
        child: Text(
          'No recent payment activity found.',
          style: appRegularStyle(
            fontSize: 14,
            lineHeight: 18,
            color: AppColors.uiMuted,
          ),
        ),
      );
    }

    final _StatusStyle statusStyle = _statusStyleFor(latest.normalizedStatus);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Latest Payment',
                style: appSemiBoldStyle(
                  fontSize: 15,
                  lineHeight: 18,
                  color: AppColors.uiTitle,
                ),
              ),
              const Spacer(),
              _StatusChip(label: latest.status, style: statusStyle),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      latest.planName,
                      style: appBoldStyle(
                        fontSize: 20,
                        lineHeight: 24,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${latest.displayBilling} • ${latest.displayPaymentMethod}',
                      style: appRegularStyle(
                        fontSize: 13,
                        lineHeight: 16,
                        color: AppColors.uiMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                latest.displayAmount,
                style: appBoldStyle(
                  fontSize: 18,
                  lineHeight: 22,
                  color: AppColors.uiTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoBadge(label: 'Txn ${latest.shortTransactionId}'),
        ],
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({required this.entry});

  final UserPaymentHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final _StatusStyle statusStyle = _statusStyleFor(entry.normalizedStatus);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBED2FF)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.planName,
                      style: appSemiBoldStyle(
                        fontSize: 16,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.displayBilling} • ${entry.displayPaymentMethod}',
                      style: appRegularStyle(
                        fontSize: 12.5,
                        lineHeight: 16,
                        color: AppColors.uiMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    entry.displayAmount,
                    style: appBoldStyle(
                      fontSize: 16,
                      lineHeight: 20,
                      color: AppColors.uiTitle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _StatusChip(label: entry.status, style: statusStyle),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetailRow(label: 'Transaction ID', value: entry.shortTransactionId),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: appMediumStyle(
              fontSize: 12.5,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appRegularStyle(
                fontSize: 12.5,
                lineHeight: 16,
                color: AppColors.uiTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: appMediumStyle(
          fontSize: 11.5,
          lineHeight: 14,
          color: const Color(0xFF54708B),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.style,
  });

  final String label;
  final _StatusStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.border),
      ),
      child: Text(
        label.trim().isEmpty ? 'Unknown' : label,
        style: appMediumStyle(
          fontSize: 11.5,
          lineHeight: 14,
          color: style.foreground,
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 34,
            color: AppColors.subtitleGrey,
          ),
          const SizedBox(height: 12),
          Text(
            'No payment history yet.',
            style: appSemiBoldStyle(
              fontSize: 14,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'When you make subscription payments, they will appear here.',
            textAlign: TextAlign.center,
            style: appRegularStyle(
              fontSize: 12.5,
              lineHeight: 17,
              color: AppColors.uiMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.surface,
    required this.border,
    required this.foreground,
  });

  final Color surface;
  final Color border;
  final Color foreground;
}

_StatusStyle _statusStyleFor(String status) {
  switch (status) {
    case 'paid':
      return const _StatusStyle(
        surface: Color(0xFFEAFBF4),
        border: Color(0xFFB7EBCF),
        foreground: Color(0xFF18794E),
      );
    case 'cancelled':
      return const _StatusStyle(
        surface: Color(0xFFFFF1F3),
        border: Color(0xFFF4C6CF),
        foreground: Color(0xFFB42318),
      );
    case 'unpaid':
      return const _StatusStyle(
        surface: Color(0xFFFFF7E8),
        border: Color(0xFFF7D7A1),
        foreground: Color(0xFFB54708),
      );
    default:
      return const _StatusStyle(
        surface: Color(0xFFF4F8FF),
        border: Color(0xFFD7E6FF),
        foreground: Color(0xFF2F6BFF),
      );
  }
}
