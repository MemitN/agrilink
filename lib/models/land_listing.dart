/// A single verification check that contributes to a listing's trust seal.
class VerificationCheck {
  final String label;
  final bool passed;

  const VerificationCheck({required this.label, required this.passed});
}

/// A piece of land, greenhouse, or farm unit available to lease.
class LandListing {
  final String title;
  final String county;
  final double latitude;
  final double longitude;
  final int priceKsh;
  final String priceUnit; // e.g. "year"
  final String availability;
  final String icon; // logical icon key, mapped in UI layer
  final List<VerificationCheck> checks;

  const LandListing({
    required this.title,
    required this.county,
    required this.latitude,
    required this.longitude,
    required this.priceKsh,
    required this.priceUnit,
    required this.availability,
    required this.icon,
    required this.checks,
  });

  int get checksPassed => checks.where((c) => c.passed).length;
  int get checksTotal => checks.length;
  bool get isFullyVerified => checksPassed == checksTotal;

  static const List<LandListing> sample = [
    LandListing(
      title: '10 acres farm',
      county: 'Kisii county',
      latitude: -0.68,
      longitude: 34.77,
      priceKsh: 50000,
      priceUnit: 'year',
      availability: 'Available now',
      icon: 'wheat',
      checks: [
        VerificationCheck(label: 'Legal registry check', passed: true),
        VerificationCheck(label: 'Satellite NDVI analysis', passed: true),
        VerificationCheck(label: 'Local chief authorization', passed: true),
        VerificationCheck(label: 'Peer GPS check-in', passed: true),
      ],
    ),
    LandListing(
      title: "Greenhouse",
      county: "Murang'a county",
      latitude: -0.72,
      longitude: 37.15,
      priceKsh: 120000,
      priceUnit: 'year',
      availability: 'Available from June',
      icon: 'house',
      checks: [
        VerificationCheck(label: 'Legal registry check', passed: true),
        VerificationCheck(label: 'Satellite NDVI analysis', passed: true),
        VerificationCheck(label: 'Local chief authorization', passed: true),
        VerificationCheck(label: 'Peer GPS check-in', passed: true),
      ],
    ),
    LandListing(
      title: 'Poultry unit',
      county: 'Kiambu county',
      latitude: -1.16,
      longitude: 36.83,
      priceKsh: 80000,
      priceUnit: 'year',
      availability: 'Available now',
      icon: 'bird',
      checks: [
        VerificationCheck(label: 'Legal registry check', passed: true),
        VerificationCheck(label: 'Satellite NDVI analysis', passed: true),
        VerificationCheck(label: 'Local chief authorization', passed: true),
        VerificationCheck(label: 'Peer GPS check-in', passed: false),
      ],
    ),
  ];
}
