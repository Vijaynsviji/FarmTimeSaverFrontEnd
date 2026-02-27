import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ListButton extends StatelessWidget {
  final IconData listIcons;
  final String title;
  final String subtitle;

  ListButton({
    super.key,
    required this.listIcons,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white70,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Icon(listIcons, size: 35, color: const Color(0xff1e1f22)),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Open_sans',
                  fontSize: 18,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Open_sans',
                  fontSize: 12,
                ),
                softWrap: true,
                overflow: TextOverflow.visible, // Allow wrapping
              ),
            ],
          ),
        ),
      ],
    );
  }
}
