import 'package:flutter/material.dart';
import '../core/constants.dart';

/// ──────────────────────────────────────────────
///  PLACE CARD — Nearby campus place info
/// ──────────────────────────────────────────────

class PlaceCard extends StatelessWidget {
  final String name;
  final String type;
  final double distanceMeters;
  final VoidCallback? onTap;

  const PlaceCard({
    super.key,
    required this.name,
    required this.type,
    required this.distanceMeters,
    this.onTap,
  });

  IconData _iconForType(String t) {
    switch (t.toLowerCase()) {
      case 'library':
        return Icons.local_library;
      case 'cafeteria':
        return Icons.restaurant;
      case 'auditorium':
        return Icons.theater_comedy;
      case 'lab':
        return Icons.science;
      case 'admin':
        return Icons.admin_panel_settings;
      default:
        return Icons.place;
    }
  }

  String _formatDistance(double m) {
    if (m < 1000) return '${m.round()}m';
    return '${(m / 1000).toStringAsFixed(1)}km';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppConstants.accentGradientStart,
                      AppConstants.accentGradientEnd,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _iconForType(type),
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),

              // Name + type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      type,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // Distance badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConstants.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _formatDistance(distanceMeters),
                  style: const TextStyle(
                    color: AppConstants.secondaryGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
