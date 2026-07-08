enum FarmStatus { growing, readyToHarvest, harvested }

class FarmPlot {
  final String crop;
  final double acres;
  final FarmStatus status;
  final String icon;

  const FarmPlot({
    required this.crop,
    required this.acres,
    required this.status,
    required this.icon,
  });

  String get statusLabel {
    switch (status) {
      case FarmStatus.growing:
        return 'Growing';
      case FarmStatus.readyToHarvest:
        return 'Ready to harvest';
      case FarmStatus.harvested:
        return 'Harvested';
    }
  }

  static const List<FarmPlot> sample = [
    FarmPlot(crop: 'Maize', acres: 5, status: FarmStatus.growing, icon: 'wheat'),
    FarmPlot(crop: 'Vegetables', acres: 2, status: FarmStatus.readyToHarvest, icon: 'carrot'),
  ];
}

class FarmLoan {
  final String label;
  final int principalKsh;
  final int monthlyRepaymentKsh;

  const FarmLoan({
    required this.label,
    required this.principalKsh,
    required this.monthlyRepaymentKsh,
  });

  static const List<FarmLoan> sample = [
    FarmLoan(label: 'Input loan', principalKsh: 25000, monthlyRepaymentKsh: 3200),
    FarmLoan(label: 'Equipment loan', principalKsh: 50000, monthlyRepaymentKsh: 5500),
  ];
}

enum NotificationKind { approval, priceUpdate }

class FarmNotification {
  final String message;
  final NotificationKind kind;

  const FarmNotification({required this.message, required this.kind});

  static const List<FarmNotification> sample = [
    FarmNotification(
      message: 'Seed loan of KSh 15,000 approved',
      kind: NotificationKind.approval,
    ),
    FarmNotification(
      message: 'Maize price now KSh 4,200 per bag',
      kind: NotificationKind.priceUpdate,
    ),
  ];
}
