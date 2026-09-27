import 'package:uuid/uuid.dart';

enum CampaignStatus { active, paused, scheduled, completed }

class CampaignModel {
  final String id;
  final String name;
  final String platform; // Social Media, Google Ads, Email Marketing, SEO, ASO
  final String purpose;
  final CampaignStatus status;
  final int reach;
  final int clicks;
  final int conversions;
  final int appInstalls;
  final double cost;
  final DateTime startDate;

  CampaignModel({
    String? id,
    required this.name,
    required this.platform,
    required this.purpose,
    required this.status,
    required this.reach,
    required this.clicks,
    required this.conversions,
    required this.appInstalls,
    required this.cost,
    required this.startDate,
  }) : id = id ?? const Uuid().v4();

  double get conversionRate =>
      clicks > 0 ? (conversions / clicks) * 100 : 0.0;

  double get costPerInstall =>
      appInstalls > 0 ? (cost / appInstalls) : 0.0;

  double get clickThroughRate =>
      reach > 0 ? (clicks / reach) * 100 : 0.0;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'platform': platform,
      'purpose': purpose,
      'status': status.name,
      'reach': reach,
      'clicks': clicks,
      'conversions': conversions,
      'appInstalls': appInstalls,
      'cost': cost,
      'startDate': startDate.toIso8601String(),
    };
  }

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: json['id'] as String,
      name: json['name'] as String,
      platform: json['platform'] as String,
      purpose: json['purpose'] as String,
      status: CampaignStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => CampaignStatus.active,
      ),
      reach: json['reach'] as int,
      clicks: json['clicks'] as int,
      conversions: json['conversions'] as int,
      appInstalls: json['appInstalls'] as int,
      cost: (json['cost'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
    );
  }

  CampaignModel copyWith({
    String? id,
    String? name,
    String? platform,
    String? purpose,
    CampaignStatus? status,
    int? reach,
    int? clicks,
    int? conversions,
    int? appInstalls,
    double? cost,
    DateTime? startDate,
  }) {
    return CampaignModel(
      id: id ?? this.id,
      name: name ?? this.name,
      platform: platform ?? this.platform,
      purpose: purpose ?? this.purpose,
      status: status ?? this.status,
      reach: reach ?? this.reach,
      clicks: clicks ?? this.clicks,
      conversions: conversions ?? this.conversions,
      appInstalls: appInstalls ?? this.appInstalls,
      cost: cost ?? this.cost,
      startDate: startDate ?? this.startDate,
    );
  }
}

class MarketingMetrics {
  final int totalVisitors;
  final int appDownloads;
  final int newRegistrations;
  final int activeUsers;
  final double day1Retention;
  final double day7Retention;
  final double day30Retention;

  const MarketingMetrics({
    required this.totalVisitors,
    required this.appDownloads,
    required this.newRegistrations,
    required this.activeUsers,
    required this.day1Retention,
    required this.day7Retention,
    required this.day30Retention,
  });

  // Funnel drop-off and conversion rates
  double get downloadConversionRate =>
      totalVisitors > 0 ? (appDownloads / totalVisitors) * 100 : 0.0;

  double get registrationRate =>
      appDownloads > 0 ? (newRegistrations / appDownloads) * 100 : 0.0;

  double get activationRate =>
      newRegistrations > 0 ? (activeUsers / newRegistrations) * 100 : 0.0;
}

