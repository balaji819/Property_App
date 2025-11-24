import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/filter_provider.dart';
import '../providers/property_provider.dart';

class FilterWidget extends StatefulWidget {
  final List<String> locations;
  final List<String> tags;
  final List<String> statuses;
  final VoidCallback? onApplyFilters;
  final VoidCallback? onResetFilters;

  const FilterWidget({
    required this.locations,
    required this.tags,
    required this.statuses,
    this.onApplyFilters,
    this.onResetFilters,
    Key? key,
  }) : super(key: key);

  @override
  State<FilterWidget> createState() => _FilterWidgetState();
}

class _FilterWidgetState extends State<FilterWidget> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      return _buildMobileFilterPanel();
    } else {
      return _buildDesktopFilterPanel();
    }
  }

  /// Build mobile filter panel (bottom sheet)
  Widget _buildMobileFilterPanel() {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFilterHeader(),
          const SizedBox(height: 20),
          _buildPriceRangeFilter(),
          const SizedBox(height: 24),
          _buildLocationFilter(),
          const SizedBox(height: 24),
          _buildStatusFilter(),
          const SizedBox(height: 24),
          _buildTagsFilter(),
          const SizedBox(height: 32),
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// Build desktop filter panel (sidebar)
  Widget _buildDesktopFilterPanel() {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          right: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterHeader(),
            const SizedBox(height: 20),
            _buildPriceRangeFilter(),
            const SizedBox(height: 20),
            _buildLocationFilter(),
            const SizedBox(height: 20),
            _buildStatusFilter(),
            const SizedBox(height: 20),
            _buildTagsFilter(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  /// Build filter header with title and reset button
  Widget _buildFilterHeader() {
    return Consumer<FilterProvider>(
      builder: (context, filterProvider, _) {
        final activeCount = filterProvider.getActiveFilterCount();
        final hasFilters = filterProvider.hasActiveFilters();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (hasFilters)
                  Text(
                    '$activeCount active',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            if (hasFilters)
              Tooltip(
                message: 'Reset all filters',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      filterProvider.resetAllFilters();
                      widget.onResetFilters?.call();
                      print('Filters reset by user');
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.refresh,
                        size: 20,
                        color: Colors.blue[600],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Build price range filter
  Widget _buildPriceRangeFilter() {
    return Consumer<FilterProvider>(
      builder: (context, filterProvider, _) {
        final priceRange = filterProvider.getPriceRange();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Price Range',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (filterProvider.isPriceFilterActive())
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.blue[900],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Price Range Slider
            RangeSlider(
              values: priceRange,
              min: 0,
              max: 1000000,
              divisions: 100,
              labels: RangeLabels(
                '\$${priceRange.start.toInt()}',
                '\$${priceRange.end.toInt()}',
              ),
              onChanged: (values) {
                filterProvider.updatePriceRange(values.start, values.end);
              },
            ),
            // Price Display
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${priceRange.start.toInt()}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  Text(
                    '\$${priceRange.end.toInt()}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLocationFilter() {
    print("Locations passed to dropdown: ${widget.locations}");

    return Consumer<FilterProvider>(
      builder: (context, filterProvider, _) {
        final selectedLocation = filterProvider.getLocation();
        final isActive = filterProvider.isLocationFilterActive();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Location',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isActive)
                  Tooltip(
                    message: 'Clear location',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => filterProvider.clearLocationFilter(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.red[600],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            /// WORKING DROPDOWN
            DropdownButtonFormField<String>(
              value: selectedLocation ?? "ALL",
              hint: const Text('Select Location'),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              items: [
                const DropdownMenuItem(
                  value: "ALL",
                  child: Text('All Locations'),
                ),
                ...widget.locations.map(
                      (location) => DropdownMenuItem(
                    value: location,
                    child: Text(location),
                  ),
                ),
              ],
              onChanged: (value) {
                filterProvider.updateLocation(value);
              },
            ),
          ],
        );
      },
    );
  }


  /// Build status filter
  Widget _buildStatusFilter() {
    return Consumer<FilterProvider>(
      builder: (context, filterProvider, _) {
        final selectedStatus = filterProvider.getStatus();
        final isActive = filterProvider.isStatusFilterActive();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isActive)
                  Tooltip(
                    message: 'Clear status',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => filterProvider.clearStatusFilter(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.red[600],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedStatus,
              hint: const Text('Select Status'),
              decoration: InputDecoration(
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Statuses'),
                ),
                ...widget.statuses.map(
                      (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  ),
                ),
              ],
              onChanged: (value) {
                filterProvider.updateStatus(value);
              },
            ),
          ],
        );
      },
    );
  }

  /// Build tags filter
  Widget _buildTagsFilter() {
    return Consumer<FilterProvider>(
      builder: (context, filterProvider, _) {
        final selectedTags = filterProvider.getSelectedTags();
        final isActive = filterProvider.isTagsFilterActive();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tags',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isActive)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${selectedTags.length} selected',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.blue[900],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.tags
                  .map(
                    (tag) => FilterChip(
                  label: Text(tag),
                  selected: filterProvider.isTagSelected(tag),
                  onSelected: (_) {
                    filterProvider.toggleTag(tag);
                  },
                  backgroundColor: Colors.grey[100],
                  selectedColor: Colors.blue[100],
                  labelStyle: TextStyle(
                    color: filterProvider.isTagSelected(tag)
                        ? Colors.blue[900]
                        : Colors.grey[800],
                    fontWeight: FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: filterProvider.isTagSelected(tag)
                        ? Colors.blue[600]!
                        : Colors.grey[300]!,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                ),
              )
                  .toList(),
            ),
          ],
        );
      },
    );
  }

  /// Build action buttons
  Widget _buildActionButtons() {
    return Consumer2<FilterProvider, PropertyProvider>(
      builder: (context, filterProvider, propertyProvider, _) {
        final hasFilters = filterProvider.hasActiveFilters();

        return Column(
          children: [
            // Apply Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                  onPressed: () async {
                    final filter = filterProvider.getCurrentFilter(); // PropertyFilter from property.dart
                    await propertyProvider.applyFilters(filter); // No type mismatch
                    widget.onApplyFilters?.call();
                    if (mounted) {
                      Navigator.pop(context);
                    }
                  },
                icon: const Icon(Icons.check),
                label: const Text('Apply Filters'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Reset Button (only show if filters are active)
            if (hasFilters)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    filterProvider.resetAllFilters();
                    propertyProvider.resetFilters();
                    widget.onResetFilters?.call();
                    if (mounted) {
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset All'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.red[600]!),
                    foregroundColor: Colors.red[600],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            // Close Button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        );
      },
    );
  }
}