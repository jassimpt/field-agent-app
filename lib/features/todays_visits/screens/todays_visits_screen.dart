import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/visit_header.dart';
import '../../sync/widgets/sync_summary.dart';
import '../controllers/todays_visits_controller.dart';
import '../widgets/empty_visits.dart';
import '../widgets/visit_card.dart';

class TodaysVisitsScreen extends StatelessWidget {
  const TodaysVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TodaysVisitsController>();
    final state = controller.state;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const VisitHeader(title: AppText.today),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(state.date),
                      ),
                      Text(
                        AppText.count(state.visits.length),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SyncSummary(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: state.visits.isEmpty
                        ? const EmptyVisits()
                        : ListView(
                            key: ValueKey(state.visits.first.visitedAt),
                            children: [
                              for (final visit in state.visits)
                                VisitCard(visit: visit),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: controller.logVisit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(AppText.logVisit),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
