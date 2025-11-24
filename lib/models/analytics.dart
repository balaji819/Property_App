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
}