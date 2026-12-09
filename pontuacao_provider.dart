import 'package:flutter/material.dart';

/// Guarda o resultado de cada resposta dada pelo aluno.
class RegistroResposta {
  final String materia;
  final String pergunta;
  final bool acertou;

  RegistroResposta({
    required this.materia,
    required this.pergunta,
    required this.acertou,
  });
}

/// Provider da pontuação.
/// - A tela de questões ESCREVE aqui (registrarResposta).
/// - A tela de pontuação LÊ daqui (acertos, erros, historico...).
class PontuacaoProvider extends ChangeNotifier {
  final List<RegistroResposta> historico = [];

  int get total => historico.length;
  int get acertos => historico.where((r) => r.acertou).length;
  int get erros => total - acertos;

  double get aproveitamento => total == 0 ? 0 : acertos / total;

  void registrarResposta({
    required String materia,
    required String pergunta,
    required bool acertou,
  }) {
    historico.insert(
      0, // mais recente primeiro
      RegistroResposta(materia: materia, pergunta: pergunta, acertou: acertou),
    );
    notifyListeners();
  }

  void zerar() {
    historico.clear();
    notifyListeners();
  }
}