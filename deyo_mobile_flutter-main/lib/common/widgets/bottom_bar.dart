import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  late final List<Widget> _cachedIcons;
  final List<String> _iconPaths = [
    'assets/icons/home.svg',
    'assets/icons/Levels.svg',
    'assets/icons/Profile_fill.svg',
    'assets/icons/Setting.svg',
  ];
  final List<String> _titles = ['Home', 'Ranks', 'Profile', 'Settings'];

  @override
  void initState() {
    super.initState();
    // Cache SVG icons during initialization
    _cachedIcons = _iconPaths
        .map((path) => SvgPicture.asset(
              path,
              color: Colors.white,
              width: 30,
              height: 30,
              cacheColorFilter: true,
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), 
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(56, 143, 249, 0.5),
                    Color.fromRGBO(123, 204, 255, 0.5),
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_iconPaths.length, (index) {
                  final isSelected = widget.currentIndex == index;
                  return _BottomBarItem(
                    isSelected: isSelected,
                    icon: _cachedIcons[index],
                    label: _titles[index],
                    onTap: () => widget.onTap(index),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  final bool isSelected;
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _BottomBarItem({
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    const Color(0xFF1981FF).withOpacity(0.5),
                    const Color(0xFF003DB8).withOpacity(0.5),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: animation,
              child: child,
            ),
          ),
          child: isSelected
              ? Row(
                  key: ValueKey('selected_$label'),
                  children: [
                    AnimatedScale(
                      scale: 1.1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: icon,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : AnimatedScale(
                  scale: 0.95,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  child: icon,
                ),
        ),
      ),
    );
  }
}
