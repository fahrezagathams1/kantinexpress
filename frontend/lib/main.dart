import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend/providers/keranjang_provider.dart';
import 'package:frontend/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KeranjangProvider()),
      ],
      child: MaterialApp(
        title: 'KantinExpress',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE8601A),
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: HomeScreen(),
      ),
    );
  }
}