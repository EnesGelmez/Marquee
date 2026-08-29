import 'package:flutter/material.dart';
import '../../core/utils/extensions.dart';

class BottomSheetHandle extends StatelessWidget {
  const BottomSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width:  36,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color:        context.borderColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
