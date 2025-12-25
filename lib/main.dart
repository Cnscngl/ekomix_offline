import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/product_repository.dart';
import 'viewmodels/home_vm.dart';
import 'views/home_page.dart';

void main() {
  runApp(const EkoMixApp());
}

class EkoMixApp extends StatelessWidget {
  const EkoMixApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ProductRepository();

    return ChangeNotifierProvider(
      create: (_) => HomeVM(repo)..init(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'EkoMix',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.green,
        ),
        home: const HomePage(),
      ),
    );
  }
}
