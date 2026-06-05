import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Header arrondi en bas avec dégradé vert — utilisé dans tous les onglets.
class AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? badge;
  final List<Widget>? actions;
  final Widget? bottom;

  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    this.actions,
    this.bottom,
  });

  static const _kRadius = Radius.circular(28);

  static const _kGradient = LinearGradient(
    begin: Alignment.topLeft,
    end:   Alignment.bottomRight,
    colors: [Color(0xFF43A047), Color(0xFF1B5E20)],
  );

  static const _kShadow = BoxShadow(
    color:      Color(0x3A1B5E20),
    blurRadius: 18,
    offset:     Offset(0, 7),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient:     _kGradient,
        borderRadius: BorderRadius.only(
          bottomLeft:  _kRadius,
          bottomRight: _kRadius,
        ),
        boxShadow: [_kShadow],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 14, 16, bottom != null ? 12 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color:      AppColors.white,
                                fontSize:   22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(width: 10),
                              badge!,
                            ],
                          ],
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color:    AppColors.white.withValues(alpha: 0.75),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (actions != null)
                    Row(mainAxisSize: MainAxisSize.min, children: actions!),
                ],
              ),
              if (bottom != null) ...[
                const SizedBox(height: 12),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Badge pill blanc translucide (ex: "7 disponibles")
  static Widget pill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color:        AppColors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color:      AppColors.white,
            fontSize:   12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  /// Bouton action dans le header (icône blanche)
  static Widget iconBtn({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) =>
      IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: AppColors.white, size: 22),
        tooltip: tooltip,
        splashRadius: 22,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      );

  /// Barre de recherche blanche dans le header
  static Widget searchBar({
    required TextEditingController controller,
    required String hint,
    required VoidCallback onChanged,
  }) =>
      TextField(
        controller:  controller,
        onChanged:   (_) => onChanged(),
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText:    hint,
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon:  const Icon(Icons.search_rounded, color: AppColors.textSecondary),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textSecondary, size: 18),
                  onPressed: () {
                    controller.clear();
                    onChanged();
                  },
                )
              : null,
          filled:     true,
          fillColor:  AppColors.white,
          isDense:    true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:   BorderSide.none,
          ),
        ),
      );
}
