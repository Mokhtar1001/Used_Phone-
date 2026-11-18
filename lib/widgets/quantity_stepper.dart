import 'package:flutter/material.dart';
import '../core/theme.dart';

/// عداد الكمية (− 2 +) للمنتجات اللي بتتباع بالكمية. بيقف عند [max] (المخزون المتاح).
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final int max;
  final ValueChanged<int> onChanged;
  final bool enabled;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.max,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final canDecrease = enabled && quantity > 1;
    final canIncrease = enabled && quantity < max;

    Widget button(IconData icon, bool active, VoidCallback onTap) => InkWell(
          customBorder: const CircleBorder(),
          onTap: active ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 18, color: active ? AppTheme.charcoal : AppTheme.lightGray),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.lightGray, width: 1.5),
        color: AppTheme.pureWhite,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove, canDecrease, () => onChanged(quantity - 1)),
          SizedBox(
            width: 30,
            child: Text('$quantity', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
          button(Icons.add, canIncrease, () => onChanged(quantity + 1)),
        ],
      ),
    );
  }
}
