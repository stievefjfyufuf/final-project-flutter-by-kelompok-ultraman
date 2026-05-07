import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class NoitemPage extends StatelessWidget {
  const NoitemPage({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Column(
          children: [
            SizedBox(
              height: 150,
            )
          ],
        ),
        Lottie.asset('assets/image/emojiNoitem.json', height: 20),
        const SizedBox(
          width: 5,
        ),
        Text(
          title,
          style: const TextStyle(color: Colors.grey),
        )
      ],
    );
  }
}
