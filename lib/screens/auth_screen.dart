import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/session_state.dart';
import '../core/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';

class AuthScreen extends StatefulWidget {
  final AppUserRole? initialRole;
  const AuthScreen({super.key, this.initialRole});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Log in' : 'Sign up')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.parchmentDeep, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(child: _ModeTab(label: 'Log in', selected: _isLogin, onTap: () => setState(() => _isLogin = true))),
                    Expanded(child: _ModeTab(label: 'Sign up', selected: !_isLogin, onTap: () => setState(() => _isLogin = false))),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              if (_isLogin)
                const _LoginForm()
              else
                _SignupForm(initialRole: widget.initialRole),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.forest : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppType.body(size: 13, weight: FontWeight.w500, color: selected ? AppColors.textOnDark : AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    final session = context.read<SessionState>();
    final success = await session.login(phone: _phoneController.text, password: _passwordController.text);
    if (!mounted) return;
    if (success) {
      AppHaptics.confirm();
      Navigator.of(context).pop();
    } else {
      AppHaptics.warn();
      setState(() => _error = session.lastError ?? 'Something went wrong.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Phone number', style: AppType.label()),
        const SizedBox(height: 6),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: '07XX XXX XXX'),
        ),
        const SizedBox(height: AppSpace.md),
        Text('Password', style: AppType.label()),
        const SizedBox(height: 6),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Enter your password'),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpace.sm),
          Text(_error!, style: AppType.body(size: 12, color: AppColors.terracotta)),
        ],
        const SizedBox(height: AppSpace.xl),
        ElevatedButton(
          onPressed: session.isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: session.isLoading
              ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnDark))
              : const Text('Log in'),
        ),
      ],
    );
  }
}

class _SignupForm extends StatefulWidget {
  final AppUserRole? initialRole;
  const _SignupForm({this.initialRole});

  @override
  State<_SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<_SignupForm> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  late AppUserRole _role;
  String? _error;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole ?? AppUserRole.farmer;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    final session = context.read<SessionState>();
    final success = await session.register(
      name: _nameController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      role: _role,
    );
    if (!mounted) return;
    if (success) {
      AppHaptics.confirm();
      Navigator.of(context).pop();
    } else {
      AppHaptics.warn();
      setState(() => _error = session.lastError ?? 'Something went wrong.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('I am a', style: AppType.label()),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppUserRole.values.map((role) {
            final selected = role == _role;
            return ChoiceChip(
              label: Text(_roleLabel(role)),
              selected: selected,
              onSelected: (_) {
                AppHaptics.select();
                setState(() => _role = role);
              },
              labelStyle: AppType.body(size: 12, color: selected ? AppColors.textOnDark : AppColors.textPrimary),
              selectedColor: AppColors.forest,
              backgroundColor: AppColors.white,
              side: BorderSide(color: AppColors.cardBorder, width: 0.75),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpace.md),
        Text('Full name', style: AppType.label()),
        const SizedBox(height: 6),
        TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'e.g. James Mwangi')),
        const SizedBox(height: AppSpace.md),
        Text('Phone number', style: AppType.label()),
        const SizedBox(height: 6),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: '07XX XXX XXX'),
        ),
        const SizedBox(height: AppSpace.md),
        Text('Password', style: AppType.label()),
        const SizedBox(height: 6),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Create a password'),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpace.sm),
          Text(_error!, style: AppType.body(size: 12, color: AppColors.terracotta)),
        ],
        const SizedBox(height: AppSpace.xl),
        ElevatedButton(
          onPressed: session.isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: session.isLoading
              ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnDark))
              : const Text('Create account'),
        ),
      ],
    );
  }

  String _roleLabel(AppUserRole role) {
    switch (role) {
      case AppUserRole.landLeaser:
        return 'Land leaser';
      case AppUserRole.farmer:
        return 'Farmer';
      case AppUserRole.buyer:
        return 'Buyer';
      case AppUserRole.seller:
        return 'Seller';
    }
  }
}
