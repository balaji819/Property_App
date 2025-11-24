/// Main property model
class Property {
  final String id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final Location location;
  final List<String> images;
  final int bedrooms;
  final int bathrooms;
  final double areaSqFt;
  final List<String> tags;
  final String status;
  final DateTime dateListed;
  final Agent agent;

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.location,
    required this.images,
    required this.bedrooms,
    required this.bathrooms,
    required this.areaSqFt,
    required this.tags,
    required this.status,
    required this.dateListed,
    required this.agent,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Unknown Property',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] ?? 'USD',
      location: Location.fromJson(json['location'] ?? {}),
      images: List<String>.from(json['images'] ?? []),
      bedrooms: json['bedrooms'] as int? ?? 0,
      bathrooms: json['bathrooms'] as int? ?? 0,
      areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0.0,
      tags: List<String>.from(json['tags'] ?? []),
      status: json['status'] ?? 'Available',
      dateListed: DateTime.tryParse(json['dateListed'] ?? '') ?? DateTime.now(),
      agent: Agent.fromJson(json['agent'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'currency': currency,
    'location': location.toJson(),
    'images': images,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'areaSqFt': areaSqFt,
    'tags': tags,
    'status': status,
    'dateListed': dateListed.toIso8601String(),
    'agent': agent.toJson(),
  };

  @override
  String toString() => 'Property(id: $id, title: $title, price: $price)';
}

/// Location model
class Location {
  final String address;
  final String city;
  final String state;
  final String country;
  final String zip;
  final double latitude;
  final double longitude;

  bool get isNotEmpty => city.isNotEmpty;

  Location({
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.zip,
    required this.latitude,
    required this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? 'USA',
      zip: json['zip'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }



  Map<String, dynamic> toJson() => {
    'address': address,
    'city': city,
    'state': state,
    'country': country,
    'zip': zip,
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  String toString() => '$address, $city, $state $zip ,$country';
}

/// Agent model
class Agent {
  final String name;
  final String email;
  final String contact;

  Agent({
    required this.name,
    required this.email,
    required this.contact,
  });

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      name: json['name'] ?? 'Unknown Agent',
      email: json['email'] ?? '',
      contact: json['contact'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'contact': contact,
  };

  @override
  String toString() => '$name ($email)';
}

/// API Response wrapper
class PropertyResponse {
  final List<Property> properties;
  final int page;
  final int pageSize;
  final int totalProperties;
  final int totalPages;
  final String? error;
  final bool loading;
  final Map<String, dynamic>? filtersApplied;

  PropertyResponse({
    required this.properties,
    required this.page,
    required this.pageSize,
    required this.totalProperties,
    required this.totalPages,
    this.error,
    this.loading = false,
    this.filtersApplied,
  });

  factory PropertyResponse.fromJson(Map<String, dynamic> json) {
    return PropertyResponse(
      properties: (json['properties'] as List?)
          ?.map((e) => Property.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      totalProperties: json['totalProperties'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      error: json['error'],
      loading: json['loading'] as bool? ?? false,
      filtersApplied: json['filtersApplied'] as Map<String, dynamic>?,
    );
  }

  bool get hasError => error != null && error!.isNotEmpty;
  bool get hasProperties => properties.isNotEmpty;

  @override
  String toString() =>
      'PropertyResponse(page: $page, properties: ${properties.length}, totalProperties: $totalProperties)';
}

/// Property analytics model
class PropertyAnalytic {
  final String propertyId;
  final String propertyTitle;
  final DateTime viewedAt;
  Duration timeSpent;
  final String action; // 'view', 'click', 'filter', 'search', 'image_upload'
  final Map<String, dynamic> metadata;

  PropertyAnalytic({
    required this.propertyId,
    required this.propertyTitle,
    required this.viewedAt,
    this.timeSpent = const Duration(seconds: 0),
    this.action = 'view',
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() => {
    'propertyId': propertyId,
    'propertyTitle': propertyTitle,
    'viewedAt': viewedAt.toIso8601String(),
    'timeSpent': timeSpent.inSeconds,
    'action': action,
    'metadata': metadata,
  };

  factory PropertyAnalytic.fromJson(Map<String, dynamic> json) {
    return PropertyAnalytic(
      propertyId: json['propertyId'] ?? '',
      propertyTitle: json['propertyTitle'] ?? '',
      viewedAt: DateTime.tryParse(json['viewedAt'] ?? '') ?? DateTime.now(),
      timeSpent: Duration(seconds: json['timeSpent'] ?? 0),
      action: json['action'] ?? 'view',
      metadata: json['metadata'] ?? {},
    );
  }

  @override
  String toString() =>
      'PropertyAnalytic(propertyId: $propertyId, action: $action, timeSpent: ${timeSpent.inSeconds}s)';
}