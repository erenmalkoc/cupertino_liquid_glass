// Side by side comparison: flutter run -t lib/refraction_demo.dart
import 'package:cupertino_liquid_glass/cupertino_liquid_glass.dart';
// cupertino_ui would raise the minimum Flutter to 3.47.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';

void main() => runApp(
  const CupertinoApp(debugShowCheckedModeBanner: false, home: _Demo()),
);

class _Demo extends StatelessWidget {
  const _Demo();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView.builder(
          itemCount: 40,
          itemBuilder: (context, i) => Container(
            height: 56,
            color: HSVColor.fromAHSV(1, (i * 47) % 360, .65, .95).toColor(),
            alignment: Alignment.center,
            child: Text(
              'LIQUID GLASS  $i  |||||||||||||||',
              style: const TextStyle(
                fontSize: 22,
                color: CupertinoColors.black,
              ),
            ),
          ),
        ),
        const Positioned(
          left: 24,
          right: 24,
          top: 120,
          child: _Sample(refraction: 0, label: 'refraction: 0'),
        ),
        const Positioned(
          left: 24,
          right: 24,
          top: 330,
          child: _Sample(refraction: 1, label: 'refraction: 1'),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: CupertinoLiquidGlassBottomBar(
            refraction: 1,
            // The default theme's heavy blur and tint hide the bend.
            theme: LiquidGlassThemeData(blurSigma: 1, tintOpacity: 0.12),
            height: 64,
            items: [
              LiquidGlassBottomBarItem(
                icon: CupertinoIcons.house,
                label: 'Home',
              ),
              LiquidGlassBottomBarItem(
                icon: CupertinoIcons.search,
                label: 'Search',
              ),
            ],
          ),
        ),
        const Positioned(
          left: 130,
          top: 560,
          child: _Sample(refraction: 1, label: 'circle', size: 140),
        ),
      ],
    );
  }
}

class _Sample extends StatelessWidget {
  const _Sample({required this.refraction, required this.label, this.size});

  final double refraction;
  final String label;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CupertinoLiquidGlass(
        refraction: refraction,
        blurSigma: 1,
        tintOpacity: 0.12,
        width: size,
        height: size ?? 140,
        borderRadius: BorderRadius.circular(size == null ? 36 : size! / 2),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.black,
            ),
          ),
        ),
      ),
    );
  }
}
