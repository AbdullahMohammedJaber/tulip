import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_icon.dart';
import 'package:tulip/core/widgets/app_logo.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:tulip/core/widgets/motion.dart';
import 'package:tulip/controller/app_settings_cubit.dart';
import 'package:tulip/controller/app_settings_state.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Brand hero header shared by the storefront screens: gradient surface with
/// drifting light orbs, brand row, optional greeting (root tabs) and an
/// optional floating search pill that overlaps the header's bottom edge.
///
/// Draws under the status bar, so host screens must not add an AppBar.
class AppBarWidget extends StatefulWidget {
  final bool search;
  final bool filter;
  final bool filterActive;
  final Function()? onTapFilter;
  final ValueChanged<String>? onSearch;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool canBack;

  const AppBarWidget({
    super.key,
    required this.search,
    this.filter = false,
    this.filterActive = false,
    this.onTapFilter,
    this.onSearch,
    this.onChanged,
    this.controller,
    this.canBack = false,
  });

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();
}

class _AppBarWidgetState extends State<AppBarWidget> {
  static const double _searchOverlap = 27;

  TextEditingController? _ownedController;
  String? _lastSubmittedQuery;
  DateTime? _lastSubmittedAt;

  TextEditingController get _effectiveController =>
      widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController = TextEditingController();
    }
  }

  @override
  void didUpdateWidget(covariant AppBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == null && widget.controller != null) {
      _ownedController?.dispose();
      _ownedController = null;
    } else if (oldWidget.controller != null && widget.controller == null) {
      _ownedController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final query = _effectiveController.text.trim();
    if (query.isEmpty) return;

    final now = DateTime.now();
    final isDuplicate =
        _lastSubmittedQuery == query &&
        _lastSubmittedAt != null &&
        now.difference(_lastSubmittedAt!) < const Duration(milliseconds: 800);
    if (isDuplicate) return;

    _lastSubmittedQuery = query;
    _lastSubmittedAt = now;
    widget.onSearch?.call(query);
  }

  @override
  Widget build(BuildContext context) {
    final onBrand = ColorManager.onPrimary;
    final showGreeting = !widget.canBack;

    final header = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppDesign.brandGradient(),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppDesign.radiusXl + 4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(child: HeroOrbs()),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppDesign.gutter,
                AppDesign.space8,
                AppDesign.gutter,
                widget.search
                    ? _searchOverlap + AppDesign.space16
                    : AppDesign.space20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (widget.canBack) ...[
                        _HeaderButton(
                          tooltip:
                              MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                          onTap: () => Navigator.maybePop(context),
                          child: DirectionalBackIcon(color: onBrand, size: 15),
                        ),
                        const SizedBox(width: AppDesign.space12),
                      ],
                      Expanded(child: _HeaderBrand(color: onBrand)),
                      const SizedBox(width: AppDesign.space8),
                      _HeaderButton(
                        tooltip: context.tr('notifications'),
                        onTap: () => ToWithFade(AppRoutes.notifications),
                        child: AppIcon(
                          AppIconName.notification,
                          color: onBrand,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: AppDesign.space8),
                      const _ThemeHeaderButton(),
                    ],
                  ),
                  if (showGreeting) ...[
                    const SizedBox(height: AppDesign.space20),
                    Reveal(
                      child: Text(
                        context.tr('welcome_to_you'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: onBrand,
                          fontSize: 27,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDesign.space4),
                    Reveal(
                      index: 1,
                      child: Text(
                        context.tr('grocery_subtitle'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: onBrand.withValues(alpha: .92),
                          fontSize: 14.5,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          if (widget.search)
            Transform.translate(
              offset: const Offset(0, -_searchOverlap),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesign.gutter,
                ),
                child: Reveal(
                  index: 2,
                  child: Row(
                    children: [
                      Expanded(child: _searchField(context)),
                      if (widget.filter) ...[
                        const SizedBox(width: AppDesign.space8),
                        _FilterButton(
                          active: widget.filterActive,
                          onTap: widget.onTapFilter,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final muted = AppDesign.mutedText(context);

    return Container(
      height: AppDesign.controlHeight,
      decoration: BoxDecoration(
        color: AppDesign.surface(context),
        borderRadius: BorderRadius.circular(AppDesign.radiusPill),
        boxShadow: AppDesign.softShadow(context, alpha: .10),
      ),
      child: TextField(
        controller: _effectiveController,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        onSubmitted: (_) => _submitSearch(),
        onChanged: (value) {
          _lastSubmittedQuery = null;
          widget.onChanged?.call(value);
        },
        style: TextStyle(
          fontSize: 15,
          color: AppDesign.strongText(context),
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: context.tr('search_products_hint'),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          prefixIcon: Semantics(
            button: true,
            label: context.tr('search_products_hint'),
            child: InkResponse(
              onTap: _submitSearch,
              radius: 22,
              child: SizedBox(
                width: 52,
                height: 52,
                child: AppIcon(
                  AppIconName.search,
                  size: 21,
                  color: AppDesign.accentText(context),
                ),
              ),
            ),
          ),
          hintStyle: TextStyle(color: muted, fontSize: 14.5),
        ),
      ),
    );
  }
}

/// Translucent white circle button on the brand header.
class _HeaderButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String? tooltip;

  const _HeaderButton({required this.child, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.white.withValues(alpha: .16),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: .22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: AppDesign.minTouchTarget,
          height: AppDesign.minTouchTarget,
          child: Center(child: child),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _FilterButton extends StatelessWidget {
  final bool active;
  final VoidCallback? onTap;

  const _FilterButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final duration = AppDesign.motion(context, AppDesign.normal);

    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: AppDesign.curve,
          width: AppDesign.controlHeight,
          height: AppDesign.controlHeight,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: active ? AppDesign.brandGradient() : null,
            color: active ? null : AppDesign.surface(context),
            boxShadow:
                active
                    ? AppDesign.brandShadow(alpha: .4)
                    : AppDesign.softShadow(context, alpha: .10),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppIcon(
                AppIconName.filter,
                size: 21,
                color:
                    active
                        ? ColorManager.onPrimary
                        : AppDesign.strongText(context),
              ),
              if (active)
                PositionedDirectional(
                  top: 12,
                  end: 12,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: ColorManager.ratingStarColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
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

class _HeaderBrand extends StatelessWidget {
  final Color color;

  const _HeaderBrand({required this.color});

  @override
  Widget build(BuildContext context) {
    final appName = AppStorage.appName ?? context.tr('app_name');

    return Row(
      children: [
        Container(
          height: AppDesign.minTouchTarget,
          width: AppDesign.minTouchTarget,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDesign.radiusSm + 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const AppLogo(size: 32),
        ),
        const SizedBox(width: AppDesign.space12),
        Flexible(
          child: Text(
            appName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeHeaderButton extends StatelessWidget {
  const _ThemeHeaderButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppSettingsCubit, AppSettingsState>(
      builder: (context, state) {
        return _HeaderButton(
          tooltip: context.tr('theme'),
          onTap:
              () => context.read<AppSettingsCubit>().toggleTheme(
                !state.isDarkMode,
              ),
          child: AnimatedSwitcher(
            duration: AppDesign.motion(context, AppDesign.slow),
            transitionBuilder:
                (child, animation) => RotationTransition(
                  turns: Tween<double>(begin: .5, end: 1).animate(
                    CurvedAnimation(parent: animation, curve: AppDesign.spring),
                  ),
                  child: ScaleTransition(scale: animation, child: child),
                ),
            child: Icon(
              state.isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              key: ValueKey(state.isDarkMode),
              color: ColorManager.onPrimary,
              size: 21,
            ),
          ),
        );
      },
    );
  }
}
