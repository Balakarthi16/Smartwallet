import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/campaign_model.dart';
import '../providers/marketing_provider.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import '../widgets/vibrant_metric_card.dart';
import '../widgets/app_downloads_chart.dart';
import '../widgets/user_analytics_widgets.dart';

class MarketingDashboardScreen extends StatefulWidget {
  const MarketingDashboardScreen({super.key});

  @override
  State<MarketingDashboardScreen> createState() =>
      _MarketingDashboardScreenState();
}

class _MarketingDashboardScreenState extends State<MarketingDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _campaignFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddCampaignDialog(BuildContext context, {CampaignModel? existing}) {
    final marketingProvider =
        Provider.of<MarketingProvider>(context, listen: false);

    final nameController = TextEditingController(text: existing?.name ?? '');
    final purposeController =
        TextEditingController(text: existing?.purpose ?? '');
    final reachController =
        TextEditingController(text: existing?.reach.toString() ?? '12400');
    final clicksController =
        TextEditingController(text: existing?.clicks.toString() ?? '1240');
    final installsController =
        TextEditingController(text: existing?.appInstalls.toString() ?? '620');
    final costController =
        TextEditingController(text: existing?.cost.toStringAsFixed(0) ?? '2500');

    String selectedPlatform = existing?.platform ?? 'Social Media';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(existing == null ? 'Create Campaign' : 'Edit Campaign'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Campaign Name'),
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedPlatform,
                      decoration: const InputDecoration(labelText: 'Platform'),
                      items: const [
                        DropdownMenuItem(value: 'Social Media', child: Text('Social Media')),
                        DropdownMenuItem(value: 'Google Ads', child: Text('Google Ads')),
                        DropdownMenuItem(value: 'Email Marketing', child: Text('Email Marketing')),
                        DropdownMenuItem(value: 'SEO', child: Text('SEO')),
                        DropdownMenuItem(value: 'ASO', child: Text('ASO')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => selectedPlatform = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: purposeController,
                      decoration: const InputDecoration(labelText: 'Purpose'),
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: reachController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Reach'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: clicksController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Clicks'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: installsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Installs'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: costController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Cost (₹)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.royalBlue,
                ),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final reach = int.tryParse(reachController.text) ?? 1000;
                  final clicks = int.tryParse(clicksController.text) ?? 100;
                  final installs = int.tryParse(installsController.text) ?? 50;
                  final cost = double.tryParse(costController.text) ?? 1000.0;

                  if (existing == null) {
                    final campaign = CampaignModel(
                      name: nameController.text.trim(),
                      platform: selectedPlatform,
                      purpose: purposeController.text.trim(),
                      status: CampaignStatus.active,
                      reach: reach,
                      clicks: clicks,
                      conversions: (installs * 0.8).round(),
                      appInstalls: installs,
                      cost: cost,
                      startDate: DateTime.now(),
                    );
                    await marketingProvider.addCampaign(campaign);
                  } else {
                    final updated = existing.copyWith(
                      name: nameController.text.trim(),
                      platform: selectedPlatform,
                      purpose: purposeController.text.trim(),
                      reach: reach,
                      clicks: clicks,
                      appInstalls: installs,
                      cost: cost,
                    );
                    await marketingProvider.updateCampaign(updated);
                  }
                  if (context.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Campaign'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final windowClass = WindowClass.of(context);
    final isDesktop = windowClass.isExpanded;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketing Suite (AppMark)'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.royalBlue,
          indicatorColor: AppColors.royalBlue,
          isScrollable: !isDesktop,
          tabs: const [
            Tab(text: 'Admin Dashboard'),
            Tab(text: 'Campaigns'),
            Tab(text: 'User Analytics'),
            Tab(text: 'SOSTAC Strategy'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.royalBlue),
            tooltip: 'New Campaign',
            onPressed: () => _showAddCampaignDialog(context),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAdminDashboardTab(context, isDesktop),
          _buildCampaignsTab(context, isDesktop),
          _buildUserAnalyticsTab(context, isDesktop),
          _buildSostacTab(context),
        ],
      ),
    );
  }

  // --- TAB 1: Admin Dashboard (Matches Top-Left Panel 1) ---
  Widget _buildAdminDashboardTab(BuildContext context, bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 28 : 16,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar with Date Range
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome, Admin!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Here's what's happening with your app marketing.",
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkDivider
                        : AppColors.lightDivider,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 14, color: AppColors.royalBlue),
                    SizedBox(width: 8),
                    Text(
                      'Apr 1, 2025 - Apr 30, 2025',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 4 Vibrant Metric Cards with Sparklines
          if (isDesktop)
            const Row(
              children: [
                Expanded(
                  child: VibrantMetricCard(
                    title: 'Total Visitors',
                    value: '12,458',
                    percentage: '↑ 12%',
                    icon: Icons.visibility_outlined,
                    baseColor: AppColors.royalBlue,
                    sparklineData: [10, 15, 12, 18, 22, 28],
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: VibrantMetricCard(
                    title: 'App Downloads',
                    value: '8,732',
                    percentage: '↑ 18%',
                    icon: Icons.download_rounded,
                    baseColor: Color(0xFF10B981),
                    sparklineData: [12, 14, 18, 16, 24, 30],
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: VibrantMetricCard(
                    title: 'New Registrations',
                    value: '5,214',
                    percentage: '↑ 16%',
                    icon: Icons.person_add_alt_1_outlined,
                    baseColor: Color(0xFF8B5CF6),
                    sparklineData: [8, 12, 15, 18, 20, 25],
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: VibrantMetricCard(
                    title: 'Active Users',
                    value: '4,893',
                    percentage: '↑ 14%',
                    icon: Icons.bolt_rounded,
                    baseColor: Color(0xFFF97316),
                    sparklineData: [10, 11, 16, 19, 21, 27],
                  ),
                ),
              ],
            )
          else ...[
            const Row(
              children: [
                Expanded(
                  child: VibrantMetricCard(
                    title: 'Total Visitors',
                    value: '12,458',
                    percentage: '↑ 12%',
                    icon: Icons.visibility_outlined,
                    baseColor: AppColors.royalBlue,
                    sparklineData: [10, 15, 12, 18, 22, 28],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: VibrantMetricCard(
                    title: 'App Downloads',
                    value: '8,732',
                    percentage: '↑ 18%',
                    icon: Icons.download_rounded,
                    baseColor: Color(0xFF10B981),
                    sparklineData: [12, 14, 18, 16, 24, 30],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: VibrantMetricCard(
                    title: 'New Registrations',
                    value: '5,214',
                    percentage: '↑ 16%',
                    icon: Icons.person_add_alt_1_outlined,
                    baseColor: Color(0xFF8B5CF6),
                    sparklineData: [8, 12, 15, 18, 20, 25],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: VibrantMetricCard(
                    title: 'Active Users',
                    value: '4,893',
                    percentage: '↑ 14%',
                    icon: Icons.bolt_rounded,
                    baseColor: Color(0xFFF97316),
                    sparklineData: [10, 11, 16, 19, 21, 27],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),

          // Two Chart Cards
          if (isDesktop)
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: AppDownloadsOverviewChart()),
                SizedBox(width: 16),
                Expanded(flex: 5, child: CampaignPerformanceDonutChart()),
              ],
            )
          else ...[
            const AppDownloadsOverviewChart(),
            const SizedBox(height: 16),
            const CampaignPerformanceDonutChart(),
          ],
          const SizedBox(height: 24),

          // Bottom Row: Recent Activity & Quick Actions
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _buildRecentActivityCard(context)),
                const SizedBox(width: 16),
                Expanded(flex: 6, child: _buildQuickActionsCard(context)),
              ],
            )
          else ...[
            _buildRecentActivityCard(context),
            const SizedBox(height: 16),
            _buildQuickActionsCard(context),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildRecentActivityCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkDivider
              : AppColors.lightDivider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Activity',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildActivityItem(
            icon: Icons.person_outline,
            iconColor: const Color(0xFF10B981),
            title: 'New user registered',
            time: 'a few seconds ago',
          ),
          const Divider(height: 16),
          _buildActivityItem(
            icon: Icons.download_outlined,
            iconColor: AppColors.royalBlue,
            title: 'App downloaded',
            time: '2 minutes ago',
          ),
          const Divider(height: 16),
          _buildActivityItem(
            icon: Icons.campaign_outlined,
            iconColor: const Color(0xFF8B5CF6),
            title: "Campaign 'Spring Launch' started",
            time: '10 minutes ago',
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String time,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          time,
          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }

  Widget _buildQuickActionsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkDivider
              : AppColors.lightDivider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            label: 'Create Campaign',
            icon: Icons.add,
            color: AppColors.royalBlue,
            onTap: () => _showAddCampaignDialog(context),
          ),
          const SizedBox(height: 10),
          _buildActionButton(
            label: 'Add Content',
            icon: Icons.edit_note,
            color: const Color(0xFF8B5CF6),
            onTap: () => _tabController.animateTo(3),
          ),
          const SizedBox(height: 10),
          _buildActionButton(
            label: 'View Reports',
            icon: Icons.bar_chart,
            color: const Color(0xFF10B981),
            onTap: () => _tabController.animateTo(2),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onTap,
      ),
    );
  }

  // --- TAB 2: Campaigns Management (Matches Top-Right Panel 2) ---
  Widget _buildCampaignsTab(BuildContext context, bool isDesktop) {
    final marketingProvider = Provider.of<MarketingProvider>(context);
    final allCampaigns = marketingProvider.campaigns;

    final filtered = allCampaigns.where((c) {
      if (_campaignFilter == 'All') return true;
      if (_campaignFilter == 'Social Media') return c.platform == 'Social Media';
      if (_campaignFilter == 'Google Ads') return c.platform == 'Google Ads';
      if (_campaignFilter == 'Email') return c.platform.contains('Email');
      if (_campaignFilter == 'SEO') return c.platform == 'SEO';
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 28 : 16,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Campaigns',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Create and manage your marketing campaigns.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('+ New Campaign'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.royalBlue,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _showAddCampaignDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filter Chips
          Row(
            children: [
              _buildFilterChip('All'),
              const SizedBox(width: 8),
              _buildFilterChip('Social Media'),
              const SizedBox(width: 8),
              _buildFilterChip('Google Ads'),
              const SizedBox(width: 8),
              _buildFilterChip('Email'),
              const SizedBox(width: 8),
              _buildFilterChip('SEO'),
            ],
          ),
          const SizedBox(height: 20),

          ...filtered.map((c) => _buildAuthenticCampaignCard(context, c)),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _campaignFilter == label;
    return InkWell(
      onTap: () => setState(() => _campaignFilter = label),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.royalBlue
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.royalBlue
                : Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkDivider
                    : AppColors.lightDivider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticCampaignCard(BuildContext context, CampaignModel c) {
    final marketingProvider =
        Provider.of<MarketingProvider>(context, listen: false);

    Widget channelIcon;
    if (c.name.contains('Instagram') || c.platform == 'Social Media') {
      channelIcon = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF833AB4), Color(0xFFFD1D1D), Color(0xFFFCB045)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 22),
      );
    } else if (c.name.contains('Google') || c.platform == 'Google Ads') {
      channelIcon = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF4285F4).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.play_arrow_rounded, color: Color(0xFF4285F4), size: 26),
      );
    } else if (c.name.contains('Email') || c.platform == 'Email Marketing') {
      channelIcon = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.royalBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.mail_rounded, color: Colors.white, size: 22),
      );
    } else {
      channelIcon = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF10B981),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'SEO',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    final isScheduled = c.status == CampaignStatus.scheduled;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkDivider
              : AppColors.lightDivider,
        ),
      ),
      child: Row(
        children: [
          channelIcon,
          const SizedBox(width: 16),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.purpose,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.royalBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        c.platform,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.royalBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isScheduled
                            ? const Color(0xFFF59E0B).withValues(alpha: 0.12)
                            : const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isScheduled ? 'Scheduled' : 'Active',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isScheduled
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Start Date',
                  style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                ),
                Text(
                  'Apr 5, 2025',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'End Date',
                  style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                ),
                Text(
                  'Apr 20, 2025',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Reach',
                style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
              ),
              Text(
                '${(c.reach / 1000).toStringAsFixed(1)}K',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20),
            onSelected: (val) {
              if (val == 'edit') {
                _showAddCampaignDialog(context, existing: c);
              } else if (val == 'pause') {
                marketingProvider.toggleCampaignStatus(c.id);
              } else if (val == 'duplicate') {
                marketingProvider.duplicateCampaign(c.id);
              } else if (val == 'delete') {
                marketingProvider.deleteCampaign(c.id);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'pause', child: Text('Toggle Status')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  // --- TAB 3: User Analytics (Matches Bottom-Center-Right Panel 5) ---
  Widget _buildUserAnalyticsTab(BuildContext context, bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 28 : 16,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'User Analytics',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Track user growth and engagement.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkDivider
                        : AppColors.lightDivider,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: AppColors.royalBlue),
                    SizedBox(width: 8),
                    Text(
                      'Apr 1, 2025 - Apr 30, 2025',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 4 Clean Analytics Cards
          if (isDesktop)
            Row(
              children: [
                _buildAnalyticsKpi(
                  title: 'Total Users',
                  value: '12,458',
                  trend: '↑ 12%',
                  icon: Icons.group_outlined,
                  color: AppColors.royalBlue,
                ),
                const SizedBox(width: 12),
                _buildAnalyticsKpi(
                  title: 'Active Users',
                  value: '8,732',
                  trend: '↑ 16%',
                  icon: Icons.person_pin_circle_outlined,
                  color: const Color(0xFF10B981),
                ),
                const SizedBox(width: 12),
                _buildAnalyticsKpi(
                  title: 'Retention Rate',
                  value: '72%',
                  trend: '↑ 8%',
                  icon: Icons.refresh_rounded,
                  color: const Color(0xFF8B5CF6),
                ),
                const SizedBox(width: 12),
                _buildAnalyticsKpi(
                  title: 'Avg. Session',
                  value: '4m 32s',
                  trend: '↑ 14%',
                  icon: Icons.timer_outlined,
                  color: const Color(0xFFF97316),
                ),
              ],
            )
          else ...[
            Row(
              children: [
                _buildAnalyticsKpi(
                  title: 'Total Users',
                  value: '12,458',
                  trend: '↑ 12%',
                  icon: Icons.group_outlined,
                  color: AppColors.royalBlue,
                ),
                const SizedBox(width: 12),
                _buildAnalyticsKpi(
                  title: 'Active Users',
                  value: '8,732',
                  trend: '↑ 16%',
                  icon: Icons.person_pin_circle_outlined,
                  color: const Color(0xFF10B981),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildAnalyticsKpi(
                  title: 'Retention Rate',
                  value: '72%',
                  trend: '↑ 8%',
                  icon: Icons.refresh_rounded,
                  color: const Color(0xFF8B5CF6),
                ),
                const SizedBox(width: 12),
                _buildAnalyticsKpi(
                  title: 'Avg. Session',
                  value: '4m 32s',
                  trend: '↑ 14%',
                  icon: Icons.timer_outlined,
                  color: const Color(0xFFF97316),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),

          if (isDesktop)
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: AppDownloadsOverviewChart()),
                SizedBox(width: 16),
                Expanded(flex: 5, child: CampaignPerformanceDonutChart()),
              ],
            )
          else ...[
            const AppDownloadsOverviewChart(),
            const SizedBox(height: 16),
            const CampaignPerformanceDonutChart(),
          ],
          const SizedBox(height: 24),

          if (isDesktop)
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: TopCountriesCard()),
                SizedBox(width: 16),
                Expanded(flex: 6, child: UserEngagementBarChartCard()),
              ],
            )
          else ...[
            const TopCountriesCard(),
            const SizedBox(height: 16),
            const UserEngagementBarChartCard(),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildAnalyticsKpi({
    required String title,
    required String value,
    required String trend,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkDivider
                : AppColors.lightDivider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              trend,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TAB 4: SOSTAC Strategy Framework ---
  Widget _buildSostacTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PR Smith SOSTAC® Planning Framework',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'The structured digital marketing blueprint used to launch the SmartWallet mobile application.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSostacPillar('S', 'Situation Analysis', 'Where are we now?',
              'Target audience: College students & budget-conscious young adults. Need for simple offline-first expense management with zero banking vulnerabilities.',
              AppColors.royalBlue),
          _buildSostacPillar('O', 'Objectives', 'Where do we want to go?',
              '100K impressions, 8.5K organic & performance downloads, 60% activation rate, and >25% Day 30 user retention.',
              const Color(0xFF10B981)),
          _buildSostacPillar('S', 'Strategy', 'How do we get there?',
              'Zero-risk, private finance positioning. Campus content flywheel with student budgeting templates.',
              const Color(0xFF8B5CF6)),
          _buildSostacPillar('T', 'Tactics', 'The details of strategy',
              'Instagram Reels, Google App Install ads, SEO student finance blog guides, and App Store Optimization (ASO).',
              const Color(0xFFEC4899)),
          _buildSostacPillar('A', 'Action', 'Implementation & execution',
              'Weekly content calendar, campus ambassador demo events, and 3-step in-app onboarding walkthrough.',
              const Color(0xFFF59E0B)),
          _buildSostacPillar('C', 'Control', 'How do we monitor performance?',
              'Tracking Daily Active Users (DAU), Cost Per Install (CPI), Funnel Drop-offs, and Cohort Retention.',
              const Color(0xFF06B6D4)),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSostacPillar(
      String letter, String title, String question, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkDivider
              : AppColors.lightDivider,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$title ($question)',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
