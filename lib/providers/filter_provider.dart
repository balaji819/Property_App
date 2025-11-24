// lib/providers/filter_provider.dart
import 'package:flutter/material.dart';
import '../models/filter.dart';

class FilterProvider extends ChangeNotifier {
  // Filter state
  PropertyFilter filter = PropertyFilter();
  bool showFilters = false;
  bool isFilterPanelOpen = false;

  // UI State
  bool isApplyingFilters = false;
  String? filterError;

  // Search state
  String searchQuery = '';
  bool isSearching = false;

  // Price range state (for UI slider)
  RangeValues priceRange = const RangeValues(0, 1000000);
  double minPriceFilter = 0;
  double maxPriceFilter = 1000000;

  // Sorted/Filter history
  List<PropertyFilter> filterHistory = [];
  int maxHistorySize = 10;

  FilterProvider() {
    print('FilterProvider initialized');
  }

  // FILTER PANEL MANAGEMENT

  /// Toggle filter panel visibility
  void toggleFilterPanel() {
    print('Toggling filter panel: $showFilters → ${!showFilters}');
    showFilters = !showFilters;
    isFilterPanelOpen = showFilters;
    notifyListeners();
  }

  /// Open filter panel
  void openFilterPanel() {
    if (!showFilters) {
      print('Opening filter panel');
      showFilters = true;
      isFilterPanelOpen = true;
      notifyListeners();
    }
  }

  /// Close filter panel
  void closeFilterPanel() {
    if (showFilters) {
      print('Closing filter panel');
      showFilters = false;
      isFilterPanelOpen = false;
      notifyListeners();
    }
  }

  /// Check if filter panel is open
  bool isFilterPanelVisible() {
    return isFilterPanelOpen;
  }

  // PRICE FILTER

  /// Update price range from slider
  void updatePriceRange(double min, double max) {
    print('Updating price range: \$$min - \$$max');

    priceRange = RangeValues(min, max);
    minPriceFilter = min;
    maxPriceFilter = max;

    filter.minPrice = min;
    filter.maxPrice = max;

    notifyListeners();
  }

  /// Set minimum price
  void setMinPrice(double minPrice) {
    print('Setting minimum price: \$$minPrice');

    minPriceFilter = minPrice;
    filter.minPrice = minPrice;

    // Update range if needed
    if (minPrice > priceRange.end) {
      priceRange = RangeValues(minPrice, minPrice + 100000);
    } else {
      priceRange = RangeValues(minPrice, priceRange.end);
    }

    notifyListeners();
  }

  /// Set maximum price
  void setMaxPrice(double maxPrice) {
    print('Setting maximum price: \$$maxPrice');

    maxPriceFilter = maxPrice;
    filter.maxPrice = maxPrice;

    // Update range if needed
    if (maxPrice < priceRange.start) {
      priceRange = RangeValues(maxPrice - 100000, maxPrice);
    } else {
      priceRange = RangeValues(priceRange.start, maxPrice);
    }

    notifyListeners();
  }

  /// Get current price range
  RangeValues getPriceRange() {
    return priceRange;
  }

  /// Check if price filter is active
  bool isPriceFilterActive() {
    return filter.minPrice != null || filter.maxPrice != null;
  }

  // LOCATION FILTER

  void updateLocation(String? location) {
    print('Updating location: $location');

    if (location == "ALL" || location == null) {
      print('Clearing location filter');
      filter.location = null; // meaning ALL
    } else {
      filter.location = location;
    }

    notifyListeners();
  }

  /// Get current location filter
  String? getLocation() {
    return filter.location;
  }

  /// Clear location filter
  void clearLocationFilter() {
    print('Clearing location filter');
    filter.location = null;
    notifyListeners();
  }

  /// Check if location filter is active
  bool isLocationFilterActive() {
    return filter.location != null && filter.location!.isNotEmpty;
  }

  // STATUS FILTER

  /// Update status filter
  void updateStatus(String? status) {
    print('Updating status: $status');

    if (status == null || status.isEmpty) {
      print('Clearing status filter');
      filter.status = null;
    } else {
      filter.status = status;
    }

    notifyListeners();
  }

  /// Get current status filter
  String? getStatus() {
    return filter.status;
  }

  /// Clear status filter
  void clearStatusFilter() {
    print('Clearing status filter');
    filter.status = null;
    notifyListeners();
  }

  /// Check if status filter is active
  bool isStatusFilterActive() {
    return filter.status != null && filter.status!.isNotEmpty;
  }

  // TAGS FILTER

  /// Toggle tag selection
  void toggleTag(String tag) {
    print('Toggling tag: $tag');

    if (filter.tags.contains(tag)) {
      filter.tags.remove(tag);
      print('Tag removed: $tag');
    } else {
      filter.tags.add(tag);
      print('Tag added: $tag');
    }

    notifyListeners();
  }

  /// Add tag to filter
  void addTag(String tag) {
    if (!filter.tags.contains(tag)) {
      print('Adding tag: $tag');
      filter.tags.add(tag);
      notifyListeners();
    }
  }

  /// Remove tag from filter
  void removeTag(String tag) {
    if (filter.tags.contains(tag)) {
      print('Removing tag: $tag');
      filter.tags.remove(tag);
      notifyListeners();
    }
  }

  /// Check if tag is selected
  bool isTagSelected(String tag) {
    return filter.tags.contains(tag);
  }

  /// Get selected tags
  List<String> getSelectedTags() {
    return [...filter.tags];
  }

  /// Get selected tags count
  int getSelectedTagsCount() {
    return filter.tags.length;
  }

  /// Add multiple tags
  void addMultipleTags(List<String> tags) {
    print('Adding multiple tags: $tags');
    for (final tag in tags) {
      if (!filter.tags.contains(tag)) {
        filter.tags.add(tag);
      }
    }
    notifyListeners();
  }

  /// Clear all tags
  void clearTagsFilter() {
    print('Clearing all tags');
    filter.tags.clear();
    notifyListeners();
  }

  /// Check if tags filter is active
  bool isTagsFilterActive() {
    return filter.tags.isNotEmpty;
  }

  // SEARCH FILTER

  /// Update search query
  void updateSearchQuery(String query) {
    print('Updating search query: "$query"');

    if (query.isEmpty) {
      filter.searchQuery = null;
      searchQuery = '';
    } else {
      filter.searchQuery = query;
      searchQuery = query;
    }

    notifyListeners();
  }

  /// Get current search query
  String? getSearchQuery() {
    return filter.searchQuery;
  }

  /// Clear search query
  void clearSearchQuery() {
    print('Clearing search query');
    filter.searchQuery = null;
    searchQuery = '';
    notifyListeners();
  }

  /// Check if search is active
  bool isSearchActive() {
    return filter.searchQuery != null && filter.searchQuery!.isNotEmpty;
  }

  /// Start search mode
  void startSearching() {
    print('Starting search mode');
    isSearching = true;
    notifyListeners();
  }

  /// Stop search mode
  void stopSearching() {
    print('Stopping search mode');
    isSearching = false;
    clearSearchQuery();
    notifyListeners();
  }

  // COMBINED FILTER OPERATIONS

  /// Check if any filter is active
  bool hasActiveFilters() {
    return filter.hasActiveFilters;
  }

  /// Get count of active filters
  int getActiveFilterCount() {
    int count = 0;
    if (filter.minPrice != null) count++;
    if (filter.maxPrice != null) count++;
    if (filter.location != null && filter.location!.isNotEmpty) count++;
    if (filter.tags.isNotEmpty) count++;
    if (filter.status != null && filter.status!.isNotEmpty) count++;
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) count++;
    return count;
  }

  /// Get all active filters as readable list
  List<String> getActiveFiltersList() {
    final active = <String>[];

    if (filter.minPrice != null || filter.maxPrice != null) {
      final min = filter.minPrice?.toInt() ?? 0;
      final max = filter.maxPrice?.toInt() ?? 'Any';
      active.add('Price: \$$min - \$$max');
    }

    if (filter.location != null && filter.location!.isNotEmpty) {
      active.add('Location: ${filter.location}');
    }

    if (filter.status != null && filter.status!.isNotEmpty) {
      active.add('Status: ${filter.status}');
    }

    if (filter.tags.isNotEmpty) {
      active.add('Tags: ${filter.tags.join(", ")}');
    }

    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      active.add('Search: "${filter.searchQuery}"');
    }

    return active;
  }

  /// Get filter summary string
  String getFilterSummary() {
    final count = getActiveFilterCount();
    if (count == 0) return 'No filters applied';
    return 'Filters: $count active';
  }

  /// Reset all filters
  void resetAllFilters() {
    print('Resetting all filters');

    filter.reset();
    searchQuery = '';
    priceRange = const RangeValues(0, 1000000);
    minPriceFilter = 0;
    maxPriceFilter = 1000000;
    filterError = null;
    isApplyingFilters = false;

    notifyListeners();
  }

  /// Clear specific filter type
  void clearFilterType(String filterType) {
    print('Clearing filter type: $filterType');

    switch (filterType.toLowerCase()) {
      case 'price':
        filter.minPrice = null;
        filter.maxPrice = null;
        priceRange = const RangeValues(0, 1000000);
        minPriceFilter = 0;
        maxPriceFilter = 1000000;
        break;
      case 'location':
        filter.location = null;
        break;
      case 'status':
        filter.status = null;
        break;
      case 'tags':
        filter.tags.clear();
        break;
      case 'search':
        filter.searchQuery = null;
        searchQuery = '';
        break;
    }

    notifyListeners();
  }

  // FILTER HISTORY

  /// Add filter to history
  void _addToHistory(PropertyFilter appliedFilter) {
    print('Adding filter to history');

    filterHistory.add(PropertyFilter(
      minPrice: appliedFilter.minPrice,
      maxPrice: appliedFilter.maxPrice,
      location: appliedFilter.location,
      tags: [...appliedFilter.tags],
      status: appliedFilter.status,
      searchQuery: appliedFilter.searchQuery,
    ));

    // Keep history size limited
    if (filterHistory.length > maxHistorySize) {
      filterHistory.removeAt(0);
    }
  }

  /// Get filter history
  List<PropertyFilter> getFilterHistory() {
    return filterHistory;
  }

  /// Apply filter from history
  void applyFilterFromHistory(int index) {
    if (index >= 0 && index < filterHistory.length) {
      final historyFilter = filterHistory[index];
      filter = PropertyFilter(
        minPrice: historyFilter.minPrice,
        maxPrice: historyFilter.maxPrice,
        location: historyFilter.location,
        tags: [...historyFilter.tags],
        status: historyFilter.status,
        searchQuery: historyFilter.searchQuery,
      );
      print('Applied filter from history at index $index');
      notifyListeners();
    }
  }

  /// Clear filter history
  void clearFilterHistory() {
    print('Clearing filter history');
    filterHistory.clear();
    notifyListeners();
  }

  // ERROR HANDLING

  /// Set filter error message
  void setFilterError(String? error) {
    filterError = error;
    if (error != null) {
      print('Filter error: $error');
    }
    notifyListeners();
  }

  /// Clear filter error
  void clearFilterError() {
    filterError = null;
    notifyListeners();
  }

  /// Get filter error message
  String? getFilterError() {
    return filterError;
  }

  // APPLY FILTERS

  /// Mark filters as applying
  void setApplyingFilters(bool applying) {
    isApplyingFilters = applying;
    notifyListeners();
  }

  /// Check if filters are being applied
  bool isApplying() {
    return isApplyingFilters;
  }

  /// Get current filter state
  PropertyFilter getCurrentFilter() {
    return filter;
  }

  /// Apply filters (save to history)
  Future<void> applyFiltersWithHistory() async {
    try {
      print('Applying filters with history...');
      setApplyingFilters(true);
      _addToHistory(filter);
      await Future.delayed(const Duration(milliseconds: 300));
      print('Filters applied and saved to history');
    } catch (e) {
      setFilterError('Error applying filters: $e');
      print('Error: $e');
    } finally {
      setApplyingFilters(false);
    }
  }

  // FILTER SUGGESTIONS

  /// Get suggested filters based on active filters
  List<String> getSuggestedClearFilters() {
    final suggestions = <String>[];

    if (filter.minPrice != null) suggestions.add('price');
    if (filter.location != null) suggestions.add('location');
    if (filter.status != null) suggestions.add('status');
    if (filter.tags.isNotEmpty) suggestions.add('tags');
    if (filter.searchQuery != null) suggestions.add('search');

    return suggestions;
  }

  // IMPORT/EXPORT

  /// Export filter as map
  Map<String, dynamic> exportFilterAsMap() {
    return {
      'minPrice': filter.minPrice,
      'maxPrice': filter.maxPrice,
      'location': filter.location,
      'tags': filter.tags,
      'status': filter.status,
      'searchQuery': filter.searchQuery,
    };
  }

  /// Import filter from map
  void importFilterFromMap(Map<String, dynamic> filterMap) {
    print('📥 Importing filter from map');

    try {
      filter = PropertyFilter(
        minPrice: filterMap['minPrice'] as double?,
        maxPrice: filterMap['maxPrice'] as double?,
        location: filterMap['location'] as String?,
        tags: List<String>.from(filterMap['tags'] ?? []),
        status: filterMap['status'] as String?,
        searchQuery: filterMap['searchQuery'] as String?,
      );

      if (filter.minPrice != null || filter.maxPrice != null) {
        priceRange = RangeValues(
          filter.minPrice ?? 0,
          filter.maxPrice ?? 1000000,
        );
      }

      print('✅ Filter imported successfully');
      notifyListeners();
    } catch (e) {
      setFilterError('Error importing filter: $e');
      print('❌ Error importing filter: $e');
    }
  }

  // DEBUG

  /// Print debug information
  void printDebugInfo() {
    print('\n ===== FILTER PROVIDER DEBUG INFO =====');
    print('Has Active Filters: ${hasActiveFilters()}');
    print('Active Filter Count: ${getActiveFilterCount()}');
    print('Active Filters: ${getActiveFiltersList()}');
    print('Filter Panel Open: $isFilterPanelOpen');
    print('Is Searching: $isSearching');
    print('Current Price Range: ${priceRange.start} - ${priceRange.end}');
    print('Min Price Filter: $minPriceFilter');
    print('Max Price Filter: $maxPriceFilter');
    print('Location: ${filter.location}');
    print('Status: ${filter.status}');
    print('Tags: ${filter.tags}');
    print('Search Query: ${filter.searchQuery}');
    print('Filter History Size: ${filterHistory.length}');
    print('Error: $filterError');
    print('===== END DEBUG INFO =====\n');
  }
}