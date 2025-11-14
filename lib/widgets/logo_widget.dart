import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class LogoWidget extends StatelessWidget {
  const LogoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [Color(0xff1271CA), Color(0xff1271CA), Color(0xff5D21DD)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: const Text(
            'Memories',
            textAlign: TextAlign.center,
            style: TextStyle(
              height: 1,
              fontSize: 55,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Color(0xff1271CA),
              Color(0xff1271CA),
              Color(0xff152C42),
              Color(0xff282828),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: const Text(
            'Recorder',
            textAlign: TextAlign.center,
            style: TextStyle(
              height: 1.2,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
