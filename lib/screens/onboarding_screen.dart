import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/location_provider.dart';
import '../widgets/loading_overlay.dart';

/// ──────────────────────────────────────────────
///  ONBOARDING SCREEN
/// ──────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedRole = 'student';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _deptCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    if (!_formKey.currentState!.validate()) return;

    // Request location permission
    final locProvider = context.read<LocationProvider>();
    await locProvider.init();

    if (!mounted) return;

    final auth = context.read<app.AuthProvider>();
    final success = await auth.completeOnboarding(
      name: _nameCtrl.text.trim(),
      role: _selectedRole,
      department: _deptCtrl.text.trim().isNotEmpty ? _deptCtrl.text.trim() : null,
      year: _yearCtrl.text.trim().isNotEmpty ? _yearCtrl.text.trim() : null,
    );

    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Something went wrong'),
          backgroundColor: Colors.red.shade400,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<app.AuthProvider>();

    return Scaffold(
      body: LoadingOverlay(
        isLoading: auth.isLoading,
        message: 'Setting up your profile…',
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Welcome! 👋',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tell us a little about yourself',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Name
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person_outline),
                      hintText: 'Full Name',
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter your name';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Role selector
                  const Text(
                    'I am a…',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _RoleChip(
                        label: 'Student',
                        icon: Icons.school,
                        selected: _selectedRole == 'student',
                        onTap: () =>
                            setState(() => _selectedRole = 'student'),
                      ),
                      const SizedBox(width: 12),
                      _RoleChip(
                        label: 'Volunteer',
                        icon: Icons.volunteer_activism,
                        selected: _selectedRole == 'volunteer',
                        onTap: () =>
                            setState(() => _selectedRole = 'volunteer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Department (optional)
                  TextFormField(
                    controller: _deptCtrl,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.business),
                      hintText: 'Department (optional)',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Year (optional)
                  TextFormField(
                    controller: _yearCtrl,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.calendar_today),
                      hintText: 'Year (optional)',
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Submit
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _complete,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Get Started'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ──────────────────────────────────────────────
///  ROLE CHIP — selectable role card
/// ──────────────────────────────────────────────

class _RoleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected
                ? AppConstants.primaryGreen.withValues(alpha: 0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppConstants.primaryGreen
                  : Colors.grey.shade300,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected
                    ? AppConstants.primaryGreen
                    : Colors.grey.shade500,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? AppConstants.primaryGreen
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
