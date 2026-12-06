import 'package:flutter/material.dart';

import 'package:olay/pages/custom_form.dart';
import 'package:olay/pages/event_details.dart';
import 'package:olay/pages/history.dart';
import 'package:olay/pages/home.dart';
import 'package:olay/pages/login.dart';
import 'package:olay/pages/organize.dart';
import 'package:olay/pages/organize_login.dart';
import 'package:olay/pages/registration.dart';
import 'package:olay/pages/settings.dart';
import 'package:olay/pages/ticket.dart';

void main() {
  runApp(const EventApp());
}

class EventApp extends StatelessWidget {
  const EventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Events App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/event-details': (context) => const EventDetails(),
        '/registration': (context) => const Registration(),
        '/ticket': (context) => const TicketPage(),
        '/history': (context) => const HistoryPage(),
        '/settings': (context) => const SettingsPage(),
        '/organize-login': (context) => const OrgLoginPage(),
        '/organize': (context) => const Organize(),
        '/custom-form': (context) => const CustomForm(),
      },
    );
  }
}