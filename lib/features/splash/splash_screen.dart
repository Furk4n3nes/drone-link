import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:drone/core/services/storage_service.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Center(
          child: Image.asset(
            'images/acilis.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          )
              .animate(
                onComplete: (controller) {
                  final storageService = ref.read(storageServiceProvider);
                  if (storageService.hasSeenOnboarding) {
                    context.go('/home');
                  } else {
                    context.go('/showcase');
                  }
                },
              )
              .then(delay: 1.seconds)
              .scale(
                duration: 4.seconds,
                begin: const Offset(1, 1),
                end: const Offset(4, 4),
                curve: Curves.easeInExpo,
              )
              .blur(
                duration: 4.seconds,
                begin: const Offset(0, 0),
                end: const Offset(40, 40),
                curve: Curves.easeInExpo,
              )
              .fadeOut(
                duration: 2.seconds,
                delay: 2.seconds,
                curve: Curves.easeOut,
              ),
        ),
      ),
    );
  }
}
