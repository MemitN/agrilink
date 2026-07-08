enum CooperativeKind { inputBuying, savings, produceBulking }

class Cooperative {
  final String name;
  final String county;
  final CooperativeKind kind;
  final int memberCount;
  final int targetKsh; // pooled savings target, or group order target
  final int raisedKsh;
  final String description;

  const Cooperative({
    required this.name,
    required this.county,
    required this.kind,
    required this.memberCount,
    required this.targetKsh,
    required this.raisedKsh,
    required this.description,
  });

  double get progress => targetKsh == 0 ? 0 : (raisedKsh / targetKsh).clamp(0, 1);

  String get kindLabel {
    switch (kind) {
      case CooperativeKind.inputBuying:
        return 'Group input buying';
      case CooperativeKind.savings:
        return 'Savings circle';
      case CooperativeKind.produceBulking:
        return 'Produce bulking';
    }
  }
}

class CooperativeContribution {
  final String memberName;
  final int amountKsh;
  final DateTime date;

  const CooperativeContribution({
    required this.memberName,
    required this.amountKsh,
    required this.date,
  });
}
