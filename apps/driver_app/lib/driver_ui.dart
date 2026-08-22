import 'package:flutter/material.dart';

abstract final class DriverPalette {
  static const ink = Color(0xFF121B2E);
  static const inkSoft = Color(0xFF34405A);
  static const primary = Color(0xFF315CF5);
  static const primaryDeep = Color(0xFF2444C5);
  static const sky = Color(0xFFEAF0FF);
  static const mint = Color(0xFF36E6B0);
  static const mintSoft = Color(0xFFE4FBF3);
  static const orange = Color(0xFFFF8A34);
  static const orangeSoft = Color(0xFFFFF1E7);
  static const danger = Color(0xFFD84747);
  static const dangerSoft = Color(0xFFFFECEC);
  static const success = Color(0xFF14845F);
  static const successSoft = Color(0xFFE6F6F0);
  static const muted = Color(0xFF717B91);
  static const canvas = Color(0xFFF3F5FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF8F9FC);
  static const border = Color(0xFFE2E6EF);
  static const navy = Color(0xFF14233D);
  static const navyLight = Color(0xFF203454);
}

abstract final class DriverRadii {
  static const small = 12.0;
  static const medium = 18.0;
  static const large = 24.0;
  static const hero = 30.0;
}

abstract final class DriverTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: DriverPalette.primary,
      onPrimary: Colors.white,
      secondary: DriverPalette.mint,
      onSecondary: DriverPalette.ink,
      error: DriverPalette.danger,
      onError: Colors.white,
      surface: DriverPalette.surface,
      onSurface: DriverPalette.ink,
      outline: DriverPalette.border,
      outlineVariant: DriverPalette.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: DriverPalette.canvas,
      fontFamily: 'Arial',
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: const TextStyle(
          color: DriverPalette.ink,
          fontSize: 34,
          height: 1.08,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.1,
        ),
        headlineLarge: const TextStyle(
          color: DriverPalette.ink,
          fontSize: 28,
          height: 1.12,
          fontWeight: FontWeight.w900,
          letterSpacing: -.8,
        ),
        headlineMedium: const TextStyle(
          color: DriverPalette.ink,
          fontSize: 24,
          height: 1.16,
          fontWeight: FontWeight.w900,
          letterSpacing: -.5,
        ),
        headlineSmall: const TextStyle(
          color: DriverPalette.ink,
          fontSize: 20,
          height: 1.2,
          fontWeight: FontWeight.w800,
          letterSpacing: -.25,
        ),
        titleLarge: const TextStyle(
          color: DriverPalette.ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: const TextStyle(
          color: DriverPalette.ink,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
        bodyLarge: const TextStyle(
          color: DriverPalette.inkSoft,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: const TextStyle(
          color: DriverPalette.inkSoft,
          fontSize: 14,
          height: 1.45,
        ),
        bodySmall: const TextStyle(
          color: DriverPalette.muted,
          fontSize: 12,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: .05,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: DriverPalette.canvas,
        foregroundColor: DriverPalette.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 72,
        titleSpacing: 20,
        titleTextStyle: TextStyle(
          color: DriverPalette.ink,
          fontSize: 21,
          fontWeight: FontWeight.w900,
          letterSpacing: -.35,
        ),
        iconTheme: IconThemeData(color: DriverPalette.ink),
      ),
      cardTheme: CardThemeData(
        color: DriverPalette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DriverRadii.large),
          side: const BorderSide(color: DriverPalette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DriverPalette.surface,
        labelStyle: const TextStyle(color: DriverPalette.muted),
        floatingLabelStyle: const TextStyle(
          color: DriverPalette.primary,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: const TextStyle(color: Color(0xFF9AA2B4)),
        prefixIconColor: DriverPalette.muted,
        suffixIconColor: DriverPalette.muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DriverRadii.medium),
          borderSide: const BorderSide(color: DriverPalette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DriverRadii.medium),
          borderSide: const BorderSide(color: DriverPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DriverRadii.medium),
          borderSide: const BorderSide(
            color: DriverPalette.primary,
            width: 1.7,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DriverRadii.medium),
          borderSide: const BorderSide(color: DriverPalette.danger),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          backgroundColor: DriverPalette.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD9DEEA),
          disabledForegroundColor: DriverPalette.muted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DriverRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          foregroundColor: DriverPalette.ink,
          backgroundColor: DriverPalette.surface,
          side: const BorderSide(color: DriverPalette.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DriverRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DriverPalette.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DriverRadii.small),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          backgroundColor: DriverPalette.surface,
          foregroundColor: DriverPalette.ink,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: DriverPalette.border),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: DriverPalette.border,
        thickness: 1,
        space: 1,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: DriverPalette.surfaceMuted,
        side: const BorderSide(color: DriverPalette.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(
          color: DriverPalette.inkSoft,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: DriverPalette.navy,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: DriverPalette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: DriverPalette.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DriverPalette.primary,
        linearTrackColor: DriverPalette.sky,
      ),
    );
  }
}

class DriverBrandMark extends StatelessWidget {
  const DriverBrandMark({this.size = 52, this.dark = false, super.key});

  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: dark ? Colors.white.withValues(alpha: .1) : DriverPalette.navy,
      borderRadius: BorderRadius.circular(size * .31),
      boxShadow:
          dark
              ? null
              : const [
                BoxShadow(
                  color: Color(0x2414233D),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.route_rounded, color: Colors.white, size: size * .48),
        Positioned(
          right: size * .15,
          top: size * .15,
          child: Container(
            width: size * .18,
            height: size * .18,
            decoration: const BoxDecoration(
              color: DriverPalette.mint,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    ),
  );
}

class DriverIconBadge extends StatelessWidget {
  const DriverIconBadge(
    this.icon, {
    this.color = DriverPalette.primary,
    this.backgroundColor = DriverPalette.sky,
    this.size = 44,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(size * .34),
    ),
    child: Icon(icon, color: color, size: size * .5),
  );
}

class DriverSurface extends StatelessWidget {
  const DriverSurface({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = DriverPalette.surface,
    this.borderColor = DriverPalette.border,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DriverRadii.large),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A14233D),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DriverRadii.large),
        child: content,
      ),
    );
  }
}

class DriverSectionHeader extends StatelessWidget {
  const DriverSectionHeader({
    required this.title,
    this.subtitle,
    this.action,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
      if (action != null) action!,
    ],
  );
}

class DriverStatusBadge extends StatelessWidget {
  const DriverStatusBadge({
    required this.label,
    required this.color,
    this.icon,
    super.key,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: .16)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
        ],
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class DriverPageIntro extends StatelessWidget {
  const DriverPageIntro({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow.toUpperCase(),
              style: const TextStyle(
                color: DriverPalette.primary,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 7),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 16), trailing!],
    ],
  );
}

class DriverLoadingView extends StatelessWidget {
  const DriverLoadingView({this.label = 'Menyiapkan data...', super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const DriverBrandMark(size: 58),
          const SizedBox(height: 22),
          const SizedBox(
            width: 34,
            child: LinearProgressIndicator(
              borderRadius: BorderRadius.all(Radius.circular(99)),
            ),
          ),
          const SizedBox(height: 14),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}

class DriverMessageState extends StatelessWidget {
  const DriverMessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: DriverSurface(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DriverIconBadge(icon, size: 56),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
