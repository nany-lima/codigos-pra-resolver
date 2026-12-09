import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'pontuacao_provider.dart';

/// Tela que LÊ os dados guardados no Provider.
class TelaPontuacao extends StatelessWidget {
  const TelaPontuacao({super.key});

  @override
  Widget build(BuildContext context) {
    // watch = a tela se reconstrói sempre que o Provider notificar mudanças
    final pontuacao = context.watch<PontuacaoProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFDB4E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFE9DE1),
        title: Text('Minha Pontuação', style: GoogleFonts.chewy()),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Zerar pontuação',
            icon: const Icon(Icons.delete_outline),
            // read = só dispara uma ação, não precisa reconstruir
            onPressed: () => context.read<PontuacaoProvider>().zerar(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _caixa('Acertos', pontuacao.acertos, Colors.green),
                const SizedBox(width: 8),
                _caixa('Erros', pontuacao.erros, Colors.red),
                const SizedBox(width: 8),
                _caixa('Total', pontuacao.total, const Color(0xFFFD59C8)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Aproveitamento: ${(pontuacao.aproveitamento * 100).toStringAsFixed(0)}%',
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: pontuacao.aproveitamento,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              color: Colors.green,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: pontuacao.historico.isEmpty
                  ? Center(
                child: Text(
                  'Você ainda não respondeu nenhuma questão.',
                  style: GoogleFonts.poppins(),
                ),
              )
                  : ListView.builder(
                itemCount: pontuacao.historico.length,
                itemBuilder: (context, i) {
                  final r = pontuacao.historico[i];
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        r.acertou ? Icons.check_circle : Icons.cancel,
                        color: r.acertou ? Colors.green : Colors.red,
                      ),
                      title: Text(r.pergunta,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(r.materia),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caixa(String titulo, int valor, Color cor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text('$valor',
                style: GoogleFonts.chewy(fontSize: 32, color: Colors.white)),
            Text(titulo, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}