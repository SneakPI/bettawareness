import 'package:flutter/material.dart';

class ScreenToggleButton extends StatefulWidget {
  final bool isChartScreen;
  final VoidCallback onToggle;
  final double? animationValue; // External animation control

  const ScreenToggleButton({
    super.key,
    required this.isChartScreen,
    required this.onToggle,
    this.animationValue,
  });

  @override
  State<ScreenToggleButton> createState() => _ScreenToggleButtonState();
}

class _ScreenToggleButtonState extends State<ScreenToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  bool _isProcessing = false; // Prevent multiple rapid taps

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(
        milliseconds: 200,
      ), // Reduced from 250ms for snappier feel
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ), // Changed to easeOut for more responsive feel
    );

    // Set initial animation state
    if (widget.isChartScreen) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(ScreenToggleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isChartScreen != widget.isChartScreen) {
      if (widget.isChartScreen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  void _handleHomeTap() {
    if (_isProcessing) return;
    _isProcessing = true;
    widget.onToggle();
    // Reset processing flag after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _isProcessing = false;
      }
    });
  }

  void _handleChartTap() {
    if (_isProcessing) return;
    _isProcessing = true;
    widget.onToggle();
    // Reset processing flag after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _isProcessing = false;
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(25),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final buttonWidth =
              (constraints.maxWidth - 4) / 2; // Account for padding

          return Stack(
            children: [
              // Animated sliding background
              AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return Positioned(
                    left: 2 + (_slideAnimation.value * buttonWidth),
                    top: 2,
                    bottom: 2,
                    width: buttonWidth,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(23),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              // Button content
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.isChartScreen && !_isProcessing
                            ? _handleHomeTap
                            : null,
                        borderRadius: BorderRadius.circular(25),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.home,
                                color: !widget.isChartScreen
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Home',
                                style: TextStyle(
                                  color: !widget.isChartScreen
                                      ? Colors.white
                                      : Colors.grey.shade600,
                                  fontWeight: !widget.isChartScreen
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: !widget.isChartScreen && !_isProcessing
                            ? _handleChartTap
                            : null,
                        borderRadius: BorderRadius.circular(25),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.analytics,
                                color: widget.isChartScreen
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Chart',
                                style: TextStyle(
                                  color: widget.isChartScreen
                                      ? Colors.white
                                      : Colors.grey.shade600,
                                  fontWeight: widget.isChartScreen
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
