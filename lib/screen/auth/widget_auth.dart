import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_logo.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/controller/network_cubit.dart';
import 'package:tulip/controller/network_state.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:tulip/utils/services/button_widget.dart';
import 'package:tulip/utils/services/custom_validation.dart';
import 'package:tulip/utils/services/defualt_text_form_faild.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

/// Labelled auth field: visible label above, field below, inline error.
Widget formAuth(
  BuildContext context, {
  required String title,
  required String hint,
  String? pathIcon,
  String? prefixIcon,
  required TextEditingController controller,
  TextInputType? textInputType,
  String? Function(dynamic)? validator,
  Function? ontapIcon,
  bool? obscureText,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: AppDesign.strongText(context),
          ),
        ),
      ),
      ValidateWidget(
        validator: validator,
        child: TextFormFieldWidget(
          hintText: hint,
          isIcon: pathIcon != null ? true : false,
          isPreffix: prefixIcon != null,
          pathIconPrefix: prefixIcon,
          pathIcon: pathIcon,
          ontapIcon: ontapIcon,
          controller: controller,
          textInputType: textInputType,
          obscureText: obscureText ?? false,
        ),
      ),
    ],
  );
}

/// Auth layout: brand gradient hero (with drifting light orbs) behind a
/// scrolling column; [authCard] places the title on the gradient and the
/// form in a card that overlaps it.
Widget authScreenScaffold({
  required BuildContext context,
  required Widget child,
  bool showBack = true,
}) {
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
    ),
    child: Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 340,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppDesign.brandGradient(),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppDesign.radiusXl + 12),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: const HeroOrbs(intensity: 1.2),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    AppDesign.space20,
                    AppDesign.space8,
                    AppDesign.space20,
                    MediaQuery.of(context).viewInsets.bottom +
                        AppDesign.space24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: AppDesign.minTouchTarget,
                            child:
                                showBack
                                    ? Material(
                                      color: Colors.white.withValues(
                                        alpha: .16,
                                      ),
                                      shape: const CircleBorder(),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap:
                                            () => Navigator.maybePop(context),
                                        child: SizedBox(
                                          width: AppDesign.minTouchTarget,
                                          height: AppDesign.minTouchTarget,
                                          child: Center(
                                            child: DirectionalBackIcon(
                                              size: 15,
                                              color: ColorManager.onPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                    : null,
                          ),
                          child,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

Widget authCard({
  required BuildContext context,
  required String title,
  required String subtitle,
  required Widget child,
}) {
  final onBrand = ColorManager.onPrimary;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Reveal(
        child: FloatingBob(
          child: Hero(
            tag: 'app-logo',
            child: Container(
              height: 72,
              width: 72,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDesign.radiusLg),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const AppLogo(size: 48),
            ),
          ),
        ),
      ),
      const SizedBox(height: AppDesign.space20),
      Reveal(
        index: 1,
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w900,
              color: onBrand,
            ),
          ),
        ),
      ),
      const SizedBox(height: AppDesign.space8),
      Reveal(
        index: 2,
        child: Text(
          subtitle,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: onBrand.withValues(alpha: .92),
          ),
        ),
      ),
      const SizedBox(height: AppDesign.space24),
      Reveal(
        index: 3,
        rise: .08,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          decoration: BoxDecoration(
            color: AppDesign.surface(context),
            borderRadius: BorderRadius.circular(AppDesign.radiusXl),
            boxShadow: AppDesign.softShadow(context, alpha: .10),
          ),
          child: child,
        ),
      ),
    ],
  );
}

Widget buttonAuth({
  required bool loading,
  required String title,

  required Function() onTap,
}) {
  return BlocBuilder<NetworkCubit, NetworkState>(
    builder: (context, network) {
      final isConnected = network.status == NetworkStatus.connected;

      return ButtonWidget(
        title:
            isConnected
                ? loading
                    ? true
                    : title
                : context.tr('connecting_wifi'),
        colorButton:
            isConnected
                ? ColorManager.primaryColor
                : AppDesign.mutedText(context),
        onTap: isConnected ? onTap : null,
      );
    },
  );
}

/// Default / focused / submitted / error themes for the 6-digit OTP input.
({PinTheme base, PinTheme focused, PinTheme submitted, PinTheme error})
appPinThemes(BuildContext context) {
  final base = PinTheme(
    width: 48,
    height: 56,
    textStyle: TextStyle(
      fontSize: 20,
      color: AppDesign.strongText(context),
      fontWeight: FontWeight.w800,
    ),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppDesign.radiusMd),
      color: AppDesign.surface(context),
      border: Border.all(color: AppDesign.borderColor(context)),
    ),
  );
  BoxDecoration withBorder(Color color, {Color? fill, double width = 1.6}) {
    return base.decoration!.copyWith(
      color: fill,
      border: Border.all(color: color, width: width),
    );
  }

  return (
    base: base,
    focused: base.copyWith(
      decoration: withBorder(
        ColorManager.primaryColor,
        fill: AppDesign.softSurface(context),
      ),
    ),
    submitted: base.copyWith(
      decoration: withBorder(AppDesign.strongText(context), width: 1.2),
    ),
    error: base.copyWith(
      decoration: withBorder(Theme.of(context).colorScheme.error),
    ),
  );
}

class AuthFooterLink extends StatelessWidget {
  final String text;
  final String actionText;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.text,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppDesign.mutedText(context),
          ),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: AppDesign.accentText(context),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(48, AppDesign.minTouchTarget),
          ),
          child: Text(
            actionText,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
