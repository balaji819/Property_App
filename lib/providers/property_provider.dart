// lib/providers/property_provider.dart

import 'package:flutter/material.dart';
import '../models/filter.dart';
import '../models/property.dart';
import '../services/api_service.dart';

class PropertyProvider extends ChangeNotifier {
  // API Service
  final ApiService apiService = ApiService();

  // State Management
  List<Property> properties = [];
  List<Property> allProperties = [];
  List<Property> filteredProperties = [];
  int currentPage = 1;
  int pageSize = 20;
  int totalProperties = 0;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMoreData = true;
  String? errorMessage;
  PropertyFilter currentFilter = PropertyFilter();

  // Filter Options
  List<String> availableLocations = [];
  List<String> availableTags = [];
  List<String> availableStatuses = ['Available', 'Sold', 'Upcoming'];

  // Additional State
  bool isRefreshing = false;
  DateTime? lastFetchTime;
  int totalFetched = 0;

  PropertyProvider() {
    print('PropertyProvider initialized');
    _loadInitialData();
  }

  /// Load initial data on app start
  Future<void> _loadInitialData() async {
    try {
      print('Loading initial property data...');
      await fetchProperties(page: 1, reset: true);
      _extractFilterOptions();
      print('Initial data loaded successfully');
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }

  /// Fetch properties from API with pagination
  Future<void> fetchProperties({
    int page = 1,
    bool reset = false,
  }) async {
    // Prevent duplicate requests for same page
    if (isLoading && page == currentPage && !reset) {
      print('Already loading this page, skipping duplicate request');
      return;
    }

    // Use isLoadingMore for pagination requests
    if (page > 1) {
      if (isLoadingMore) {
        print('Already loading more properties, skipping duplicate request');
        return;
      }
      isLoadingMore = true;
    } else {
      isLoading = true;
    }

    errorMessage = null;
    notifyListeners();

    try {
      print(' Fetching properties - Page: $page, PageSize: $pageSize, Total so far: ${properties.length}');

      final jsonResponse = await apiService.getProperties(
        page: page,
        pageSize: pageSize,
        filters: currentFilter.toQueryParams(),
      );

      // Parse properties from response
      final List<dynamic> propertiesList = jsonResponse['properties'] as List? ?? [];
      final parsedProperties = propertiesList
          .map((p) => Property.fromJson(p as Map<String, dynamic>))
          .toList();

      print('Received ${parsedProperties.length} properties from API');

      // Update state based on reset flag
      if (reset || page == 1) {
        // RESET: Replace entire list
        properties = parsedProperties;
        allProperties = parsedProperties;
        currentPage = 1;
        print(' Properties list reset with ${properties.length} items');
      } else {
        // PAGINATION: Append to existing list
        properties.addAll(parsedProperties);
        allProperties.addAll(parsedProperties);
        currentPage = page;
        print('Added ${parsedProperties.length} properties to existing list');
      }

      // Extract total from response
      totalProperties = jsonResponse['totalProperties'] as int? ?? 0;
      totalFetched = properties.length;

      // Calculate if more data is available
      hasMoreData = totalFetched < totalProperties;

      lastFetchTime = DateTime.now();

      print(' STATS - Loaded: $totalFetched / $totalProperties | Page: $currentPage | Has More: $hasMoreData');

      // Update filtered properties
      filteredProperties = properties;
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
      print(' Error fetching properties: $errorMessage');

      if (properties.isEmpty) {
        properties = [];
      }
    } finally {
      isLoading = false;
      isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Load more properties (pagination) - Called on scroll
  Future<void> loadMoreProperties() async {
    if (!hasMoreData) {
      print(' No more data to load');
      return;
    }

    if (isLoadingMore) {
      print(' Already loading more properties');
      return;
    }

    if (isLoading) {
      print('Initial load in progress, please wait');
      return;
    }

    print('Loading next page: ${currentPage + 1}');
    await fetchProperties(page: currentPage + 1, reset: false);
  }

  /// Refresh properties (pull-to-refresh)
  Future<void> refreshProperties() async {
    print('Refreshing properties...');
    isRefreshing = true;
    notifyListeners();

    try {
      await fetchProperties(page: 1, reset: true);
      print('Properties refreshed');
    } catch (e) {
      print('Error refreshing: $e');
    } finally {
      isRefreshing = false;
      notifyListeners();
    }
  }

  /// Apply filters to properties
  Future<void> applyFilters(PropertyFilter filter) async {
    print(' Applying filters: ${filter.toQueryParams()}');

    currentFilter = filter;
    currentPage = 1;
    properties = [];
    filteredProperties = [];
    hasMoreData = true;
    totalFetched = 0;

    notifyListeners();

    await fetchProperties(page: 1, reset: true);

    print(' Filters applied. Found ${properties.length} properties');
  }

  /// Reset all filters to default
  Future<void> resetFilters() async {
    print(' Resetting filters...');

    currentFilter.reset();
    currentPage = 1;
    properties = [];
    filteredProperties = [];
    hasMoreData = true;
    totalFetched = 0;

    notifyListeners();

    await fetchProperties(page: 1, reset: true);

    print(' Filters reset. Showing all properties');
  }
  /// Search properties by query string
  Future<void> searchProperties(String query) async {
    print('Searching for: "$query"');

    if (query.isEmpty) {
      // If empty, show all properties
      print(' Search query is empty, showing all properties');
      filteredProperties = properties;
      notifyListeners();
      return;
    }

    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      print('Loading ALL properties from API for search...');

      // Load ALL properties by fetching multiple pages
      List<Property> allPropertiesForSearch = [];
      int currentPage = 1;
      int totalProperties = 0;
      bool hasMore = true;

      while (hasMore) {
        print(' Fetching page $currentPage...');

        final response = await apiService.getProperties(
          page: currentPage,
          pageSize: 100, // Get 100 per page for faster loading
          filters: {},
        );

        final List<dynamic> propertiesList = response['properties'] as List? ?? [];
        final pageProperties = propertiesList
            .map((p) => Property.fromJson(p as Map<String, dynamic>))
            .toList();

        allPropertiesForSearch.addAll(pageProperties);
        totalProperties = response['totalProperties'] as int? ?? 0;

        print('   ✓ Loaded ${pageProperties.length} properties (Total so far: ${allPropertiesForSearch.length}/$totalProperties)');

        // Check if we have all properties
        if (allPropertiesForSearch.length >= totalProperties) {
          hasMore = false;
          print(' All $totalProperties properties loaded');
        } else {
          currentPage++;
        }
      }

      print('Searching within ${allPropertiesForSearch.length} total properties...');

      // Perform LOCAL search on ALL loaded properties
      final q = query.toLowerCase();
      final searchResults = allPropertiesForSearch.where((p) {
        final title = p.title.toLowerCase();
        final desc = p.description.toLowerCase();
        final city = p.location.city.toLowerCase();
        final status = p.status.toLowerCase();
        final tags = p.tags.join(" ").toLowerCase();
        final address = p.location.address.toLowerCase();
        final bedrooms = p.bedrooms.toString();
        final bathrooms = p.bathrooms.toString();
        final price = p.price.toString();

        return title.contains(q) ||
            desc.contains(q) ||
            city.contains(q) ||
            status.contains(q) ||
            tags.contains(q) ||
            address.contains(q) ||
            bedrooms.contains(q) ||
            bathrooms.contains(q) ||
            price.contains(q);
      }).toList();

      // Update the main properties list with search results
      properties = searchResults;
      filteredProperties = searchResults;
      currentPage = 1;
      hasMoreData = false; // No pagination for search results

      print(' Search complete - Found ${searchResults.length} results out of $totalProperties total properties');
      print(' Search matched in: title, description, location, status, tags, address, bedrooms, bathrooms, price');

      notifyListeners();

    } catch (e) {
      errorMessage = 'Search failed: $e';
      print(' Error searching: $errorMessage');
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Clear search and reset to all properties with pagination
  Future<void> clearSearch() async {
    print(' Clearing search...');

    currentFilter.searchQuery = null;
    currentPage = 1;
    properties = [];
    filteredProperties = [];
    hasMoreData = true;
    totalFetched = 0;
    isLoading = true;

    notifyListeners();

    try {
      await fetchProperties(page: 1, reset: true);
      print(' Search cleared - showing all properties with pagination');
    } catch (e) {
      print(' Error clearing search: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Filter by price range
  Future<void> filterByPrice(double minPrice, double maxPrice) async {
    print(' Filtering by price: \$$minPrice - \$$maxPrice');

    currentFilter.minPrice = minPrice;
    currentFilter.maxPrice = maxPrice;
    currentPage = 1;
    properties = [];
    totalFetched = 0;

    notifyListeners();

    await fetchProperties(page: 1, reset: true);
  }

  /// Filter by location
  Future<void> filterByLocation(String location) async {
    print(' Filtering by location: $location');

    currentFilter.location = location;
    currentPage = 1;
    properties = [];
    totalFetched = 0;

    notifyListeners();

    await fetchProperties(page: 1, reset: true);
  }

  /// Filter by status
  Future<void> filterByStatus(String status) async {
    print(' Filtering by status: $status');

    currentFilter.status = status;
    currentPage = 1;
    properties = [];
    totalFetched = 0;

    notifyListeners();

    await fetchProperties(page: 1, reset: true);
  }

  /// Filter by tags
  Future<void> filterByTags(List<String> tags) async {
    print(' Filtering by tags: $tags');

    currentFilter.tags = tags;
    currentPage = 1;
    properties = [];
    totalFetched = 0;

    notifyListeners();

    await fetchProperties(page: 1, reset: true);
  }

  /// Extract available filter options from properties
  void _extractFilterOptions() {
    try {
      final locations = <String>{};
      final tags = <String>{};

      for (final property in properties) {
        if (property.location.isNotEmpty) {
          locations.add(property.location.city);
        }
        tags.addAll(property.tags);
      }

      availableLocations = locations.toList()..sort();
      availableTags = tags.toList()..sort();

      print(' Available Locations: ${availableLocations.length}');
      print(' Available Tags: ${availableTags.length}');
      print(' Available Statuses: ${availableStatuses.length}');

      notifyListeners();
    } catch (e) {
      print(' Error extracting filter options: $e');
    }
  }

  /// Get property by ID
  Property? getPropertyById(String id) {
    try {
      return properties.firstWhere(
            (p) => p.id == id,
        orElse: () => throw 'Property not found',
      );
    } catch (e) {
      print(' Error getting property: $e');
      return null;
    }
  }

  /// Get property by index in list
  Property? getPropertyByIndex(int index) {
    if (index >= 0 && index < properties.length) {
      return properties[index];
    }
    return null;
  }

  /// Get all unique locations from properties
  List<String> getUniqueLocations() {
    return availableLocations;
  }

  /// Get all unique tags from properties
  List<String> getUniqueTags() {
    return availableTags;
  }

  /// Get count of properties
  int getPropertyCount() {
    return properties.length;
  }

  /// Get total count from API
  int getTotalPropertyCount() {
    return totalProperties;
  }

  /// Check if there are more properties to load
  bool hasMorePropertiesToLoad() {
    return hasMoreData;
  }

  /// Check if properties are currently loading
  bool isCurrentlyLoading() {
    return isLoading;
  }

  /// Get last fetch time
  DateTime? getLastFetchTime() {
    return lastFetchTime;
  }

  /// Check if there's an active filter applied
  bool hasActiveFilters() {
    return currentFilter.hasActiveFilters;
  }

  /// Get active filter count
  int getActiveFilterCount() {
    int count = 0;
    if (currentFilter.minPrice != null) count++;
    if (currentFilter.maxPrice != null) count++;
    if (currentFilter.location != null && currentFilter.location!.isNotEmpty) count++;
    if (currentFilter.tags.isNotEmpty) count++;
    if (currentFilter.status != null && currentFilter.status!.isNotEmpty) count++;
    if (currentFilter.searchQuery != null && currentFilter.searchQuery!.isNotEmpty) count++;
    return count;
  }

  /// Get properties by location
  List<Property> getPropertiesByLocation(String location) {
    return properties.where((p) => p.location.city == location).toList();
  }

  /// Get properties by status
  List<Property> getPropertiesByStatus(String status) {
    return properties.where((p) => p.status == status).toList();
  }

  /// Get properties with specific tag
  List<Property> getPropertiesWithTag(String tag) {
    return properties.where((p) => p.tags.contains(tag)).toList();
  }

  /// Get properties in price range
  List<Property> getPropertiesInPriceRange(double min, double max) {
    return properties.where((p) => p.price >= min && p.price <= max).toList();
  }

  /// Get top properties by price
  List<Property> getTopExpensiveProperties({int limit = 10}) {
    final sorted = [...properties]..sort((a, b) => b.price.compareTo(a.price));
    return sorted.take(limit).toList();
  }

  /// Get cheapest properties
  List<Property> getCheapestProperties({int limit = 10}) {
    final sorted = [...properties]..sort((a, b) => a.price.compareTo(b.price));
    return sorted.take(limit).toList();
  }

  /// Get average property price
  double getAveragePropertyPrice() {
    if (properties.isEmpty) return 0;
    final total = properties.fold<double>(0, (sum, p) => sum + p.price);
    return total / properties.length;
  }

  /// Get property statistics
  Map<String, dynamic> getPropertyStatistics() {
    if (properties.isEmpty) {
      return {
        'totalProperties': 0,
        'averagePrice': 0,
        'minPrice': 0,
        'maxPrice': 0,
        'locationCount': 0,
        'tagCount': 0,
      };
    }

    final prices = properties.map((p) => p.price).toList()..sort();

    return {
      'totalProperties': properties.length,
      'averagePrice': getAveragePropertyPrice(),
      'minPrice': prices.first,
      'maxPrice': prices.last,
      'locationCount': availableLocations.length,
      'tagCount': availableTags.length,
      'availableCount': properties.where((p) => p.status == 'Available').length,
      'soldCount': properties.where((p) => p.status == 'Sold').length,
      'upcomingCount': properties.where((p) => p.status == 'Upcoming').length,
    };
  }

  /// Clear all data and reset state
  Future<void> clearData() async {
    print(' Clearing all data...');

    properties = [];
    filteredProperties = [];
    currentPage = 1;
    totalProperties = 0;
    hasMoreData = true;
    errorMessage = null;
    currentFilter.reset();
    totalFetched = 0;

    notifyListeners();

    print(' Data cleared');
  }

  /// Test API connectivity
  Future<bool> testApiConnection() async {
    try {
      print('Testing API connection...');
      final isConnected = await apiService.testConnection();
      if (isConnected) {
        print(' API connection successful');
      } else {
        print(' API connection failed');
      }
      return isConnected;
    } catch (e) {
      print(' Error testing connection: $e');
      return false;
    }
  }

  /// Print debug information
  void printDebugInfo() {
    print('\nPROPERTY PROVIDER DEBUG INFO ');
    print('Total Properties (from API): $totalProperties');
    print('Loaded Properties: $totalFetched');
    print('Current Page: $currentPage');
    print('Page Size: $pageSize');
    print('Has More Data: $hasMoreData');
    print('Is Loading: $isLoading');
    print('Is Loading More: $isLoadingMore');
    print('Error: $errorMessage');
    print('Active Filters: ${getActiveFilterCount()}');
    print('Available Locations: ${availableLocations.length}');
    print('Available Tags: ${availableTags.length}');
    print('Last Fetch Time: $lastFetchTime');
    if (totalProperties > 0) {
      final progress = (totalFetched / totalProperties * 100).toStringAsFixed(1);
      print('Progress: $progress%');
    }
    print('END DEBUG INFO\n');
  }

  @override
  void dispose() {
    print('PropertyProvider disposing...');
    apiService.dispose();
    super.dispose();
  }
}