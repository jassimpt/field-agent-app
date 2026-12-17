import 'dart:convert';

import '../../../core/constants/app_text.dart';

enum VisitOutcome {
  order(AppText.order),
  followUp(AppText.followUp),
  noOrder(AppText.noOrder),
  closed(AppText.closed);

  const VisitOutcome(this.label);
  final String label;
}

class Visit {
  const Visit({
    required this.shop,
    required this.outcome,
    required this.note,
    required this.visitedAt,
    this.photoName,
    this.localKey,
  });

  final String shop;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitedAt;
  final String? photoName;
  final int? localKey;

  String encode() => jsonEncode({
    if (photoName != null) 'photoName': photoName,
    'shop': shop,
    'outcome': outcome.name,
    'note': note,
    'visitedAt': visitedAt.toUtc().toIso8601String(),
  });

  factory Visit.decode(String value, {int? key}) {
    final data = jsonDecode(value) as Map<String, dynamic>;
    return Visit(
      localKey: key,
      photoName: data['photoName'],
      shop: data['shop'],
      outcome: VisitOutcome.values.byName(data['outcome']),
      note: data['note'],
      visitedAt: DateTime.parse(data['visitedAt']).toLocal(),
    );
  }
}
