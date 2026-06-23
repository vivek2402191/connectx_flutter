class ListenerModel {
  final int id;
  final int userId;
  final String fullName;
  final String? avatar;
  final String? specialization;
  final String? qualifications;
  final int experienceYears;
  final double consultationFee;
  final double rating;
  final int totalSessions;
  final int totalReviews;
  final bool isAvailable;
  final bool isOnline;
  final String? languages;
  final String? about;

  ListenerModel({
    required this.id,
    required this.userId,
    required this.fullName,
    this.avatar,
    this.specialization,
    this.qualifications,
    this.experienceYears = 0,
    this.consultationFee = 0.0,
    this.rating = 0.0,
    this.totalSessions = 0,
    this.totalReviews = 0,
    this.isAvailable = true,
    this.isOnline = false,
    this.languages,
    this.about,
  });

  factory ListenerModel.fromJson(Map<String, dynamic> json) {
    return ListenerModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      fullName: json['full_name'] ?? '',
      avatar: json['avatar'],
      specialization: json['specialization'],
      qualifications: json['qualifications'],
      experienceYears: json['experience_years'] ?? 0,
      consultationFee: (json['consultation_fee'] ?? 0).toDouble(),
      rating: (json['rating'] ?? 0).toDouble(),
      totalSessions: json['total_sessions'] ?? 0,
      totalReviews: json['total_reviews'] ?? 0,
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      languages: json['languages'],
      about: json['about'],
    );
  }

  String get ratingDisplay => rating.toStringAsFixed(1);
  String get feeDisplay => '₹${consultationFee.toStringAsFixed(0)}/min';
}
