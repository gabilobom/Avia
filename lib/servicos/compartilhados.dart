import 'dart:io';
import 'dart:typed_data';

import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class ItemRecebido {
  const ItemRecebido.texto(String this.texto) : nome = null, pdf = null;

  const ItemRecebido.pdf(String this.nome, Uint8List this.pdf) : texto = null;

  final String? texto;
  final String? nome;
  final Uint8List? pdf;
}

abstract interface class Compartilhados {
  Stream<ItemRecebido> receber();
}

const _tamanhoMaximo = 5 * 1024 * 1024;

class CompartilhadosDoAndroid implements Compartilhados {
  Future<ItemRecebido?> _converter(SharedMediaFile arquivo) async {
    if (arquivo.type == SharedMediaType.text ||
        arquivo.type == SharedMediaType.url) {
      return ItemRecebido.texto(arquivo.path);
    }
    final origem = File(arquivo.path);
    if (await origem.length() > _tamanhoMaximo) return null;
    final dados = await origem.readAsBytes();
    final ehPdf =
        dados.length > 4 && String.fromCharCodes(dados.take(5)) == '%PDF-';
    if (!ehPdf) return null;
    return ItemRecebido.pdf(origem.uri.pathSegments.last, dados);
  }

  @override
  Stream<ItemRecebido> receber() async* {
    final intencao = ReceiveSharingIntent.instance;
    final iniciais = await intencao.getInitialMedia();
    await intencao.reset();
    for (final arquivo in iniciais) {
      if (await _converter(arquivo) case final item?) yield item;
    }
    await for (final lote in intencao.getMediaStream()) {
      for (final arquivo in lote) {
        if (await _converter(arquivo) case final item?) yield item;
      }
    }
  }
}
