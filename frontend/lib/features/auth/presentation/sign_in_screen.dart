import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import 'auth_providers.dart';
import '../../home/presentation/home_providers.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await ref.read(authControllerProvider.notifier).signIn();
    final auth = ref.read(authControllerProvider);
    if (!mounted) return;
    auth.when(
      data: (user) async {
        if (user == null) {
          setState(() {
            _busy = false;
            _error = 'Sign-in cancelled';
          });
          return;
        }
        ref.invalidate(childrenProvider);
        final children = await ref.read(childrenProvider.future);
        if (!mounted) return;
        if (children.isEmpty) {
          context.go('/onboarding');
        } else {
          ref.read(activeChildIdProvider.notifier).state = children.first.id;
          context.go('/home');
        }
      },
      error: (e, _) => setState(() {
        _busy = false;
        _error = '$e';
      }),
      loading: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEDE9FF), AppColors.lavenderBg, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Text(
                  'Maaki Diary',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Every Day. Every Step. Every Milestone.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Har din, bachche ke development ke liye kya karein?',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const Spacer(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                  ),
                ElevatedButton(
                  onPressed: _busy ? null : _signIn,
                  child: _busy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          ref.watch(appConfigProvider).firebaseConfigured
                              ? 'Continue with Google'
                              : 'Continue',
                        ),
                ),
                const SizedBox(height: 12),
                Text(
                  ref.watch(appConfigProvider).firebaseConfigured
                      ? 'Signed in securely with Google.'
                      : 'Local demo mode. Production uses Google Sign-In + https://maa.yaaro.online.',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
