// lib/models/filter.dart

class PropertyFilter {
  double? minPrice;
  double? maxPrice;
  String? location;
  List<String> tags;
  String? status;
  String? searchQuery;

  PropertyFilter({
    this.minPrice,
    this.maxPrice,
    this.location,
    this.tags = const [],
    this.status,
    this.searchQuery,
  });

  /// Create a copy with modifications
  PropertyFilter copyWith({
    double? minPrice,
    double? maxPrice,
    String? location,
    List<String>? tags,
    String? status,
    String? searchQuery,
  }) {
    return PropertyFilter(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      location: location ?? this.location,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }


  /// It only supports: page, page_size, min_price, max_price, location, tags, status
  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};

    // Price filters
    if (minPrice != null) {
      params['min_price'] = minPrice!.toInt();
      print('✓ Filter: min_price = ${minPrice!.toInt()}');
    }

    if (maxPrice != null) {
      params['max_price'] = maxPrice!.toInt();
      print('✓ Filter: max_price = ${maxPrice!.toInt()}');
    }

    // Location filter
    if (location != null && location!.isNotEmpty) {
      params['location'] = location;
      print('✓ Filter: location = $location');
    }

    // Tags filter (API expects: tags=New&tags=Furnished)
    if (tags.isNotEmpty) {
      params['tags'] = tags;
      print('✓ Filter: tags = $tags');
    }

    // Status filter
    if (status != null && status!.isNotEmpty) {
      params['status'] = status;
      print('✓ Filter: status = $status');
    }

    // NOTE: Search is NOT sent to API - it's done locally in searchProperties()
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      print('Search query "$searchQuery" will be used for LOCAL search only');
    }

    return params;
  }

  void reset() {
    minPrice = null;
    maxPrice = null;
    location = null;
    tags = [];
    status = null;
    searchQuery = null;
  }

  bool get hasActiveFilters =>
      minPrice != null ||
          maxPrice != null ||
          location != null ||
          tags.isNotEmpty ||
          status != null ||
          (searchQuery?.isNotEmpty ?? false);

  @override
  String toString() =>
      'PropertyFilter(minPrice: $minPrice, maxPrice: $maxPrice, location: $location, status: $status, searchQuery: $searchQuery)';
}