class PremiumOfferBannerModel {
  const PremiumOfferBannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.redirectUrl,
    required this.placement,
    required this.adsType,
    required this.isActive,
  });

  final int id;
  final String title;
  final String imageUrl;
  final String redirectUrl;
  final String placement;
  final String adsType;
  final bool isActive;

  bool get hasRedirectUrl => redirectUrl.trim().isNotEmpty;

  factory PremiumOfferBannerModel.fromJson(Map<String, dynamic> json) {
    final String statusValue = (json['status'] ?? '').toString().trim();

    return PremiumOfferBannerModel(
      id: int.tryParse((json['id'] ?? '').toString()) ?? 0,
      title: (json['ads_title'] ?? '').toString().trim(),
      imageUrl: (json['image'] ?? '').toString().trim(),
      redirectUrl: (json['redirect_url'] ?? '').toString().trim(),
      placement: (json['placement'] ?? '').toString().trim(),
      adsType: (json['ads_type'] ?? '').toString().trim(),
      isActive: statusValue == '1' || statusValue.toLowerCase() == 'true',
    );
  }
}
