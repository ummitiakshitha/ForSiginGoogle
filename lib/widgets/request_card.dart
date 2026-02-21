import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/help_request.dart';

/// ──────────────────────────────────────────────
///  REQUEST CARD — Help request summary
/// ──────────────────────────────────────────────

class RequestCard extends StatelessWidget {
  final HelpRequest request;
  final double? distance;
  final VoidCallback? onTap;

  const RequestCard({
    super.key,
    required this.request,
    this.distance,
    this.onTap,
  });

  Color _statusColor() {
    switch (request.status) {
      case 'open':
        return Colors.orange;
      case 'accepted':
        return AppConstants.primaryGreen;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      request.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor().withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      request.status.toUpperCase(),
                      style: TextStyle(
                        color: _statusColor(),
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Note
              Text(
                request.note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),

              if (distance != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: AppConstants.primaryGreen),
                    const SizedBox(width: 4),
                    Text(
                      '${distance!.round()}m away',
                      style: const TextStyle(
                        color: AppConstants.secondaryGreen,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
