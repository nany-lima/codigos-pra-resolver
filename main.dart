import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:projetofinal/pontuacao_provider.dart';
import 'package:projetofinal/questoes_linguagens.dart';

void main() {
  runApp(
    // O Provider fica ACIMA do MaterialApp para todas as telas enxergarem
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PontuacaoProvider()),
      ],
      child: const MaterialApp(home: Questoes()),
    ),
  );
}