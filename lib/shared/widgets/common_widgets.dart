import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';

class EmblemLogo extends StatelessWidget {
  const EmblemLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      BrandConfig.logoAssetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: BrandConfig.partyNameEn,
    );
  }
}

class InstitutionalCard extends StatelessWidget {
  const InstitutionalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor = AppColors.borderLight,
    this.backgroundColor = AppColors.background,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (onTap == null) return card;
    return GsapScaleTap(onTap: onTap, scaleDown: 0.985, child: card);
  }
}

class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppStrings.t(
      context,
      'प्रदर्शन डेटा (UI/UX Preview)',
      'Demonstration Data (UI/UX Preview)',
    );
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.primarySoft,
  });

  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: AppColors.accent,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final controller = AppLocaleScope.of(context);

    return GsapScaleTap(
      onTap: () => _showLanguageSheet(context, controller),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: onDark
              ? Colors.white.withValues(alpha: 0.18)
              : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: onDark
                ? Colors.white.withValues(alpha: 0.35)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.translate_rounded,
              size: 16,
              color: onDark ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 4),
            Text(
              controller.isHindi ? 'हिं' : 'EN',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: onDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showLanguageSheet(BuildContext context, LocaleController controller) {
  AppLanguage selected = controller.language;
  showGsapDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.t(ctx, 'भाषा चुनें', 'Change Language'),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<AppLanguage>(
                initialValue: selected,
                items: const [
                  DropdownMenuItem(
                    value: AppLanguage.en,
                    child: Text('English'),
                  ),
                  DropdownMenuItem(
                    value: AppLanguage.hi,
                    child: Text('हिन्दी (Hindi)'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setModalState(() => selected = val);
                },
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  controller.setLanguage(selected);
                  Navigator.of(ctx).pop();
                },
                child: Text(AppStrings.t(ctx, 'सबमिट करें', 'SUBMIT')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class InstitutionalAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const InstitutionalAppBar({
    super.key,
    required this.title,
    this.showLanguageToggle = true,
    this.actions,
  });

  final String title;
  final bool showLanguageToggle;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 3);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          title,
          key: ValueKey(title),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [
        ...?actions,
        if (showLanguageToggle)
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageTogglePill(onDark: true)),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: Container(height: 3, color: AppColors.accent),
      ),
    );
  }
}

Future<void> showDemoSuccessModal({
  required BuildContext context,
  required String title,
  required String message,
  String? primaryButtonLabel,
  VoidCallback? onContinue,
}) {
  return showGsapDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GsapAnimatedCheckmark(size: 60),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onContinue?.call();
                },
                child: Text(
                  primaryButtonLabel ?? AppStrings.t(ctx, 'आगे बढ़ें', 'Continue'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

