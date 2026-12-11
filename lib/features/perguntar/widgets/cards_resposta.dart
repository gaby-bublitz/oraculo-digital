import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../../../shared/widgets/cartao.dart';
import '../../../shared/widgets/etiqueta.dart';
import '../perguntar_contract.dart';

const _estiloRotulo = TextStyle(
  fontSize: 10,
  color: AppColors.textoSuave,
  letterSpacing: 0.3,
);
const _estiloTitulo = TextStyle(fontSize: 22, fontWeight: FontWeight.w500);
const _estiloExplicacao = TextStyle(
  fontSize: 13,
  color: AppColors.textoSuave,
  height: 1.5,
);
const _estiloNota = TextStyle(fontSize: 11, color: AppColors.textoSuave);

final _estiloBotaoPrimario = FilledButton.styleFrom(
  minimumSize: const Size(0, 40),
  padding: const EdgeInsets.symmetric(horizontal: 16),
);
final _estiloBotaoSecundario = OutlinedButton.styleFrom(
  minimumSize: const Size(0, 40),
  padding: const EdgeInsets.symmetric(horizontal: 16),
);

/// "VOCÊ PERGUNTOU" + a pergunta.
class CardPergunta extends StatelessWidget {
  const CardPergunta({super.key, required this.pergunta});

  final String pergunta;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('VOCÊ PERGUNTOU', style: _estiloRotulo),
          const SizedBox(height: 12),
          Text(pergunta, style: _estiloTitulo),
        ],
      ),
    );
  }
}

/// Enquanto o Oráculo consulta as fontes.
class CardPensando extends StatelessWidget {
  const CardPensando({super.key});

  @override
  Widget build(BuildContext context) {
    return const Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Oráculo Digital',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.preto,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Consultando as fontes… a IA pode levar alguns minutos.',
                style: TextStyle(fontSize: 13, color: AppColors.textoSuave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Resposta encontrada: passos, fontes e "Esta resposta foi útil?".
class CardRespostaComFontes extends StatelessWidget {
  const CardRespostaComFontes({
    super.key,
    required this.resposta,
    required this.avaliacao,
    required this.onAvaliar,
  });

  final RespostaComFontes resposta;
  final Avaliacao? avaliacao;
  final ValueChanged<Avaliacao> onAvaliar;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Oráculo Digital',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              Etiqueta('Resposta com fontes'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            resposta.introducao,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
          for (var i = 0; i < resposta.passos.length; i++) ...[
            const SizedBox(height: 8),
            Text(
              '${i + 1}. ${resposta.passos[i]}',
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
          const SizedBox(height: 12),
          Text(resposta.nota, style: _estiloNota),
          const SizedBox(height: 16),
          _LadoALado(
            filhos: [for (final f in resposta.fontes) _CardFonte(fonte: f)],
          ),
          const SizedBox(height: 18),
          _Avaliacao(avaliacao: avaliacao, onAvaliar: onAvaliar),
          const Text('Avaliação apenas nesta sessão.', style: _estiloNota),
        ],
      ),
    );
  }
}

/// Fontes em conflito: mostra o que cada uma diz, sem escolher uma versão.
class CardRespostaDivergente extends StatelessWidget {
  const CardRespostaDivergente({
    super.key,
    required this.resposta,
    required this.revisaoSolicitada,
    required this.onSolicitarRevisao,
    required this.onOutraPergunta,
  });

  final RespostaDivergente resposta;
  final bool revisaoSolicitada;
  final VoidCallback onSolicitarRevisao;
  final VoidCallback onOutraPergunta;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Etiqueta('INFORMAÇÕES DIVERGENTES'),
          const SizedBox(height: 16),
          Text(resposta.titulo, style: _estiloTitulo),
          const SizedBox(height: 12),
          Text(resposta.explicacao, style: _estiloExplicacao),
          const SizedBox(height: 16),
          _LadoALado(
            filhos: [for (final f in resposta.fontes) _CardFonte(fonte: f)],
          ),
          const SizedBox(height: 16),
          Text(
            resposta.recomendacao,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: null,
                style: _estiloBotaoPrimario,
                child: Text(
                  revisaoSolicitada
                      ? 'Revisão solicitada ✓'
                      : 'Revisão — indisponível',
                ),
              ),
              OutlinedButton(
                onPressed: onOutraPergunta,
                style: _estiloBotaoSecundario,
                child: const Text('Fazer outra pergunta'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Nada encontrado: explica, sugere caminhos e não inventa resposta.
class CardRespostaNaoEncontrada extends StatelessWidget {
  const CardRespostaNaoEncontrada({
    super.key,
    required this.resposta,
    required this.onSugestao,
    required this.onRegistrarDuvida,
    required this.onOutraPergunta,
  });

  final RespostaNaoEncontrada resposta;
  final ValueChanged<SugestaoResposta> onSugestao;
  final VoidCallback onRegistrarDuvida;
  final VoidCallback onOutraPergunta;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Etiqueta('RESPOSTA NÃO ENCONTRADA'),
          const SizedBox(height: 16),
          Text(resposta.titulo, style: _estiloTitulo),
          const SizedBox(height: 12),
          Text(resposta.explicacao, style: _estiloExplicacao),
          const SizedBox(height: 16),
          _LadoALado(
            filhos: [
              for (final s in resposta.sugestoes)
                _CardSugestao(rotulo: s.rotulo, onTap: () => onSugestao(s)),
            ],
          ),
          const SizedBox(height: 12),
          Text(resposta.observacao, style: _estiloNota),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: onRegistrarDuvida,
                style: _estiloBotaoPrimario,
                child: const Text('Registrar esta dúvida'),
              ),
              OutlinedButton(
                onPressed: onOutraPergunta,
                style: _estiloBotaoSecundario,
                child: const Text('Fazer outra pergunta'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cards lado a lado com a mesma altura; empilha em telas estreitas.
class _LadoALado extends StatelessWidget {
  const _LadoALado({required this.filhos});

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final f in filhos) ...[f, const SizedBox(height: 10)],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < filhos.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: filhos[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CardFonte extends StatelessWidget {
  const _CardFonte({required this.fonte});

  final FonteCitada fonte;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borda),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Etiqueta(fonte.tipo.rotulo.toUpperCase()),
          const SizedBox(height: 14),
          Text(
            fonte.titulo,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Text(fonte.detalhe, style: _estiloNota),
          if (fonte.localizador != null)
            Text('Local: ${fonte.localizador}', style: _estiloNota),
          if (fonte.trecho != null) ...[
            const SizedBox(height: 14),
            Text(
              fonte.trecho!,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardSugestao extends StatelessWidget {
  const _CardSugestao({required this.rotulo, required this.onTap});

  final String rotulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fundo,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Text(
            rotulo,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

class _Avaliacao extends StatelessWidget {
  const _Avaliacao({required this.avaliacao, required this.onAvaliar});

  final Avaliacao? avaliacao;
  final ValueChanged<Avaliacao> onAvaliar;

  @override
  Widget build(BuildContext context) {
    Widget botao(String rotulo, Avaliacao valor) {
      final ativo = avaliacao == valor;
      return OutlinedButton(
        onPressed: () => onAvaliar(valor),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          backgroundColor: ativo ? AppColors.preto : Colors.white,
          foregroundColor: ativo ? Colors.white : AppColors.preto,
        ),
        child: Text(rotulo),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            avaliacao == null
                ? 'Esta resposta foi útil?'
                : 'Obrigado pelo retorno!',
            style: _estiloNota,
          ),
        ),
        botao('Sim', Avaliacao.util),
        const SizedBox(width: 8),
        botao('Não', Avaliacao.naoUtil),
      ],
    );
  }
}
