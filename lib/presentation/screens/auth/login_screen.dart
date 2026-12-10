import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/services/auth_service.dart';
import 'package:callerapp_frontend/presentation/widgets/auth/login_illustration.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/widgets/auth/login_field.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/home_screen.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_themes.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class LoginScreen extends StatefulWidget {
  static const name = 'login';
  final bool showBiometric;

  const LoginScreen({super.key, this.showBiometric = true});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;
  String? _error;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await AuthService.instance.login(
        _emailController.text,
        _passwordController.text,
      );
      if (mounted) context.goNamed(HomeScreen.name);
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo iniciar sesión. Intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppThemes.build(Brightness.light),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewportHeight = constraints.maxHeight;
                final compactHeight =
                    viewportHeight < AppStyles.loginCompactHeight;
                final referencePanelTop =
                    viewportHeight *
                    AppStyles.loginPanelTop /
                    AppStyles.loginReferenceHeight;
                const compactPanelContentHeight = 363.0;
                final maxPanelTop = viewportHeight > compactPanelContentHeight
                    ? viewportHeight - compactPanelContentHeight
                    : 0.0;
                final panelTop = referencePanelTop
                    .clamp(0, maxPanelTop)
                    .toDouble();
                final heroHeight =
                    viewportHeight *
                    AppStyles.loginHeroHeight /
                    AppStyles.loginReferenceHeight;
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: AppStyles.loginPanelMaxWidth,
                        minHeight: viewportHeight,
                      ),
                      child: SizedBox(
                        height: viewportHeight,
                        child: Stack(
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: heroHeight,
                              child: const LoginIllustration(),
                            ),
                            Positioned(
                              top: panelTop,
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: ColoredBox(
                                color: AppColors.lightCanvas,
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpacing.x4,
                                    vertical:
                                        viewportHeight >=
                                            AppStyles.loginReferenceHeight -
                                                AppSpacing.x4
                                        ? AppSpacing.x10 * 2
                                        : compactHeight
                                        ? AppSpacing.x2
                                        : AppSpacing.x6,
                                  ),
                                  child: AutofillGroup(
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Center(
                                            child: Image.asset(
                                              'lib/resources/images/Hada Corp-Logo-2022-10.png',
                                              width: 64,
                                              height: 22,
                                              semanticLabel: 'HADA Corp',
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.x4),
                                          Text(
                                            'Inicia sesión',
                                            textAlign: TextAlign.center,
                                            style: AppTypography.headline
                                                .copyWith(
                                                  height: 28 / 20,
                                                  color: AppColors.primaryColor,
                                                ),
                                          ),
                                          const SizedBox(height: AppSpacing.x4),
                                          LoginField(
                                            obscurePassword: _obscurePassword,
                                            onSubmitted: _submit,
                                            onTogglePassword: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                            label: 'Usuario',
                                            controller: _emailController,
                                            icon: Iconsax.user_copy,
                                            password: false,
                                          ),
                                          const SizedBox(height: AppSpacing.x4),
                                          LoginField(
                                            obscurePassword: _obscurePassword,
                                            onSubmitted: _submit,
                                            onTogglePassword: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                            label: 'Contraseña',
                                            controller: _passwordController,
                                            icon: Iconsax.lock_copy,
                                            password: true,
                                          ),
                                          if (_error != null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: AppSpacing.x3,
                                              ),
                                              child: Text(
                                                _error!,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .error,
                                                ),
                                                semanticsLabel: _error,
                                              ),
                                            ),
                                          const SizedBox(height: AppSpacing.x4),
                                          AppPressBounce(
                                            enabled: !_submitting,
                                            child: FilledButton(
                                              onPressed: _submitting
                                                  ? null
                                                  : _submit,
                                              style: FilledButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primaryColor,
                                                foregroundColor:
                                                    AppColors.whiteColor,
                                                minimumSize:
                                                    const Size.fromHeight(
                                                      AppSpacing.x12,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppSpacing.radius8,
                                                      ),
                                                ),
                                                textStyle: AppTypography.button
                                                    .copyWith(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              child: Text(
                                                _submitting
                                                    ? 'CONECTANDO…'
                                                    : 'Ingresar',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
