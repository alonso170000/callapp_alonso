import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/presentation/validators/login_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class LoginField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool password;
  final bool obscurePassword;
  final VoidCallback onSubmitted;
  final VoidCallback onTogglePassword;

  const LoginField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    required this.password,
    required this.obscurePassword,
    required this.onSubmitted,
    required this.onTogglePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.body.copyWith(
            height: 19 / 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textDarkColor,
          ),
        ),
        const SizedBox(height: AppSpacing.x2),
        TextFormField(
          controller: controller,
          obscureText: password && obscurePassword,
          autocorrect: false,
          enableSuggestions: !password,
          keyboardType: password
              ? TextInputType.visiblePassword
              : TextInputType.text,
          textInputAction: password
              ? TextInputAction.done
              : TextInputAction.next,
          autofillHints: [
            password ? AutofillHints.password : AutofillHints.username,
          ],
          inputFormatters: [
            LengthLimitingTextInputFormatter(password ? 64 : 100),
          ],
          onFieldSubmitted: (_) {
            if (password) onSubmitted();
          },
          validator: (value) =>
              LoginValidators.field(value, password: password),
          cursorColor: AppColors.textDarkColor,
          style: AppTypography.body.copyWith(color: AppColors.textDarkColor),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.loginField,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x3,
              vertical: AppSpacing.x3,
            ),
            prefixIcon: Icon(
              icon,
              color: AppColors.textDarkColor,
              size: AppSpacing.icon24,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: AppSpacing.x10,
              minHeight: AppSpacing.x12,
            ),
            suffixIcon: password
                ? AppPressBounce(
                    child: IconButton(
                      tooltip: obscurePassword
                          ? 'Mostrar contraseña'
                          : 'Ocultar contraseña',
                      onPressed: onTogglePassword,
                      icon: Icon(
                        obscurePassword
                            ? Iconsax.eye_copy
                            : Iconsax.eye_slash_copy,
                        color: AppColors.textDarkColor,
                        size: AppSpacing.icon24,
                      ),
                    ),
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minWidth: AppSpacing.x12,
              minHeight: AppSpacing.x12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius8),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius8),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius8),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
