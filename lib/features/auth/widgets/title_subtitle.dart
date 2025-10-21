import 'package:flutter/material.dart';

Widget sectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 6),
    child: Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );
}

Widget sectionSubtitle(String subtitle) {
  return Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Text(
      subtitle,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}

Widget sectionBody(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 10.0),
  child: Text(text, style: TextStyle(fontSize: 14, height: 1.5)),
);

Widget bulletPoint(String text) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 2.0),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('• ', style: TextStyle(fontSize: 14)),
      Expanded(child: Text(text, style: TextStyle(fontSize: 14, height: 1.4))),
    ],
  ),
);
