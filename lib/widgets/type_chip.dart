import 'package:flutter/material.dart';
import '../data/type_chart.dart';

class TypeChip extends StatelessWidget {
  final String type;
  const TypeChip(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: kTypeColors[type] ?? Colors.grey,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        typeLabel(type),
        style: TextStyle(
          color: kTypeFgOnBg[type] ?? Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class TypesRow extends StatelessWidget {
  final List<String> types;
  const TypesRow(this.types, {super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(children: types.map((t) => TypeChip(t)).toList());
  }
}

Color winPctColor(double pct) {
  if (pct >= 60) return AppColors.good;
  if (pct >= 40) return AppColors.warn;
  return AppColors.bad;
}

class WinBadge extends StatelessWidget {
  final double pct;
  const WinBadge(this.pct, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = winPctColor(pct);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 90,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (pct / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          "${pct.toStringAsFixed(0)}% est. win",
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ],
    );
  }
}
