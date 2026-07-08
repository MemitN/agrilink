enum ListingStatus { active, paused, underReview }

class OwnedListing {
  final String title;
  final String county;
  final ListingStatus status;
  final int inquiries;
  final int views;
  final int priceKsh;

  const OwnedListing({
    required this.title,
    required this.county,
    required this.status,
    required this.inquiries,
    required this.views,
    required this.priceKsh,
  });

  String get statusLabel {
    switch (status) {
      case ListingStatus.active:
        return 'Active';
      case ListingStatus.paused:
        return 'Paused';
      case ListingStatus.underReview:
        return 'Under review';
    }
  }
}

class LandInquiry {
  final String inquirerName;
  final String listingTitle;
  final DateTime date;

  const LandInquiry({
    required this.inquirerName,
    required this.listingTitle,
    required this.date,
  });
}
