import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/help_request_provider.dart';
import 'feedback_dialog.dart';

/// ──────────────────────────────────────────────
///  REQUEST DETAIL SCREEN
/// ──────────────────────────────────────────────

class RequestDetailScreen extends StatelessWidget {
  final HelpRequest request;

  const RequestDetailScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<app.AuthProvider>();
    final helper = context.read<HelpRequestProvider>();
    final isVolunteer = auth.userModel?.isVolunteer ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Request Detail')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          request.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _StatusBadge(status: request.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    request.note,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Location info
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 18, color: AppConstants.primaryGreen),
                      const SizedBox(width: 6),
                      Text(
                        'Lat: ${request.lat.toStringAsFixed(5)}, Lng: ${request.lng.toStringAsFixed(5)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  if (request.isClosed && request.rating != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${request.rating}/5',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (request.feedback != null &&
                            request.feedback!.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '"${request.feedback}"',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const Spacer(),

            // Action buttons
            if (isVolunteer && request.isOpen)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final ok = await helper.acceptRequest(
                        request.requestId, auth.uid!);
                    if (!context.mounted) return;
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Request accepted! Go help them 🙌'),
                          backgroundColor: AppConstants.primaryGreen,
                        ),
                      );
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'Could not accept — may already be taken.'),
                          backgroundColor: Colors.red.shade400,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Accept Request'),
                ),
              ),

            if (isVolunteer && request.isAccepted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await showDialog<Map<String, dynamic>>(
                      context: context,
                      builder: (_) => const FeedbackDialog(),
                    );
                    if (result != null && context.mounted) {
                      await helper.closeRequest(
                        request.requestId,
                        rating: result['rating'] as int,
                        feedback: result['feedback'] as String,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Request resolved! Thank you 🎉'),
                            backgroundColor: AppConstants.primaryGreen,
                          ),
                        );
                        Navigator.pop(context);
                      }
                    }
                  },
                  icon: const Icon(Icons.done_all),
                  label: const Text('Mark as Resolved'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.secondaryGreen,
                  ),
                ),
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  Color get _color {
    switch (status) {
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
