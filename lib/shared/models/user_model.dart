class UserModel {
  final String id;
  final String username;
  final String bariqId;
  final String fullName;
  final String? email;
  final String? phone;
  final String? city;
  final String? district;
  final String? avatarUrl;
  final bool isActive;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.bariqId,
    required this.fullName,
    this.email,
    this.phone,
    this.city,
    this.district,
    this.avatarUrl,
    this.isActive = true,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Handle status field (API returns "active"/"inactive" string)
    bool active = true;
    if (json['status'] != null) {
      active = json['status'] == 'active';
    } else if (json['is_active'] != null) {
      active = json['is_active'] == true;
    }

    return UserModel(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      bariqId: json['bariq_id'] ?? json['bariqId'] ?? '',
      fullName: json['full_name_ar'] ?? json['full_name_en'] ?? json['full_name'] ?? json['fullName'] ?? json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      city: json['city'],
      district: json['district'],
      avatarUrl: json['avatar_url'] ?? json['avatarUrl'],
      isActive: active,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'bariq_id': bariqId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'city': city,
      'district': district,
      'avatar_url': avatarUrl,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? bariqId,
    String? fullName,
    String? email,
    String? phone,
    String? city,
    String? district,
    String? avatarUrl,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      bariqId: bariqId ?? this.bariqId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      district: district ?? this.district,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get firstName {
    final parts = fullName.split(' ');
    return parts.isNotEmpty ? parts.first : fullName;
  }
}
