import 'package:flutter/material.dart';

import 'data/app_store.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_scope.dart';

void main() {
  runApp(WisaalApp(store: AppStore()));
}

class WisaalApp extends StatelessWidget {
  const WisaalApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: MaterialApp(
        title: 'Wisaal',
        debugShowCheckedModeBanner: false,
        theme: buildWisaalTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
