import 'package:flutter/material.dart';

class BottomSheetOption {
  final IconData icon;
  final String title;
  final bool isSelected;

  const BottomSheetOption({
    required this.icon,
    required this.title,
    this.isSelected = false,
  });
}

class CustomBottomSheet extends StatelessWidget {
  final String? title;
  final List<BottomSheetOption> options;
  final Function(String) onOptionSelected;

  const CustomBottomSheet({
    super.key,
    this.title,
    required this.options,
    required this.onOptionSelected,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required List<BottomSheetOption> options,
    required Function(String) onOptionSelected,
    String? title,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CustomBottomSheet(
        title: title,
        options: options,
        onOptionSelected: onOptionSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
          ],
          ...options.map((option) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: ListTile(
                  leading: Icon(option.icon),
                  title: Text(option.title),
                  trailing: option.isSelected
                      ? TweenAnimationBuilder(
                          duration: const Duration(milliseconds: 300),
                          tween: Tween<double>(begin: 0, end: 1),
                          builder: (context, double value, child) {
                            return Transform.scale(
                              scale: value,
                              child: const Icon(Icons.check_circle, color: Colors.black),
                            );
                          },
                        )
                      : null,
                  tileColor: option.isSelected ? Colors.grey[100] : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () {
                    onOptionSelected(option.title);
                    Navigator.pop(context);
                  },
                ),
              )),
        ],
      ),
    );
  }
}
