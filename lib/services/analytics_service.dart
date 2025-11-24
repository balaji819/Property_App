import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/analytics.dart';

class AnalyticsService {
  static const String _analyticsKey = 'property_analytics_v1';
  static const String _sessionKey = 'analytics_session_id';
  static const String _userKey = 'analytics_user_id';

  late SharedPreferences _prefs;
  String? _sessionId;
  String? _userId;
  bool _initialized = false;

  /// Initialize analytics service
  Future<void> initialize() async {
    try {
      if (_initialized) return;

      _prefs = await SharedPreferences.getInstance();
      _sessionId = _generateSessionId();
      _userId = _getUserId();

      print('Analytics initialized');
      print('Session ID: $_sessionId');
      print('User ID: $_userId');

      _initialized = true;
    } catch (e) {
      print('Error initializing analytics: $e');
    }
  }

  /// Track property view
  /// Called when user opens property detail screen
  Future<void> trackPropertyView({
    required String propertyId,
    required String propertyTitle,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        viewedAt: DateTime.now(),
        action: 'view',
        metadata: {
          ...?metadata,
          'sessionId': _sessionId,
          'userId': _userId,
        },
      );

      await _saveAnalytic(analytic);
      print('Property View Tracked: $propertyTitle (ID: $propertyId)');
    } catch (e) {
      print('Error tracking property view: $e');
    }
  }

  /// Track property click/interaction
  /// Called when user clicks buttons, links, etc.
  Future<void> trackPropertyClick({
    required String propertyId,
    required String propertyTitle,
    required String clickedElement,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        viewedAt: DateTime.now(),
        action: 'click',
        metadata: {
          'element': clickedElement,
          'sessionId': _sessionId,
          'userId': _userId,
          ...?metadata,
        },
      );

      await _saveAnalytic(analytic);
      print('Click Tracked: $clickedElement on $propertyTitle');
    } catch (e) {
      print('Error tracking click: $e');
    }
  }

  /// Track filter/search action
  Future<void> trackFilterUsed({
    required String filterType,
    required dynamic filterValue,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: 'filter_$filterType',
        propertyTitle: 'Filter Applied',
        viewedAt: DateTime.now(),
        action: 'filter',
        metadata: {
          'filterType': filterType,
          'filterValue': filterValue.toString(),
          'sessionId': _sessionId,
          'userId': _userId,
          ...?metadata,
        },
      );

      await _saveAnalytic(analytic);
      print('Filter Tracked: $filterType = $filterValue');
    } catch (e) {
      print('Error tracking filter: $e');
    }
  }

  /// Track search action
  Future<void> trackSearch({
    required String searchQuery,
    required int resultsCount,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: 'search_query',
        propertyTitle: 'Search: $searchQuery',
        viewedAt: DateTime.now(),
        action: 'search',
        metadata: {
          'query': searchQuery,
          'resultsCount': resultsCount,
          'sessionId': _sessionId,
          'userId': _userId,
          ...?metadata,
        },
      );

      await _saveAnalytic(analytic);
      print('Search Tracked: "$searchQuery" (Results: $resultsCount)');
    } catch (e) {
      print('Error tracking search: $e');
    }
  }

  /// Track image upload
  Future<void> trackImageUpload({
    required String propertyId,
    required String propertyTitle,
    double? fileSizeKb,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        viewedAt: DateTime.now(),
        action: 'image_upload',
        metadata: {
          'uploadTime': DateTime.now().toIso8601String(),
          'fileSizeKb': fileSizeKb,
          'sessionId': _sessionId,
          'userId': _userId,
          ...?metadata,
        },
      );

      await _saveAnalytic(analytic);
      print('Image Upload Tracked: $propertyTitle (${fileSizeKb?.toStringAsFixed(2)} KB)');
    } catch (e) {
      print('Error tracking image upload: $e');
    }
  }

  /// Track page navigation
  Future<void> trackNavigation({
    required String fromPage,
    required String toPage,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: 'nav_${fromPage}_to_$toPage',
        propertyTitle: 'Navigation',
        viewedAt: DateTime.now(),
        action: 'navigation',
        metadata: {
          'fromPage': fromPage,
          'toPage': toPage,
          'sessionId': _sessionId,
          'userId': _userId,
          ...?metadata,
        },
      );

      await _saveAnalytic(analytic);
      print('Navigation Tracked: $fromPage → $toPage');
    } catch (e) {
      print('Error tracking navigation: $e');
    }
  }

  /// Track custom event
  Future<void> trackCustomEvent({
    required String eventName,
    required String eventCategory,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final analytic = PropertyAnalytic(
        propertyId: 'event_$eventCategory',
        propertyTitle: eventName,
        viewedAt: DateTime.now(),
        action: eventCategory,
        metadata: {
          'eventName': eventName,
          'eventCategory': eventCategory,
          'sessionId': _sessionId,
          'userId': _userId,
          ...?metadata,
        },
      );

      await _saveAnalytic(analytic);
      print('Custom Event Tracked: $eventName ($eventCategory)');
    } catch (e) {
      print('Error tracking custom event: $e');
    }
  }

  /// Save analytic to local storage
  Future<void> _saveAnalytic(PropertyAnalytic analytic) async {
    try {
      final List<String> analytics = _prefs.getStringList(_analyticsKey) ?? [];
      analytics.add(jsonEncode(analytic.toJson()));
      await _prefs.setStringList(_analyticsKey, analytics);
    } catch (e) {
      print('Error saving analytic: $e');
    }
  }

  /// Get all analytics
  Future<List<PropertyAnalytic>> getAllAnalytics() async {
    try {
      final List<String> analytics = _prefs.getStringList(_analyticsKey) ?? [];
      print('Retrieved ${analytics.length} analytics records');

      return analytics
          .map((e) {
        try {
          return PropertyAnalytic.fromJson(jsonDecode(e) as Map<String, dynamic>);
        } catch (error) {
          print('Error parsing analytic: $error');
          return null;
        }
      })
          .whereType<PropertyAnalytic>()
          .toList();
    } catch (e) {
      print('Error retrieving analytics: $e');
      return [];
    }
  }

  /// Get analytics for date range
  Future<List<PropertyAnalytic>> getAnalyticsForDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final analytics = await getAllAnalytics();
      return analytics
          .where((a) =>
      a.viewedAt.isAfter(startDate) && a.viewedAt.isBefore(endDate))
          .toList();
    } catch (e) {
      print('Error getting analytics for date range: $e');
      return [];
    }
  }

  /// Get most viewed properties
  Future<Map<String, int>> getMostViewedProperties() async {
    try {
      final analytics = await getAllAnalytics();
      final viewCounts = <String, int>{};

      for (final analytic in analytics) {
        if (analytic.action == 'view') {
          viewCounts[analytic.propertyTitle] =
              (viewCounts[analytic.propertyTitle] ?? 0) + 1;
        }
      }

      // Sort by view count descending
      final sorted = Map.fromEntries(
        viewCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
      );

      print('Most viewed properties: $sorted');
      return sorted;
    } catch (e) {
      print('Error getting most viewed properties: $e');
      return {};
    }
  }

  /// Get property view count
  Future<int> getPropertyViewCount(String propertyTitle) async {
    try {
      final analytics = await getAllAnalytics();
      final count = analytics
          .where((a) => a.action == 'view' && a.propertyTitle == propertyTitle)
          .length;

      return count;
    } catch (e) {
      print('Error getting property view count: $e');
      return 0;
    }
  }

  /// Get most clicked elements
  Future<Map<String, int>> getMostClickedElements() async {
    try {
      final analytics = await getAllAnalytics();
      final clickCounts = <String, int>{};

      for (final analytic in analytics) {
        if (analytic.action == 'click') {
          final element = analytic.metadata['element'] as String?;
          if (element != null) {
            clickCounts[element] = (clickCounts[element] ?? 0) + 1;
          }
        }
      }

      print('Most clicked elements: $clickCounts');
      return clickCounts;
    } catch (e) {
      print('Error getting most clicked elements: $e');
      return {};
    }
  }

  /// Get filter usage statistics
  Future<Map<String, int>> getFilterUsageStats() async {
    try {
      final analytics = await getAllAnalytics();
      final filterStats = <String, int>{};

      for (final analytic in analytics) {
        if (analytic.action == 'filter') {
          final filterType = analytic.metadata['filterType'] as String?;
          if (filterType != null) {
            filterStats[filterType] = (filterStats[filterType] ?? 0) + 1;
          }
        }
      }

      print('Filter usage: $filterStats');
      return filterStats;
    } catch (e) {
      print('Error getting filter usage stats: $e');
      return {};
    }
  }

  /// Get search statistics
  Future<Map<String, int>> getSearchStatistics() async {
    try {
      final analytics = await getAllAnalytics();
      final searchStats = <String, int>{};

      for (final analytic in analytics) {
        if (analytic.action == 'search') {
          final query = analytic.metadata['query'] as String?;
          if (query != null) {
            searchStats[query] = (searchStats[query] ?? 0) + 1;
          }
        }
      }

      print('Search statistics: $searchStats');
      return searchStats;
    } catch (e) {
      print('Error getting search statistics: $e');
      return {};
    }
  }

  /// Get total view count
  Future<int> getTotalViewCount() async {
    try {
      final analytics = await getAllAnalytics();
      return analytics.where((a) => a.action == 'view').length;
    } catch (e) {
      print('Error getting total view count: $e');
      return 0;
    }
  }

  /// Get total click count
  Future<int> getTotalClickCount() async {
    try {
      final analytics = await getAllAnalytics();
      return analytics.where((a) => a.action == 'click').length;
    } catch (e) {
      print('Error getting total click count: $e');
      return 0;
    }
  }

  /// Get analytics summary
  Future<Map<String, dynamic>> getAnalyticsSummary() async {
    try {
      final analytics = await getAllAnalytics();
      final mostViewed = await getMostViewedProperties();
      final totalViews = await getTotalViewCount();
      final totalClicks = await getTotalClickCount();
      final filterUsage = await getFilterUsageStats();
      final searchStats = await getSearchStatistics();

      final summary = {
        'totalEvents': analytics.length,
        'totalViews': totalViews,
        'totalClicks': totalClicks,
        'mostViewedProperty': mostViewed.entries.first.key,
        'mostViewedCount': mostViewed.entries.first.value,
        'uniqueProperties': mostViewed.length,
        'filterUsage': filterUsage,
        'searchQueries': searchStats,
        'dateRange': {
          'start': analytics.isEmpty ? null : analytics.first.viewedAt.toIso8601String(),
          'end': analytics.isEmpty ? null : analytics.last.viewedAt.toIso8601String(),
        },
      };

      print('Analytics Summary: $summary');
      return summary;
    } catch (e) {
      print('Error getting analytics summary: $e');
      return {};
    }
  }

  /// Export analytics as JSON
  Future<String> exportAnalyticsAsJson() async {
    try {
      final analytics = await getAllAnalytics();
      final jsonData = jsonEncode(
        analytics.map((e) => e.toJson()).toList(),
      );
      print('Analytics exported (${analytics.length} events)');
      return jsonData;
    } catch (e) {
      print('Error exporting analytics: $e');
      return '[]';
    }
  }

  /// Export analytics summary as JSON
  Future<String> exportSummaryAsJson() async {
    try {
      final summary = await getAnalyticsSummary();
      final jsonData = jsonEncode(summary);
      print('Summary exported');
      return jsonData;
    } catch (e) {
      print('Error exporting summary: $e');
      return '{}';
    }
  }

  /// Print analytics to console
  Future<void> printAnalyticsToConsole() async {
    try {
      final analytics = await getAllAnalytics();
      print('\n ANALYTICS REPORT');
      print('Total Events: ${analytics.length}');
      print('---');
      for (var i = 0; i < analytics.length; i++) {
        final a = analytics[i];
        print('$i. [${a.action.toUpperCase()}] ${a.propertyTitle} - ${a.viewedAt}');
      }
      print('===== END REPORT =====\n');
    } catch (e) {
      print('Error printing analytics: $e');
    }
  }

  /// Clear all analytics
  Future<void> clearAllAnalytics() async {
    try {
      await _prefs.remove(_analyticsKey);
      print(' All analytics cleared');
    } catch (e) {
      print('Error clearing analytics: $e');
    }
  }

  /// Generate user ID if not exists
  String _generateSessionId() {
    return 'session_${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Get or generate user ID
  String _getUserId() {
    final existing = _prefs.getString(_userKey);
    if (existing != null) return existing;

    final newId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    _prefs.setString(_userKey, newId);
    return newId;
  }
}