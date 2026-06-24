import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/config/auth_config.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../../../core/widgets/cs_value_prop_card.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _obscurePassword = true;
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _error = null);
    try {
      await ref.read(authProvider.notifier).loginWithGoogle();
      if (mounted) {
        _showSuccessToast();
        context.go('/home');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    try {
      final auth = ref.read(authProvider.notifier);
      if (_isRegisterMode) {
        await auth.register(_emailController.text.trim(), _passwordController.text);
      } else {
        await auth.login(_emailController.text.trim(), _passwordController.text);
      }
      if (mounted) {
        _showSuccessToast();
        context.go('/home');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  void _showSuccessToast() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Symbols.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(l10n.loginSuccess),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = ref.watch(authProvider).isLoading;
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);

    return CsScreenScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/logo/carspace-logo.png',
                    width: 88,
                    height: 88,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(Symbols.directions_car, color: Colors.white, size: 40),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: RichText(
                  text: TextSpan(
                    style: theme.textTheme.headlineLarge,
                    children: [
                      const TextSpan(text: 'Car'),
                      TextSpan(text: 'Space', style: TextStyle(color: colors.primary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l10n.appTagline,
                  style: theme.textTheme.bodyMedium?.copyWith(color: colors.sub),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),
              CsValuePropCard(
                icon: Symbols.pin_drop,
                title: l10n.valuePropStations,
              ),
              const SizedBox(height: 10),
              CsValuePropCard(
                icon: Symbols.payments,
                title: l10n.valuePropPrices,
              ),
              const SizedBox(height: 10),
              CsValuePropCard(
                icon: Symbols.verified,
                title: l10n.valuePropTrust,
              ),
              const SizedBox(height: 28),
              CsTextField(
                controller: _emailController,
                label: l10n.email,
                prefixIcon: Icon(Symbols.mail, color: colors.sub),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              CsTextField(
                controller: _passwordController,
                label: l10n.password,
                prefixIcon: Icon(Symbols.lock, color: colors.sub),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword ? Symbols.visibility : Symbols.visibility_off,
                    color: colors.sub,
                  ),
                ),
                obscureText: _obscurePassword,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.errorBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Symbols.error, color: colors.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_error!, style: TextStyle(color: colors.error, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_isRegisterMode ? l10n.signUp : l10n.login),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: isLoading
                    ? null
                    : () => setState(() => _isRegisterMode = !_isRegisterMode),
                child: Text(_isRegisterMode ? l10n.login : l10n.signUp),
              ),
              if (AuthConfig.googleSignInEnabled) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: isLoading ? null : _loginWithGoogle,
                  icon: Icon(Symbols.login, size: 20),
                  label: Text(l10n.signInWithGoogle),
                ),
              ],
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: isLoading
                    ? null
                    : () {
                        ref.read(authProvider.notifier).continueAsGuest();
                        context.go('/home');
                      },
                icon: Icon(Symbols.person_outline, size: 20),
                label: Text(l10n.guestMode),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
