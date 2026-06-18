import 'package:biovue/features/dashboard_screen/data/dashboard_models.dart';
import 'package:biovue/features/dashboard_screen/widgets/dashboard_stat_card.dart';
import 'package:flutter/material.dart';

class DashboardStatsSection extends StatelessWidget {
  const DashboardStatsSection({
    super.key,
    required this.upperStats,
    required this.lowerStat,
  });

  final List<DashboardStatModel> upperStats;
  final DashboardStatModel? lowerStat;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 700;
    final topCardHeight = isWide ? 184.0 : 152.0;
    final bottomCardHeight = isWide ? 168.0 : 152.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (upperStats.length >= 2 )
          Row(
            children: [
              Expanded(
                child: DashboardStatCard(
                  stat: upperStats[0],
                  height: topCardHeight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardStatCard(
                  stat: upperStats[1],
                  height: topCardHeight,
                ),
              ),
            ],
          )
        else if (upperStats.isNotEmpty)
          DashboardStatCard(stat: upperStats.first, height: topCardHeight),
        if (lowerStat != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child:
                DashboardStatCard(stat: lowerStat!, height: bottomCardHeight),
          ),
        ],
      ],
    );
  }
}
