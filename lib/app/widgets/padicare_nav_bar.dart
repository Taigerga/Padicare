import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/brand.dart';
import '../theme/padicare_theme.dart';

class PadiNavDestination {
  const PadiNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Navbar bawah PadiCare: sudut atas membulat, lekukan setengah lingkaran
/// di tengah, dan tombol Scan melayang dengan jarak jelas dari navbar.
class PadiCareBottomNav extends StatelessWidget {
  const PadiCareBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const destinations = <PadiNavDestination>[
    PadiNavDestination(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Beranda',
    ),
    PadiNavDestination(
      icon: Icons.camera_alt_outlined,
      selectedIcon: Icons.camera_alt_rounded,
      label: 'Scan',
    ),
    PadiNavDestination(
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
      label: 'Katalog',
    ),
    PadiNavDestination(
      icon: Icons.schedule_outlined,
      selectedIcon: Icons.schedule_rounded,
      label: 'Riwayat',
    ),
    PadiNavDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: 'Pengaturan',
    ),
  ];

  static const double _barTop = 40;
  static const double _barHeight = 86;
  static const double _notchRadius = 47;
  static const double _scanDiameter = 68;

  @override
  Widget build(BuildContext context) {
    final palette = context.padi;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final totalHeight = _barTop + _barHeight + bottomInset;
    final scanSelected = selectedIndex == 1;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            child: CustomPaint(
              painter: _NavBarPainter(
                barTop: _barTop,
                notchRadius: _notchRadius,
                color: palette.navBar,
                borderColor: palette.navBorder,
                shadowColor: palette.navShadow,
              ),
            ),
          ),
          Positioned(
            left: 4,
            right: 4,
            top: _barTop,
            height: _barHeight,
            child: Row(
              children: [
                Expanded(child: _buildSideItem(context, 0)),
                Expanded(child: _buildSideItem(context, 2)),
                const Expanded(child: SizedBox(width: 92)),
                Expanded(child: _buildSideItem(context, 3)),
                Expanded(child: _buildSideItem(context, 4)),
              ],
            ),
          ),
          Positioned(
            top: _barTop - 36,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                button: true,
                selected: scanSelected,
                label: 'Scan daun padi',
                child: PressableScale(
                  enabled: !scanSelected,
                  pressedScale: 0.93,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(1),
                    child: SizedBox(
                      width: 104,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ScanButton(
                            selected: scanSelected,
                            diameter: _scanDiameter,
                          ),
                          const SizedBox(height: 16),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12.5,
                              height: 1.1,
                              fontWeight: scanSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: scanSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                            ),
                            child: const Text('Scan'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideItem(BuildContext context, int index) {
    final destination = destinations[index];
    final selected = selectedIndex == index;
    final scheme = Theme.of(context).colorScheme;
    final palette = context.padi;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: PressableScale(
        enabled: !selected,
        pressedScale: 0.93,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            splashColor: scheme.primary.withValues(alpha: 0.10),
            highlightColor: scheme.primary.withValues(alpha: 0.06),
            onTap: () => onSelected(index),
            child: SizedBox(
              height: _barHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: selected ? 50 : 44,
                    height: 32,
                    decoration: BoxDecoration(
                      color: selected
                          ? palette.navActivePill
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: Icon(
                        selected ? destination.selectedIcon : destination.icon,
                        key: ValueKey(selected),
                        size: 22,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          height: 1.1,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: color,
                        ),
                        child: Text(destination.label),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.selected, required this.diameter});

  final bool selected;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.padi;
    final ringColor = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0B1510)
        : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, palette.aiAccent],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: selected ? 0.42 : 0.30),
            blurRadius: selected ? 22 : 16,
            spreadRadius: selected ? 1 : 0,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4.5),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primary,
          border: Border.all(color: ringColor, width: 2.4),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.photo_camera_rounded,
          color: scheme.onPrimary,
          size: 30,
        ),
      ),
    );
  }
}

class _NavBarPainter extends CustomPainter {
  const _NavBarPainter({
    required this.barTop,
    required this.notchRadius,
    required this.color,
    required this.borderColor,
    required this.shadowColor,
  });

  final double barTop;
  final double notchRadius;
  final Color color;
  final Color borderColor;
  final Color shadowColor;

  Path _buildPath(Size size) {
    const topRadius = 28.0;
    final cx = size.width / 2;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, barTop + topRadius)
      ..quadraticBezierTo(0, barTop, topRadius, barTop)
      ..lineTo(cx - notchRadius, barTop)
      ..arcTo(
        Rect.fromCircle(center: Offset(cx, barTop), radius: notchRadius),
        math.pi,
        -math.pi,
        false,
      )
      ..lineTo(size.width - topRadius, barTop)
      ..quadraticBezierTo(size.width, barTop, size.width, barTop + topRadius)
      ..lineTo(size.width, size.height)
      ..close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPath(size);

    // Bayangan lembut di atas & sekitar bar.
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(
      path,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();

    // Isi bar dengan gradien vertikal sangat halus.
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(color, Colors.white, 0.04) ?? color, color],
      ).createShader(Rect.fromLTWH(0, barTop, size.width, size.height));
    canvas.drawPath(path, fill);

    // Garis tepi tipis agar bar tetap terbaca di tema terang & gelap.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = borderColor,
    );

    // Kilau tipis di sepanjang tepi atas (kecuali area lekukan).
    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.35);
    final cx = size.width / 2;
    canvas.drawLine(
      Offset(26, barTop + 1),
      Offset(cx - notchRadius - 6, barTop + 1),
      highlight,
    );
    canvas.drawLine(
      Offset(cx + notchRadius + 6, barTop + 1),
      Offset(size.width - 26, barTop + 1),
      highlight,
    );
  }

  @override
  bool shouldRepaint(covariant _NavBarPainter oldDelegate) {
    return oldDelegate.barTop != barTop ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
