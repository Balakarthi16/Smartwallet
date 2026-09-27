import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/campaign_model.dart';
import '../services/storage_service.dart';

class MarketingProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  List<CampaignModel> _campaigns = [];
  bool _isLoading = false;

  MarketingMetrics _metrics = const MarketingMetrics(
    totalVisitors: 12458,
    appDownloads: 8732,
    newRegistrations: 5214,
    activeUsers: 4893,
    day1Retention: 68.4,
    day7Retention: 42.1,
    day30Retention: 27.5,
  );

  List<CampaignModel> get campaigns => _campaigns;
  MarketingMetrics get metrics => _metrics;
  bool get isLoading => _isLoading;

  void init() {
    _isLoading = true;
    notifyListeners();

    _campaigns = _storageService.loadCampaigns();

    _isLoading = false;
    notifyListeners();
  }

  // Aggregated Campaign Stats
  int get totalReach => _campaigns.fold(0, (sum, c) => sum + c.reach);
  int get totalClicks => _campaigns.fold(0, (sum, c) => sum + c.clicks);
  int get totalConversions => _campaigns.fold(0, (sum, c) => sum + c.conversions);
  int get totalInstalls => _campaigns.fold(0, (sum, c) => sum + c.appInstalls);
  double get totalSpend => _campaigns.fold(0.0, (sum, c) => sum + c.cost);

  double get overallConversionRate =>
      totalClicks > 0 ? (totalConversions / totalClicks) * 100 : 0.0;

  double get averageCostPerInstall =>
      totalInstalls > 0 ? (totalSpend / totalInstalls) : 0.0;

  // Platform distribution for fl_chart pie chart
  Map<String, double> get platformReachDistribution {
    final Map<String, double> dist = {};
    for (final c in _campaigns) {
      dist[c.platform] = (dist[c.platform] ?? 0.0) + c.reach;
    }
    return dist;
  }

  // CRUD & Actions
  Future<void> addCampaign(CampaignModel campaign) async {
    _campaigns.insert(0, campaign);
    await _storageService.saveCampaigns(_campaigns);
    notifyListeners();
  }

  Future<void> updateCampaign(CampaignModel campaign) async {
    final index = _campaigns.indexWhere((c) => c.id == campaign.id);
    if (index != -1) {
      _campaigns[index] = campaign;
      await _storageService.saveCampaigns(_campaigns);
      notifyListeners();
    }
  }

  Future<void> toggleCampaignStatus(String id) async {
    final index = _campaigns.indexWhere((c) => c.id == id);
    if (index != -1) {
      final current = _campaigns[index];
      final newStatus = current.status == CampaignStatus.active
          ? CampaignStatus.paused
          : CampaignStatus.active;
      _campaigns[index] = current.copyWith(status: newStatus);
      await _storageService.saveCampaigns(_campaigns);
      notifyListeners();
    }
  }

  Future<void> duplicateCampaign(String id) async {
    final target = _campaigns.firstWhere((c) => c.id == id);
    final copy = target.copyWith(
      id: const Uuid().v4(),
      name: '${target.name} (Copy)',
      status: CampaignStatus.scheduled,
      startDate: DateTime.now(),
    );
    _campaigns.insert(0, copy);
    await _storageService.saveCampaigns(_campaigns);
    notifyListeners();
  }

  Future<void> deleteCampaign(String id) async {
    _campaigns.removeWhere((c) => c.id == id);
    await _storageService.saveCampaigns(_campaigns);
    notifyListeners();
  }

  void updateMetrics(MarketingMetrics newMetrics) {
    _metrics = newMetrics;
    notifyListeners();
  }
}

