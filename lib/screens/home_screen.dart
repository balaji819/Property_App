// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/filter_provider.dart';
import '../providers/property_provider.dart';
import '../services/analytics_service.dart';
import '../widgets/filter_widget.dart';
import '../widgets/property_card.dart';
import 'property_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController _scrollController;
  late TextEditingController _searchController;
  final AnalyticsService _analyticsService = AnalyticsService();
  bool _showSearchBar = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController();
    _scrollController.addListener(_onScroll);
    _analyticsService.initialize();

    print('HomeScreen initialized');
  }

  /// Handle scroll to load more properties (INFINITE SCROLLING)
  void _onScroll() {
    final provider = context.read<PropertyProvider>();

    // Trigger load when user scrolls to within 500px of bottom
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {

      // Only load more if:
      // 1. There's more data to load
      // 2. Not already loading more
      // 3. Not in initial loading state
      if (provider.hasMoreData &&
          !provider.isLoadingMore &&
          !provider.isLoading) {

        print('Infinite scroll triggered - Loading page ${provider.currentPage + 1}');
        provider.loadMoreProperties();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: _buildAppBar(),
      body: Consumer<PropertyProvider>(
        builder: (context, propertyProvider, _) {
          // Show loading on initial fetch
          if (propertyProvider.isLoading &&
              propertyProvider.properties.isEmpty) {
            return _buildLoadingState();
          }

          // Show error state
          if (propertyProvider.errorMessage != null &&
              propertyProvider.properties.isEmpty) {
            return _buildErrorState(propertyProvider);
          }

          // Show empty state
          if (propertyProvider.properties.isEmpty) {
            return _buildEmptyState();
          }

          // Show properties list with infinite scrolling
          return Column(
            children: [
              // Filter Summary (if filters are active)
              if (propertyProvider.hasActiveFilters())
                _buildFilterSummary(propertyProvider),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => propertyProvider.refreshProperties(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.only(
                      top: isMobile ? 8 : 16,
                      bottom: isMobile ? 8 : 16,
                    ),
                    // Count includes loading indicator when fetching more
                    itemCount: propertyProvider.properties.length +
                        (propertyProvider.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show loading indicator at bottom when fetching more
                      if (index == propertyProvider.properties.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Column(
                              children: [
                                const CircularProgressIndicator(),
                                const SizedBox(height: 12),
                                Text(
                                  propertyProvider.isLoading
                                      ? 'Searching... (${propertyProvider.getPropertyCount()} found so far)'
                                      : 'Loading more... (${propertyProvider.getPropertyCount()}/${propertyProvider.getTotalPropertyCount()})',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      // Display property card
                      final property = propertyProvider.properties[index];

                      return PropertyCard(
                        property: property,
                        onTap: () {
                          _analyticsService.trackPropertyView(
                            propertyId: property.id,
                            propertyTitle: property.title,
                            metadata: {
                              'location': property.location,
                              'price': property.price,
                            },
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PropertyDetailScreen(property: property),
                            ),
                          ).then((_) {
                            _analyticsService.trackNavigation(
                              fromPage: 'detail',
                              toPage: 'home',
                            );
                          });
                        },
                        onImageTap: () {
                          _analyticsService.trackPropertyClick(
                            propertyId: property.id,
                            propertyTitle: property.title,
                            clickedElement: 'property_image',
                          );
                        },
                      );
                    },
                  ),
                ),
              )
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
      drawer: _buildDrawer(),
    );
  }

  /// Build app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Properties'),
      elevation: 0,
      centerTitle: false,
      actions: [
        // Search Icon
        Consumer<FilterProvider>(
          builder: (context, filterProvider, _) {
            return IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _showSearchBar = !_showSearchBar;
                });
                if (!_showSearchBar) {
                  print('Closing search bar');
                  _searchController.clear();
                  filterProvider.clearSearchQuery();
                  context.read<PropertyProvider>().clearSearch();
                }
              },
              tooltip: 'Search',
            );
          },
        ),

        // Analytics Icon
        IconButton(
          icon: const Icon(Icons.analytics),
          onPressed: _showAnalyticsDashboard,
          tooltip: 'Analytics',
        ),

        // Filter Icon with badge
        Consumer<FilterProvider>(
          builder: (context, filterProvider, _) {
            final activeCount = filterProvider.getActiveFilterCount();
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showFilterPanel,
                  tooltip: 'Filters',
                ),
                if (activeCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$activeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
      bottom: _showSearchBar ? _buildSearchBar() : null,
    );
  }

  /// Build search bar
  PreferredSizeWidget _buildSearchBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Consumer<FilterProvider>(
        builder: (context, filterProvider, _) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[100],
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search all properties...',
                hintStyle: TextStyle(color: Colors.grey[500]),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    print('Clearing search');
                    _searchController.clear();
                    context.read<PropertyProvider>().clearSearch();
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (query) {
                setState(() {});
                print('Search text changed: "$query"');

                if (query.isNotEmpty && query.length >= 2) {
                  print('Triggering search for: "$query"');
                  context.read<PropertyProvider>().searchProperties(query);
                } else if (query.isEmpty) {
                  print('Clearing search (empty)');
                  context.read<PropertyProvider>().clearSearch();
                }
              },
              onSubmitted: (query) {
                print(' Search submitted: "$query"');

                if (query.isNotEmpty) {
                  filterProvider.updateSearchQuery(query);
                  context.read<PropertyProvider>().searchProperties(query);

                  _analyticsService.trackSearch(
                    searchQuery: query,
                    resultsCount: context
                        .read<PropertyProvider>()
                        .getPropertyCount(),
                  );

                  print('Search tracked - ${context.read<PropertyProvider>().getPropertyCount()} results');
                }
              },
            ),
          );
        },
      ),
    );
  }

  /// Build loading state
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading properties...',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState(PropertyProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[300],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              provider.errorMessage ?? 'Error loading properties',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              provider.fetchProperties(page: 1, reset: true);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              provider.testApiConnection();
            },
            icon: const Icon(Icons.info_outline),
            label: const Text('Test Connection'),
          ),
        ],
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No properties found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<FilterProvider>().resetAllFilters();
              context.read<PropertyProvider>().resetFilters();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  /// Build filter summary banner with progress
  Widget _buildFilterSummary(PropertyProvider provider) {
    final progress = provider.getTotalPropertyCount() > 0
        ? provider.getPropertyCount() / provider.getTotalPropertyCount()
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        border: Border(
          bottom: BorderSide(color: Colors.blue[200]!, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filters Applied: ${provider.getActiveFilterCount()}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[900],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Showing ${provider.getPropertyCount()} of ${provider.getTotalPropertyCount()} properties',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: Colors.blue[100],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  context.read<FilterProvider>().resetAllFilters();
                  provider.resetFilters();
                  _analyticsService.trackCustomEvent(
                    eventName: 'Filters Cleared',
                    eventCategory: 'filter',
                  );
                },
                icon: Icon(Icons.close, color: Colors.red[600]),
                label: Text('Clear',
                    style: TextStyle(color: Colors.red[600])),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build floating action button
  Widget? _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      icon: const Icon(Icons.arrow_upward),
      label: const Text('Top'),
    );
  }

  /// Build drawer
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue[600],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.home,
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Property Listing',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Properties'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Filters'),
            onTap: () {
              Navigator.pop(context);
              _showFilterPanel();
            },
          ),
          ListTile(
            leading: const Icon(Icons.analytics),
            title: const Text('Analytics'),
            onTap: () {
              Navigator.pop(context);
              _showAnalyticsDashboard();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Refresh'),
            onTap: () {
              Navigator.pop(context);
              context.read<PropertyProvider>().refreshProperties();
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Debug Info'),
            onTap: () {
              Navigator.pop(context);
              context.read<PropertyProvider>().printDebugInfo();
              context.read<FilterProvider>().printDebugInfo();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Debug info printed to console'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Show filter panel
  void _showFilterPanel() {
    final propertyProvider = context.read<PropertyProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: FilterWidget(
            locations: propertyProvider.availableLocations,
            tags: propertyProvider.availableTags,
            statuses: propertyProvider.availableStatuses,
            onApplyFilters: () {
              _analyticsService.trackCustomEvent(
                eventName: 'Filters Applied',
                eventCategory: 'filter',
              );
            },
            onResetFilters: () {
              _analyticsService.trackCustomEvent(
                eventName: 'Filters Reset',
                eventCategory: 'filter',
              );
            },
          ),
        ),
      ),
    );
  }

  /// Show analytics dashboard
  void _showAnalyticsDashboard() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Analytics Dashboard'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _analyticsService.getAnalyticsSummary(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No analytics data yet');
                }

                final data = snapshot.data!;
                final mostViewed = data['mostViewedProperty'] ?? 'N/A';
                final mostViewedCount = data['mostViewedCount'] ?? 0;
                final totalEvents = data['totalEvents'] ?? 0;
                final totalViews = data['totalViews'] ?? 0;
                final totalClicks = data['totalClicks'] ?? 0;
                final uniqueProperties = data['uniqueProperties'] ?? 0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAnalyticCard('Total Events', totalEvents.toString()),
                    const SizedBox(height: 12),
                    _buildAnalyticCard('Total Views', totalViews.toString()),
                    const SizedBox(height: 12),
                    _buildAnalyticCard('Total Clicks', totalClicks.toString()),
                    const SizedBox(height: 12),
                    _buildAnalyticCard(
                      'Unique Properties',
                      uniqueProperties.toString(),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'Most Viewed Property:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mostViewed,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$mostViewedCount views',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _analyticsService.printAnalyticsToConsole();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Analytics printed to console'),
                  ),
                );
              }
            },
            child: const Text('Export'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Build analytic card
  Widget _buildAnalyticCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.blue[600],
            ),
          ),
        ],
      ),
    );
  }
}