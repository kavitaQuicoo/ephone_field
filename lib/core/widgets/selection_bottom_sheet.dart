import 'package:flutter/material.dart';

class SelectionOption {
  final String id;
  final String title;
  final IconData icon;

  const SelectionOption({
    required this.id,
    required this.title,
    required this.icon,
  });
}

class SelectionBottomSheet {
  static Future<String?> show({
    required BuildContext context,
    required String title,
    required List<SelectionOption> options,
    required String selectedValue,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...options.map((option) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: ListTile(
                    leading: Icon(option.icon),
                    title: Text(option.title),
                    trailing: selectedValue == option.id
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
                    tileColor: selectedValue == option.id ? Colors.grey[100] : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () => Navigator.pop(context, option.id),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
