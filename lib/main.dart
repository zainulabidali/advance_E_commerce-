import 'package:advance_e_commerce_app/screens/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // Firebase setup
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),   //  Login/Auth
        ChangeNotifierProvider(create: (_) => ProductProvider()),//  Products
        ChangeNotifierProvider(create: (_) => CartProvider()),   //  Cart
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'E-Commerce',
        theme: ThemeData(primarySwatch: Colors.deepPurple),
        home:
         Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.user != null) {
              return const HomeScreen(); 
            }
            return const LoginScreen(); 
          },
        ),
        routes: {
          ProductDetailsScreen.routeName: (ctx) =>
              const ProductDetailsScreen(),
              CartScreen.routeName: (ctx) => const CartScreen(),
        },
      ),
    ); 
  }
}
