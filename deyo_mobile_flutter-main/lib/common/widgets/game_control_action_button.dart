import 'package:flutter/material.dart';

class GameControlActionButton extends StatefulWidget {
  final Widget icon;
  final VoidCallback onPressed;
  final double size;
  final double iconSize;
  final List<Color>? gradientColors;
  final Color? borderColor;

  const GameControlActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 60,
    this.iconSize = 25,
    this.gradientColors,
    this.borderColor,
  });

  @override
  State<GameControlActionButton> createState() => _GradientSvgIconButtonState();
}

class _GradientSvgIconButtonState extends State<GameControlActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, 0),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.only(bottom: _isPressed ? 1.0 : 6.0),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: widget.gradientColors ?? const [Color(0xFF01B1F8), Color(0xFF013FE6)],
            ),
            borderRadius: BorderRadius.circular(6),
            // boxShadow: [
            //   BoxShadow(
            //     color: const Color(0xFF011544),
            //     offset: _isPressed ? Offset(0, 3) : Offset(0, 10),
            //     blurRadius: 0,
            //   ),
            // ],
          ),
          child: Stack(
            children: [
              // Border gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        width: 2,
                        color: widget.borderColor ?? const Color.fromARGB(82, 91, 151, 255),
                      ),

                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.2967, 0.6417, 0.9567],
                      colors: [
                        Color.fromRGBO(255, 255, 255, 0.1),
                        Color.fromRGBO(255, 255, 255, 0.0),
                        Color.fromRGBO(255, 255, 255, 0.0),
                        Color.fromRGBO(255, 255, 255, 0.2),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: SizedBox(
                  width: widget.iconSize,
                  height: widget.iconSize,
                  child: IconTheme(
                    data: IconThemeData(
                      size: widget.iconSize,
                      shadows: const [
                        Shadow(
                          blurRadius: 2,
                          color: Colors.black,
                          offset: Offset(1, 1),
                        ),
                      ],
                    ),
                    child: widget.icon,
                  ),
                ),
              ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
