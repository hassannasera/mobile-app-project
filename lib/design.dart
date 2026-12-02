import 'package:flutter/material.dart';

class ShopStyle {
  static const ink = Color(0xFF111327);
  static const muted = Color(0xFF7C879B);
  static const accent = Color(0xFF7659ED);
  static const canvas = Color(0xFFF6F4FA);
  static const pale = Color(0xFFEDE7FF);
  static const line = Color(0xFFE7EBF3);
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(seedColor: accent, primary: accent, surface: Colors.white),
    appBarTheme: const AppBarTheme(backgroundColor: canvas, foregroundColor: ink, elevation: 0, centerTitle: false),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: accent, width: 1.6)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
      backgroundColor: ink, foregroundColor: Colors.white, minimumSize: const Size(0, 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
    )),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
  );
}

String money(dynamic amount) => '\$${(double.tryParse('$amount') ?? 0).toStringAsFixed(2)}';

class ShopImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  const ShopImage({super.key, required this.url, this.fit = BoxFit.cover});
  @override Widget build(BuildContext context) {
    if (url.trim().isEmpty) return const ColoredBox(color: ShopStyle.pale, child: Center(child: Icon(Icons.inventory_2_outlined, size: 48, color: ShopStyle.accent)));
    return Image.network(url, fit: fit, width: double.infinity, height: double.infinity,
      loadingBuilder: (context, child, progress) => progress == null ? child : const NovaShimmerBox(),
      errorBuilder: (_, __, ___) => const ColoredBox(color: ShopStyle.pale, child: Center(child: Icon(Icons.image_not_supported_outlined, size: 44, color: ShopStyle.muted))));
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  const SectionTitle(this.title, {super.key, this.trailing});
  @override Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ShopStyle.ink))),
    if (trailing != null) Text(trailing!, style: const TextStyle(color: ShopStyle.muted, fontWeight: FontWeight.w600)),
  ]);
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({super.key, required this.icon, required this.title, required this.subtitle});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(padding: const EdgeInsets.all(24), decoration: const BoxDecoration(color: ShopStyle.pale, shape: BoxShape.circle), child: Icon(icon, size: 45, color: ShopStyle.accent)),
    const SizedBox(height: 20), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ShopStyle.ink)),
    const SizedBox(height: 8), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: ShopStyle.muted, height: 1.5)),
  ])));
}


// Motion components are intentionally SDK-only: no extra packages.
class NovaEntrance extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const NovaEntrance({super.key, required this.child, this.delayMs = 0});
  @override State<NovaEntrance> createState() => _NovaEntranceState();
}
class _NovaEntranceState extends State<NovaEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override void initState() {
    super.initState();
    controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    Future.delayed(Duration(milliseconds: widget.delayMs), () { if (mounted) controller.forward(); });
  }
  @override void dispose() { controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: controller, builder: (context, child) {
    final v = Curves.easeOutCubic.transform(controller.value);
    return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 28 * (1-v)), child: child));
  }, child: widget.child);
}

class NovaGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const NovaGlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});
  @override Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26),
      border: Border.all(color: const Color(0xFFEDE7F5)),
      boxShadow: const [BoxShadow(color: Color(0x101B123C), blurRadius: 25, offset: Offset(0, 12))]),
    child: child);
}

/// Animated shimmer placeholder made with Flutter SDK only.
class NovaShimmerBox extends StatefulWidget {
  final double? height;
  final BorderRadius? radius;
  const NovaShimmerBox({super.key, this.height, this.radius});

  @override
  State<NovaShimmerBox> createState() => _NovaShimmerBoxState();
}

class _NovaShimmerBoxState extends State<NovaShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: widget.radius,
        gradient: LinearGradient(
          begin: Alignment(-1.8 + 3.6 * _controller.value, -0.4),
          end: Alignment(-0.8 + 3.6 * _controller.value, 0.4),
          colors: const [
            Color(0xFFE9E5F1),
            Color(0xFFF9F7FF),
            Color(0xFFE9E5F1),
          ],
        ),
      ),
    ),
  );
}

class NovaProductSkeleton extends StatelessWidget {
  const NovaProductSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: ShopStyle.line),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Expanded(child: NovaShimmerBox()),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NovaShimmerBox(height: 10, radius: BorderRadius.circular(8)),
          const SizedBox(height: 11),
          NovaShimmerBox(height: 16, radius: BorderRadius.circular(8)),
          const SizedBox(height: 11),
          SizedBox(width: 82, child: NovaShimmerBox(height: 18, radius: BorderRadius.circular(8))),
        ]),
      ),
    ]),
  );
}
