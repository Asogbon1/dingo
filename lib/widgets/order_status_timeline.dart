import 'package:flutter/material.dart';

class OrderStatusTimeline extends StatelessWidget {
  final String currentStatus;

  const OrderStatusTimeline({super.key, required this.currentStatus});

  bool get _isCancelled => currentStatus.toLowerCase() == 'cancelled';

  int get _currentStep {
    switch (currentStatus) {
      case 'Preparing':
        return 0;
      case 'On the Way':
      case 'Out for Delivery':
        return 1;
      case 'Delivered':
        return 2;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = ["Preparing", "On the Way", "Delivered"];

    if (_isCancelled) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A1515) : Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.red.shade900 : Colors.red.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : Colors.black12,
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cancel_outlined,
              color: isDark ? Colors.red.shade300 : Colors.red.shade700,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              "This order was cancelled",
              style: TextStyle(
                color: isDark ? Colors.red.shade300 : Colors.red.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1428) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.white24) : null,
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.black12,
            blurRadius: 10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 1. Background Inactive Line
          Positioned(
            top: 13, // Aligns through vertical center of 28px circles
            left: 30,
            right: 30,
            child: Container(
              height: 3,
              color: isDark ? Colors.white24 : Colors.grey.shade300,
            ),
          ),

          // 2. Active Progress Line
          Positioned(
            top: 13,
            left: 30,
            right: 30,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _currentStep == 0
                  ? 0.0
                  : (_currentStep == 1 ? 0.5 : 1.0),
              child: Container(
                height: 3,
                color: brandPurple,
              ),
            ),
          ),

          // 3. Circles & Text Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (index) {
              final isCompleted = index <= _currentStep;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: isCompleted
                        ? brandPurple
                        : (isDark ? const Color(0xFF251C37) : Colors.grey.shade300),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.circle,
                      size: 14,
                      color: isCompleted
                          ? Colors.white
                          : (isDark ? Colors.white24 : Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isCompleted ? FontWeight.bold : FontWeight.w500,
                      color: isCompleted
                          ? brandPurple
                          : (isDark ? Colors.white60 : Colors.black45),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}