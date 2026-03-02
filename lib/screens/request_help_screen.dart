import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/location_provider.dart';
import '../providers/help_request_provider.dart';
import '../widgets/request_card.dart';
import '../widgets/loading_overlay.dart';
import 'request_detail_screen.dart';
import '../utils/ui_utils.dart';

/// ──────────────────────────────────────────────
///  REQUEST HELP SCREEN (TAB 3)
///  Student → Raise request
///  Volunteer → See nearby open requests
/// ──────────────────────────────────────────────

class RequestHelpScreen extends StatefulWidget {
  const RequestHelpScreen({super.key});

  @override
  State<RequestHelpScreen> createState() => _RequestHelpScreenState();
}

class _RequestHelpScreenState extends State<RequestHelpScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<app.AuthProvider>();
    final userModel = auth.userModel;

    if (userModel == null) {
      return const Scaffold(
        body: Center(child: Text('Please complete onboarding first.')),
      );
    }

    return userModel.isStudent
        ? const _StudentRequestView()
        : const _VolunteerRequestView();
  }
}

/// ──────────────────────────────────────────────
///  STUDENT VIEW — Raise request
/// ──────────────────────────────────────────────

class _StudentRequestView extends StatefulWidget {
  const _StudentRequestView();

  @override
  State<_StudentRequestView> createState() => _StudentRequestViewState();
}

class _StudentRequestViewState extends State<_StudentRequestView> {
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _raiseRequest() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<app.AuthProvider>();
    final loc = context.read<LocationProvider>();
    final helper = context.read<HelpRequestProvider>();

    if (loc.currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location not available yet')),
      );
      return;
    }

    final ok = await helper.raiseRequest(
      studentId: auth.uid!,
      title: _titleCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      lat: loc.lat,
      lng: loc.lng,
    );

    if (!mounted) return;
    if (ok) {
      _titleCtrl.clear();
      _noteCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request raised! A volunteer will help you soon.'),
          backgroundColor: AppConstants.primaryGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to raise request. Try again.'),
          backgroundColor: Colors.red.shade400,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final helper = context.watch<HelpRequestProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Help'),
        leading: IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () => UIUtils.showLogoutConfirmation(
            context,
            context.read<app.AuthProvider>(),
          ),
        ),
      ),
      body: LoadingOverlay(
        isLoading: helper.isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Raise request form
              Container(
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryGreen.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.help_outline_rounded,
                              color: AppConstants.primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Raise a Request',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Title of your problem',
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _noteCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Short description / note',
                          prefixIcon: Icon(Icons.note_alt_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            'GPS location auto-attached • 250m radius',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _raiseRequest,
                          icon: const Icon(Icons.send_rounded),
                          label: const Text('Raise Request'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // My requests
              const Text(
                'My Requests',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (helper.myRequests.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No requests yet.',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ),
                )
              else
                ...helper.myRequests.map(
                  (r) => RequestCard(
                    request: r,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestDetailScreen(request: r),
                      ),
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

/// ──────────────────────────────────────────────
///  VOLUNTEER VIEW — nearby open requests
/// ──────────────────────────────────────────────

class _VolunteerRequestView extends StatelessWidget {
  const _VolunteerRequestView();

  @override
  Widget build(BuildContext context) {
    final helper = context.watch<HelpRequestProvider>();
    final loc = context.watch<LocationProvider>();

    final nearby = helper.nearbyOpenRequests(
      loc.lat,
      loc.lng,
      AppConstants.helpRequestRadiusMeters,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Requests'),
        leading: IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () => UIUtils.showLogoutConfirmation(
            context,
            context.read<app.AuthProvider>(),
          ),
        ),
      ),
      body: nearby.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No requests nearby',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You\'ll see requests within 250m',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: nearby.length,
              itemBuilder: (_, i) {
                final r = nearby[i];
                final dist = loc.distanceTo(r.lat, r.lng);
                return RequestCard(
                  request: r,
                  distance: dist,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestDetailScreen(request: r),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
