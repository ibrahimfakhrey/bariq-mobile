class MerchantModel {
  final String id;
  final String nameAr;
  final String? nameEn;
  final String? businessType;
  final String? logoUrl;
  final int branchCount;
  final double? rating;
  final bool isActive;

  MerchantModel({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.businessType,
    this.logoUrl,
    this.branchCount = 0,
    this.rating,
    this.isActive = true,
  });

  factory MerchantModel.fromJson(Map<String, dynamic> json) {
    return MerchantModel(
      id: json['id']?.toString() ?? '',
      nameAr: json['name_ar'] ?? json['nameAr'] ?? json['name'] ?? '',
      nameEn: json['name_en'] ?? json['nameEn'],
      businessType: json['business_type'] ?? json['businessType'],
      logoUrl: json['logo_url'] ?? json['logoUrl'],
      branchCount: json['branch_count'] ?? json['branchCount'] ?? 0,
      rating: json['rating']?.toDouble(),
      isActive: json['is_active'] ?? json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'business_type': businessType,
      'logo_url': logoUrl,
      'branch_count': branchCount,
      'rating': rating,
      'is_active': isActive,
    };
  }

  String get businessTypeArabic {
    switch (businessType?.toLowerCase()) {
      case 'supermarket':
        return 'سوبرماركت';
      case 'restaurant':
        return 'مطاعم';
      case 'fuel':
        return 'وقود';
      case 'electronics':
        return 'إلكترونيات';
      case 'fashion':
        return 'أزياء';
      case 'pharmacy':
        return 'صيدلية';
      default:
        return businessType ?? 'أخرى';
    }
  }
}
