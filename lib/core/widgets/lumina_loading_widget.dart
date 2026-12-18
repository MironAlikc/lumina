import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';

class LuminaLoadingWidget extends StatefulWidget {
  const LuminaLoadingWidget({super.key});

  @override
  State<LuminaLoadingWidget> createState() => _LuminaLoadingWidgetState();
}

class _LuminaLoadingWidgetState extends State<LuminaLoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _opacity = Tween<double>(begin: 0.45, end: 0.92).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final boneColor =
        isDark ? LuminaColors.darkInputFill : LuminaColors.inputFill;

    return RepaintBoundary(
      child: FadeTransition(
        opacity: _opacity,
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          itemCount: 6,
          itemBuilder: (_, __) => _SkeletonRow(
            cardColor: cardColor,
            boneColor: boneColor,
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({
    required this.cardColor,
    required this.boneColor,
  });

  final Color cardColor;
  final Color boneColor;

  @override
  Widget build(BuildContext context) {
    final boneDecoration = BoxDecoration(
      color: boneColor,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 72,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: CircleAvatar(backgroundColor: boneColor, radius: 20),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                height: 12,
                child: DecoratedBox(decoration: boneDecoration),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 80,
                height: 10,
                child: DecoratedBox(decoration: boneDecoration),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
