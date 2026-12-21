import 'package:flutter/material.dart';
import 'package:short_url/auth/signin.dart';
import 'package:short_url/auth/signup.dart';
import 'homepage.dart';

void main(){
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/signup',
      routes: {
        '/home':(context) => Homepage(),
        '/signin':(context) => SigninPage(),
        '/signup':(context) => SignupPage()
      },
    );
  }
}