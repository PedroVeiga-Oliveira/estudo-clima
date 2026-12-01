import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/auth_view.dart';
import 'features/notas/repository/notas_repository.dart';
import 'features/notas/service/clima_service.dart';
import 'features/notas/service/midia_service.dart';
import 'features/notas/view/notas_page.dart';
import 'features/notas/viewmodel/notas_viewmodel.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  runApp(EstudoClimaApp(prefs: prefs));
}

class EstudoClimaApp extends StatelessWidget {
  final SharedPreferences prefs;

  const EstudoClimaApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EstudoClima',
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user == null) {
            return const AuthView();
          }

          final midiaService = MidiaService();
          final repo = NotasRepository(
            firestore: FirebaseFirestore.instance,
            prefs: prefs,
          );
          final vm = NotasViewModel(
            repository: repo,
            climaService: ClimaService(),
            midiaService: midiaService,
          );

          return NotasPage(
            uid: user.uid,
            viewModel: vm,
            midiaService: midiaService,
            onLogout: () async {
              await vm.prepararLogout(user.uid);
              await FirebaseAuth.instance.signOut();
            },
          );
        },
      ),
    );
  }
}
