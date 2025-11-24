// lib/widgets/property_card.dart
import 'package:flutter/material.dart';
import '../models/property.dart';

class PropertyCard extends StatefulWidget {
  final Property property;
  final VoidCallback onTap;
  final VoidCallback? onImageTap;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;
  final bool showFavoriteButton;

  const PropertyCard({
    required this.property,
    required this.onTap,
    this.onImageTap,
    this.onFavoriteTap,
    this.isFavorite = false,
    this.showFavoriteButton = false,
    Key? key,
  }) : super(key: key);

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onHover(bool isHovering) {
    setState(() {
      _isHovered = isHovering;
    });
    if (isHovering) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 1.02).animate(
            CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
          ),
          child: Card(
            margin: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 16,
              vertical: 8,
            ),
            elevation: _isHovered ? 8 : 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Section with Overlay
                _buildImageSection(context),

                // Content Section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and Status Row
                      _buildTitleRow(context),
                      const SizedBox(height: 8),

                      // Location Row
                      _buildLocationRow(context),
                      const SizedBox(height: 12),

                      // Price and Details Row
                      _buildPriceAndDetailsRow(context),
                      const SizedBox(height: 12),

                      // Tags Row
                      if (widget.property.tags.isNotEmpty) ...[
                        _buildTagsRow(context),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build image section with overlay
  Widget _buildImageSection(BuildContext context) {
    return GestureDetector(
      onTap: widget.onImageTap,
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          // Image Container
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              color: Colors.grey[300],
            ),
            child: widget.property.images.isNotEmpty
                ? Image.network(
              widget.property.images[0],
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(
                child: Icon(
                  Icons.image_not_supported,
                  size: 48,
                  color: Colors.grey[600],
                ),
              ),
              loadingBuilder: (_, child, loading) {
                if (loading == null) return child;
                return Center(
                  child: CircularProgressIndicator(),
                );
              },
            )
                : Center(
              child: Icon(
                Icons.home,
                size: 48,
                color: Colors.grey[600],
              ),
            ),

          ),

          // Status Badge
          Positioned(
            top: 8,
            right: 8,
            left: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Badge
                _StatusBadge(status: widget.property.status),

                // Favorite Button
                if (widget.showFavoriteButton)
                  GestureDetector(
                    onTap: widget.onFavoriteTap,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        widget.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: widget.isFavorite ? Colors.red : Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build title and status row
  Widget _buildTitleRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            widget.property.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Build location row with icon
  Widget _buildLocationRow(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.location_on,
          size: 16,
          color: Colors.red[600],
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            widget.property.location.toString(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[700],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Build price and details row
  Widget _buildPriceAndDetailsRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Price
        Expanded(
          child: Text(
            '\$${widget.property.price.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.green[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Details (Bedrooms, Bathrooms, Area)
        Row(
          children: [
            _DetailChip(
              icon: Icons.bed,
              label: widget.property.bedrooms.toString(),
              size: 'small',
            ),
            const SizedBox(width: 8),
            _DetailChip(
              icon: Icons.bathtub,
              label: widget.property.bathrooms.toString(),
              size: 'small',
            ),
            const SizedBox(width: 8),
            // _DetailChip(
            //   icon: Icons.straighten,
            //   label: '${widget.property.area.toInt()}',
            //   size: 'small',
            // ),
          ],
        ),
      ],
    );
  }

  /// Build tags row
  Widget _buildTagsRow(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: widget.property.tags
          .take(3)
          .map(
            (tag) => Chip(
          label: Text(
            tag,
            style: const TextStyle(fontSize: 11),
          ),
          backgroundColor: Colors.blue[100],
          labelStyle: TextStyle(
            color: Colors.blue[900],
            fontSize: 11,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 2,
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      )
          .toList(),
    );
  }
}

/// Status Badge Widget
class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case 'Available':
        bgColor = Colors.green[100]!;
        textColor = Colors.green[900]!;
        icon = Icons.check_circle;
        break;
      case 'Sold':
        bgColor = Colors.red[100]!;
        textColor = Colors.red[900]!;
        icon = Icons.cloud_circle;
        break;
      case 'Upcoming':
        bgColor = Colors.orange[100]!;
        textColor = Colors.orange[900]!;
        icon = Icons.schedule;
        break;
      default:
        bgColor = Colors.grey[100]!;
        textColor = Colors.grey[900]!;
        icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 14),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Detail Chip Widget
class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String size; // 'small', 'medium', 'large'

  const _DetailChip({
    required this.icon,
    required this.label,
    this.size = 'medium',
  });

  @override
  Widget build(BuildContext context) {
    final isSmall = size == 'small';
    final iconSize = isSmall ? 12.0 : 14.0;
    final fontSize = isSmall ? 11.0 : 12.0;
    final padding = isSmall
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: Colors.grey[700]),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(fontSize: fontSize, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}

/// Property Card Skeleton (Loading State)
class PropertyCardSkeleton extends StatelessWidget {
  const PropertyCardSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Skeleton
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(12)),
              color: Colors.grey[300],
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          // Content Skeleton
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 16,
                  width: 200,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  width: 150,
                  color: Colors.grey[300],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}