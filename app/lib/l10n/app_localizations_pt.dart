// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Verla';

  @override
  String get landingKicker => 'Edição diária, a partir das fontes escolhidas';

  @override
  String get landingHeadline => 'Notícias escolhidas, numa edição por dia.';

  @override
  String get landingSub =>
      'Feeds RSS e Atom de confiança, tópicos seguidos e a Verla coleta, deduplica e monta a edição — com favoritos, leitura offline e resumo por e-mail.';

  @override
  String get landingStart => 'Começar edição';

  @override
  String get landingHaveAccount => 'Já tem conta';

  @override
  String get landingRule1Title => 'Fontes validadas';

  @override
  String get landingRule1Body =>
      'O endereço do feed é conferido de verdade antes de salvar. Fonte morta não entra na edição.';

  @override
  String get landingRule2Title => 'Uma matéria, uma vez';

  @override
  String get landingRule2Body =>
      'A mesma manchete de duas fontes aparece uma vez na edição. Tempo gasto lendo, não pulando repetição.';

  @override
  String get landingRule3Title => 'O que importa, guardado';

  @override
  String get landingRule3Body =>
      'Favoritos, leitura offline e resumo que só usa o texto coletado, sempre com o link da fonte.';

  @override
  String get landingPlans => 'Plano';

  @override
  String get planFree => 'Grátis';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 fontes, edição diária, favoritos e leitura offline.';

  @override
  String get planProBody =>
      '100 fontes, resumos com link da fonte, resumo por e-mail e coleta prioritária.';

  @override
  String get perMonth => '/mês';

  @override
  String get authLoginTitle => 'Abrir edição';

  @override
  String get authRegisterTitle => 'Criar conta';

  @override
  String get authForgotTitle => 'Recuperar senha';

  @override
  String get authResetTitle => 'Definir nova senha';

  @override
  String get name => 'Nome';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get currentPassword => 'Senha atual';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Criar conta';

  @override
  String get forgot => 'Recuperar senha';

  @override
  String get sendReset => 'Enviar link de recuperação';

  @override
  String get resetDone => 'Senha definida. Entrar agora.';

  @override
  String get forgotSent =>
      'Se o e-mail tiver conta, o link de recuperação está a caminho.';

  @override
  String get back => 'Voltar';

  @override
  String get navEdition => 'Edição';

  @override
  String get navSources => 'Fontes';

  @override
  String get navSaved => 'Salvos';

  @override
  String get navTopics => 'Tópicos';

  @override
  String get navAccount => 'Conta';

  @override
  String get editionTitle => 'Edição do dia';

  @override
  String get editionLead => 'Manchete';

  @override
  String unreadCount(int count) {
    return '$count não lidas';
  }

  @override
  String sourcesCount(int count) {
    return '$count fontes';
  }

  @override
  String get collectNow => 'Coletar agora';

  @override
  String get collecting => 'Coletando fontes…';

  @override
  String collectedNew(int count) {
    return '$count matérias novas na edição';
  }

  @override
  String get editionEmptyTitle => 'Edição vazia';

  @override
  String get editionEmptyBody =>
      'Cadastrar a primeira fonte para a Verla coletar a primeira edição.';

  @override
  String get addSource => 'Adicionar fonte';

  @override
  String get offlineBanner => 'Sem conexão — mostrando a edição salva';

  @override
  String get read => 'Lida';

  @override
  String get unread => 'Não lida';

  @override
  String get favorite => 'Favoritar';

  @override
  String get unfavorite => 'Remover favorito';

  @override
  String get saveOffline => 'Salvar offline';

  @override
  String get savedOffline => 'Salva offline';

  @override
  String get openOriginal => 'Ler na fonte';

  @override
  String get summarize => 'Resumir';

  @override
  String get summaryTitle => 'Resumo';

  @override
  String summarySource(String source) {
    return 'Resumo do texto coletado de $source';
  }

  @override
  String get summaryUnavailable =>
      'Os resumos ainda não estão configurados neste servidor. A matéria completa continua disponível na fonte.';

  @override
  String get markRead => 'Marcar como lida';

  @override
  String get markUnread => 'Marcar como não lida';

  @override
  String get sourcesTitle => 'Fontes';

  @override
  String get sourcesSub =>
      'Os feeds escolhidos alimentam a edição, com validação antes de salvar.';

  @override
  String get feedUrl => 'Endereço do feed (RSS ou Atom)';

  @override
  String get sourceName => 'Nome da fonte';

  @override
  String get sourceTopic => 'Tópico';

  @override
  String get validate => 'Validar feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed conferido: $count matérias, a última é “$title”.';
  }

  @override
  String get feedInvalid =>
      'Não foi possível ler este feed. Conferir o endereço e tentar de novo.';

  @override
  String get saveSource => 'Salvar fonte';

  @override
  String get suggested => 'Fontes para adicionar num toque';

  @override
  String get sourcesEmptyTitle => 'Nenhuma fonte ainda';

  @override
  String get sourcesEmptyBody =>
      'Adicionar a primeira fonte para a Verla coletar a primeira edição.';

  @override
  String get addSelected => 'Adicionar selecionadas';

  @override
  String get newTopic => 'Novo tópico';

  @override
  String get chooseTopic => 'Escolher tópico';

  @override
  String get moreActions => 'Mais ações';

  @override
  String get lastCollect => 'Última coleta';

  @override
  String get neverCollected => 'Ainda não coletada';

  @override
  String articlesInSource(int count) {
    return '$count matérias';
  }

  @override
  String get editSource => 'Editar';

  @override
  String get deleteSource => 'Remover fonte';

  @override
  String get deleteSourceConfirm =>
      'Esta fonte e as matérias dela saem da edição.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get logo => 'Logo da fonte';

  @override
  String get changePhoto => 'Trocar foto';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get savedTitle => 'Salvos';

  @override
  String get savedFavorites => 'Favoritos';

  @override
  String get savedOfflineTab => 'Leitura offline';

  @override
  String get savedEmpty =>
      'Nada aqui ainda. Favoritar uma matéria ou salvar para offline.';

  @override
  String get topicsTitle => 'Tópicos seguidos';

  @override
  String get topicsSub => 'A manchete vem primeiro dos tópicos seguidos.';

  @override
  String get following => 'Seguindo';

  @override
  String get follow => 'Seguir';

  @override
  String get topicsEmpty => 'Tópicos aparecem quando as fontes têm tópicos.';

  @override
  String get accountTitle => 'Conta';

  @override
  String get profile => 'Perfil';

  @override
  String get avatar => 'Foto';

  @override
  String get language => 'Idioma';

  @override
  String get save => 'Salvar';

  @override
  String get saved => 'Salvo.';

  @override
  String get digestTitle => 'Resumo por e-mail';

  @override
  String get digestBody =>
      'Matérias não lidas por e-mail na hora escolhida (UTC).';

  @override
  String get digestOn => 'Enviar resumo';

  @override
  String get digestHour => 'Nesta hora';

  @override
  String get digestSendNow => 'Enviar resumo agora';

  @override
  String digestSent(int count) {
    return 'Resumo a caminho com $count matérias.';
  }

  @override
  String get smtpUnavailable =>
      'O e-mail ainda não está configurado neste servidor, então o resumo não pode ser enviado.';

  @override
  String get changePassword => 'Trocar senha';

  @override
  String get passwordChanged => 'Senha trocada.';

  @override
  String get signOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountConfirm =>
      'Conta, fontes e matérias salvas são excluídas. Não dá para desfazer.';

  @override
  String get billingTitle => 'Plano e pagamentos';

  @override
  String get currentPlan => 'Plano atual';

  @override
  String get payWith => 'Forma de pagamento';

  @override
  String get installments => 'Parcelas';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Pagar uma parte agora';

  @override
  String get amountNow => 'Valor a pagar agora (R\$)';

  @override
  String get checkout => 'Começar pagamento';

  @override
  String get openCheckout => 'Abrir checkout';

  @override
  String get pixCopy => 'Pix copia e cola';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado.';

  @override
  String get providerUnavailable =>
      'Este meio de pagamento ainda não está configurado neste servidor. Escolher outro.';

  @override
  String get paymentsHistory => 'Pagamentos';

  @override
  String get paymentPending => 'Pendente';

  @override
  String get paymentPartial => 'Pago em parte';

  @override
  String get paymentPaid => 'Pago';

  @override
  String get remaining => 'Restante';

  @override
  String get payRemainder => 'Pagar o resto com Pix';

  @override
  String get noPayments => 'Ainda não há pagamentos.';

  @override
  String get searchStories => 'Buscar nas matérias';

  @override
  String get errorGeneric => 'Algo falhou. Tentar de novo.';

  @override
  String get errorCredentials => 'E-mail ou senha não confere.';

  @override
  String get errorEmailInUse =>
      'Este e-mail já tem conta. Entrar em vez de cadastrar.';

  @override
  String get errorShortPassword =>
      'A senha precisa de pelo menos 8 caracteres.';

  @override
  String get errorInvalidData => 'Conferir os campos e tentar de novo.';

  @override
  String get loading => 'Carregando…';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get editionNumber => 'Edição';

  @override
  String byAuthor(String author) {
    return 'por $author';
  }

  @override
  String get verlaConfirm => 'Confirmar';

  @override
  String get undo => 'Desfazer';

  @override
  String get markAllRead => 'Marcar tudo como lido';

  @override
  String get markedAllRead => 'Matérias marcadas como lidas';

  @override
  String get scopeSubtitle => 'Rio filtrado: pasta, tópico ou fonte';

  @override
  String get closeReading => 'Fechar leitura';

  @override
  String get navSearch => 'Busca';

  @override
  String get searchTitle => 'Buscar matérias';

  @override
  String get searchSub =>
      'Busca em todas as matérias coletadas, com filtros de tópico, fonte e não lidas.';

  @override
  String get filterUnread => 'Não lidas';

  @override
  String get filterTopic => 'Tópico';

  @override
  String get filterSource => 'Fonte';

  @override
  String get filterAll => 'Todas';

  @override
  String searchResults(int count) {
    return '$count resultados';
  }

  @override
  String get searchEmpty => 'Nenhuma matéria combina com essa busca.';

  @override
  String get expandColumn => 'Abrir coluna de fontes';

  @override
  String get collapseColumn => 'Recolher coluna de fontes';

  @override
  String get folders => 'Pastas';

  @override
  String get newFolder => 'Nova pasta';

  @override
  String get foldersEmpty =>
      'Nenhuma pasta ainda. Agrupe fontes relacionadas numa pasta.';

  @override
  String get foldersTreeEmpty => 'Nenhuma pasta ainda';

  @override
  String get folderName => 'Nome da pasta';

  @override
  String get folder => 'Pasta';

  @override
  String get noFolder => 'Sem pasta';

  @override
  String get saveFolder => 'Salvar pasta';

  @override
  String get renameFolder => 'Renomear pasta';

  @override
  String get deleteFolder => 'Excluir pasta';

  @override
  String get folderDeleted => 'Pasta excluída. As fontes continuam no leitor.';

  @override
  String deleteFolderConfirm(String name) {
    return 'Excluir a pasta $name? As fontes dentro dela continuam coletando e ficam no leitor.';
  }

  @override
  String get delete => 'Excluir';

  @override
  String sourcesInFolder(int count) {
    return '$count fontes';
  }

  @override
  String get moveToFolder => 'Mover para pasta';

  @override
  String get mySources => 'Minhas fontes';

  @override
  String get topicsFollowed => 'Tópicos seguidos';

  @override
  String get topicsFollowedEmpty =>
      'Siga um tópico na tela de fontes para subi-lo na edição.';

  @override
  String get sourcesTreeEmpty =>
      'Nenhuma fonte ainda. Adicione uma para começar a edição.';

  @override
  String get sourceDeleted =>
      'Fonte removida. As matérias das outras fontes continuam.';

  @override
  String get opmlExport => 'Exportar OPML';

  @override
  String get opmlImport => 'Importar OPML';

  @override
  String opmlExported(String filename) {
    return 'OPML salvo como $filename';
  }

  @override
  String opmlImported(int imported, int duplicated) {
    return 'OPML importado: $imported fontes, $duplicated já existiam.';
  }

  @override
  String get opmlPasteTitle => 'Colar o OPML';

  @override
  String get opmlPasteBody =>
      'Cole o conteúdo do arquivo OPML para importar os feeds listados nele.';

  @override
  String get reportTitle => 'Relatório de leitura';

  @override
  String get reportUnavailable =>
      'O relatório de leitura aparece depois da primeira coleta.';

  @override
  String get reportRead => 'Lidas';

  @override
  String get reportUnread => 'Não lidas';

  @override
  String get reportFavorites => 'Favoritas';

  @override
  String get reportOffline => 'Offline';

  @override
  String get reportLast7 => 'Últimos 7 dias';

  @override
  String get reportCollected => 'Coletadas';

  @override
  String get reportReadLabel => 'Lidas';

  @override
  String get exportData => 'Exportar dados';

  @override
  String exportDone(String filename) {
    return 'Dados exportados como $filename';
  }

  @override
  String get landingLimitNote =>
      'Resumo e digest por e-mail dependem de chaves de ambiente; sem elas, a função avisa — nunca finge.';

  @override
  String get landingHowTitle => 'Como funciona';

  @override
  String get landingStep1Title => 'Escolher fontes e pastas';

  @override
  String get landingStep1Body =>
      'O endereço do feed é conferido de verdade antes de salvar. Pastas agrupam fontes relacionadas; tópicos sobem matérias na edição.';

  @override
  String get landingStep2Title => 'Coleta com deduplicação';

  @override
  String get landingStep2Body =>
      'A mesma manchete vinda de duas fontes aparece uma vez, por URL canônica e título normalizado.';

  @override
  String get landingStep3Title => 'Leitura limpa, favoritos, offline';

  @override
  String get landingStep3Body =>
      'O texto coletado abre sem a bagunça da página da fonte; favoritos e leitura offline ficam salvos no aparelho também.';

  @override
  String get landingStep4Title => 'Digest na hora escolhida';

  @override
  String get landingStep4Body =>
      'As matérias não lidas do dia vão por e-mail na hora escolhida na conta.';

  @override
  String get landingProofKicker => 'Prova viva da interface';

  @override
  String get proofReset => 'Recomeçar a prova';

  @override
  String get proofTopicsTitle => 'Escolha os tópicos e a edição se monta';

  @override
  String get proofTopicsBody =>
      'A prova usa matérias de exemplo rotuladas para mostrar o fluxo real: tópicos, deduplicação, leitura e digest.';

  @override
  String get proofTopicsLabel => 'Tópicos de exemplo';

  @override
  String get proofTopicCity => 'Cidade';

  @override
  String get proofTopicWorld => 'Mundo';

  @override
  String get proofTopicTech => 'Tecnologia';

  @override
  String get proofAssemble => 'Montar edição';

  @override
  String get proofAssembleNote =>
      'A mesma regra do leitor real: o que entra uma vez, não repete.';

  @override
  String get proofEditionLabel => 'Edição do dia';

  @override
  String get proofEditionTitle =>
      'Edição deduplicada, do mais novo para o mais antigo';

  @override
  String get proofDuplicateNote =>
      'Manchete igual por duas fontes — aparece uma vez.';

  @override
  String get proofEditionNote =>
      'Toque numa matéria para abrir a leitura limpa.';

  @override
  String get proofStory1Title =>
      'Cúpula fecha acordo do clima após noite de negociação';

  @override
  String get proofStory1Source => 'Fio do Mundo';

  @override
  String get proofStory2Title =>
      'Feira do centro abre no sábado com produtores da região';

  @override
  String get proofStory2Source => 'Jornal da Cidade';

  @override
  String get proofStory3Title =>
      'Biblioteca pública amplia horário e abre sala de leitura';

  @override
  String get proofStory3Source => 'Jornal da Cidade';

  @override
  String get proofStory4Title =>
      'Leitores de feed voltam a crescer com a fadiga das redes';

  @override
  String get proofStory4Source => 'Circuito';

  @override
  String get proofReadingKicker => 'Leitura limpa';

  @override
  String get proofReadingBody =>
      'O texto coletado abre na leitura limpa, sem a página cheia da fonte. O resumo opcional usa só este texto e sempre devolve o link do original.';

  @override
  String get proofFavorite => 'Favoritar';

  @override
  String get proofOffline => 'Salvar offline';

  @override
  String get proofBackEdition => 'Voltar à edição';

  @override
  String get proofDigestNext => 'Marcar o digest';

  @override
  String get proofDigestTitle => 'Digest por e-mail';

  @override
  String get proofDigestHeading => 'Escolher a hora do digest';

  @override
  String get proofDigestBody =>
      'Na hora escolhida, as matérias não lidas do dia vão por e-mail, com a fonte de cada uma.';

  @override
  String proofDigestSent(String hour) {
    return 'Digest marcado para as $hour:00. Nessa hora, as não lidas do dia vão para o e-mail.';
  }

  @override
  String get proofBackReading => 'Voltar à leitura';

  @override
  String get landingFaq => 'Perguntas';

  @override
  String get faq1Q => 'O resumo inventa alguma coisa?';

  @override
  String get faq1A =>
      'Não. O resumo só sai com uma chave OpenRouter configurada, e usa só o texto coletado. Sem a chave, o botão avisa com clareza.';

  @override
  String get faq2Q => 'As fontes podem vir de outro leitor?';

  @override
  String get faq2A =>
      'Sim. As fontes importam de OPML e exportam de volta para OPML, com cada feed conferido na importação.';

  @override
  String get faq3Q => 'Quanto custa o Pro?';

  @override
  String get faq3A =>
      'R\$ 19,90 por mês, com Pix, Mercado Pago ou Stripe, em 1 a 12 parcelas. Uma parte pode ser paga agora e o resto depois; o plano só liga quando está totalmente pago.';

  @override
  String get faq4Q => 'Onde a leitura acontece?';

  @override
  String get faq4A =>
      'No Android, na web e no iOS. A edição fica em cache para leitura offline, e todo o estado da conta (fontes, pastas, favoritos, lidas) sincroniza ao entrar.';

  @override
  String get landingFooterNote =>
      'O conteúdo das notícias é das fontes; a Verla guarda o que os feeds publicam e sempre linka o original. Domínios e provedores de pagamento são configurados por ambiente no deploy.';

  @override
  String get planNote =>
      'Os provedores de pagamento são configurados por ambiente no deploy; provedor sem chave falha com erro claro.';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appName => 'Verla';

  @override
  String get landingKicker => 'Edição diária, a partir das fontes escolhidas';

  @override
  String get landingHeadline => 'Notícias escolhidas, numa edição por dia.';

  @override
  String get landingSub =>
      'Feeds RSS e Atom de confiança, tópicos seguidos e a Verla coleta, deduplica e monta a edição — com favoritos, leitura offline e resumo por e-mail.';

  @override
  String get landingStart => 'Começar edição';

  @override
  String get landingHaveAccount => 'Já tem conta';

  @override
  String get landingRule1Title => 'Fontes validadas';

  @override
  String get landingRule1Body =>
      'O endereço do feed é conferido de verdade antes de salvar. Fonte morta não entra na edição.';

  @override
  String get landingRule2Title => 'Uma matéria, uma vez';

  @override
  String get landingRule2Body =>
      'A mesma manchete de duas fontes aparece uma vez na edição. Tempo gasto lendo, não pulando repetição.';

  @override
  String get landingRule3Title => 'O que importa, guardado';

  @override
  String get landingRule3Body =>
      'Favoritos, leitura offline e resumo que só usa o texto coletado, sempre com o link da fonte.';

  @override
  String get landingPlans => 'Plano';

  @override
  String get planFree => 'Grátis';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 fontes, edição diária, favoritos e leitura offline.';

  @override
  String get planProBody =>
      '100 fontes, resumos com link da fonte, resumo por e-mail e coleta prioritária.';

  @override
  String get perMonth => '/mês';

  @override
  String get authLoginTitle => 'Abrir edição';

  @override
  String get authRegisterTitle => 'Criar conta';

  @override
  String get authForgotTitle => 'Recuperar senha';

  @override
  String get authResetTitle => 'Definir nova senha';

  @override
  String get name => 'Nome';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get currentPassword => 'Senha atual';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Criar conta';

  @override
  String get forgot => 'Recuperar senha';

  @override
  String get sendReset => 'Enviar link de recuperação';

  @override
  String get resetDone => 'Senha definida. Entrar agora.';

  @override
  String get forgotSent =>
      'Se o e-mail tiver conta, o link de recuperação está a caminho.';

  @override
  String get back => 'Voltar';

  @override
  String get navEdition => 'Edição';

  @override
  String get navSources => 'Fontes';

  @override
  String get navSaved => 'Salvos';

  @override
  String get navTopics => 'Tópicos';

  @override
  String get navAccount => 'Conta';

  @override
  String get editionTitle => 'Edição do dia';

  @override
  String get editionLead => 'Manchete';

  @override
  String unreadCount(int count) {
    return '$count não lidas';
  }

  @override
  String sourcesCount(int count) {
    return '$count fontes';
  }

  @override
  String get collectNow => 'Coletar agora';

  @override
  String get collecting => 'Coletando fontes…';

  @override
  String collectedNew(int count) {
    return '$count matérias novas na edição';
  }

  @override
  String get editionEmptyTitle => 'Edição vazia';

  @override
  String get editionEmptyBody =>
      'Cadastrar a primeira fonte para a Verla coletar a primeira edição.';

  @override
  String get addSource => 'Adicionar fonte';

  @override
  String get offlineBanner => 'Sem conexão — mostrando a edição salva';

  @override
  String get read => 'Lida';

  @override
  String get unread => 'Não lida';

  @override
  String get favorite => 'Favoritar';

  @override
  String get unfavorite => 'Remover favorito';

  @override
  String get saveOffline => 'Salvar offline';

  @override
  String get savedOffline => 'Salva offline';

  @override
  String get openOriginal => 'Ler na fonte';

  @override
  String get summarize => 'Resumir';

  @override
  String get summaryTitle => 'Resumo';

  @override
  String summarySource(String source) {
    return 'Resumo do texto coletado de $source';
  }

  @override
  String get summaryUnavailable =>
      'Os resumos ainda não estão configurados neste servidor. A matéria completa continua disponível na fonte.';

  @override
  String get markRead => 'Marcar como lida';

  @override
  String get markUnread => 'Marcar como não lida';

  @override
  String get sourcesTitle => 'Fontes';

  @override
  String get sourcesSub =>
      'Os feeds escolhidos alimentam a edição, com validação antes de salvar.';

  @override
  String get feedUrl => 'Endereço do feed (RSS ou Atom)';

  @override
  String get sourceName => 'Nome da fonte';

  @override
  String get sourceTopic => 'Tópico';

  @override
  String get validate => 'Validar feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed conferido: $count matérias, a última é “$title”.';
  }

  @override
  String get feedInvalid =>
      'Não foi possível ler este feed. Conferir o endereço e tentar de novo.';

  @override
  String get saveSource => 'Salvar fonte';

  @override
  String get suggested => 'Fontes para adicionar num toque';

  @override
  String get sourcesEmptyTitle => 'Nenhuma fonte ainda';

  @override
  String get sourcesEmptyBody =>
      'Adicionar a primeira fonte para a Verla coletar a primeira edição.';

  @override
  String get addSelected => 'Adicionar selecionadas';

  @override
  String get newTopic => 'Novo tópico';

  @override
  String get chooseTopic => 'Escolher tópico';

  @override
  String get moreActions => 'Mais ações';

  @override
  String get lastCollect => 'Última coleta';

  @override
  String get neverCollected => 'Ainda não coletada';

  @override
  String articlesInSource(int count) {
    return '$count matérias';
  }

  @override
  String get editSource => 'Editar';

  @override
  String get deleteSource => 'Remover fonte';

  @override
  String get deleteSourceConfirm =>
      'Esta fonte e as matérias dela saem da edição.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get logo => 'Logo da fonte';

  @override
  String get changePhoto => 'Trocar foto';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get savedTitle => 'Salvos';

  @override
  String get savedFavorites => 'Favoritos';

  @override
  String get savedOfflineTab => 'Leitura offline';

  @override
  String get savedEmpty =>
      'Nada aqui ainda. Favoritar uma matéria ou salvar para offline.';

  @override
  String get topicsTitle => 'Tópicos seguidos';

  @override
  String get topicsSub => 'A manchete vem primeiro dos tópicos seguidos.';

  @override
  String get following => 'Seguindo';

  @override
  String get follow => 'Seguir';

  @override
  String get topicsEmpty => 'Tópicos aparecem quando as fontes têm tópicos.';

  @override
  String get accountTitle => 'Conta';

  @override
  String get profile => 'Perfil';

  @override
  String get avatar => 'Foto';

  @override
  String get language => 'Idioma';

  @override
  String get save => 'Salvar';

  @override
  String get saved => 'Salvo.';

  @override
  String get digestTitle => 'Resumo por e-mail';

  @override
  String get digestBody =>
      'Matérias não lidas por e-mail na hora escolhida (UTC).';

  @override
  String get digestOn => 'Enviar resumo';

  @override
  String get digestHour => 'Nesta hora';

  @override
  String get digestSendNow => 'Enviar resumo agora';

  @override
  String digestSent(int count) {
    return 'Resumo a caminho com $count matérias.';
  }

  @override
  String get smtpUnavailable =>
      'O e-mail ainda não está configurado neste servidor, então o resumo não pode ser enviado.';

  @override
  String get changePassword => 'Trocar senha';

  @override
  String get passwordChanged => 'Senha trocada.';

  @override
  String get signOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountConfirm =>
      'Conta, fontes e matérias salvas são excluídas. Não dá para desfazer.';

  @override
  String get billingTitle => 'Plano e pagamentos';

  @override
  String get currentPlan => 'Plano atual';

  @override
  String get payWith => 'Forma de pagamento';

  @override
  String get installments => 'Parcelas';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Pagar uma parte agora';

  @override
  String get amountNow => 'Valor a pagar agora (R\$)';

  @override
  String get checkout => 'Começar pagamento';

  @override
  String get openCheckout => 'Abrir checkout';

  @override
  String get pixCopy => 'Pix copia e cola';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado.';

  @override
  String get providerUnavailable =>
      'Este meio de pagamento ainda não está configurado neste servidor. Escolher outro.';

  @override
  String get paymentsHistory => 'Pagamentos';

  @override
  String get paymentPending => 'Pendente';

  @override
  String get paymentPartial => 'Pago em parte';

  @override
  String get paymentPaid => 'Pago';

  @override
  String get remaining => 'Restante';

  @override
  String get payRemainder => 'Pagar o resto com Pix';

  @override
  String get noPayments => 'Ainda não há pagamentos.';

  @override
  String get searchStories => 'Buscar nas matérias';

  @override
  String get errorGeneric => 'Algo falhou. Tentar de novo.';

  @override
  String get errorCredentials => 'E-mail ou senha não confere.';

  @override
  String get errorEmailInUse =>
      'Este e-mail já tem conta. Entrar em vez de cadastrar.';

  @override
  String get errorShortPassword =>
      'A senha precisa de pelo menos 8 caracteres.';

  @override
  String get errorInvalidData => 'Conferir os campos e tentar de novo.';

  @override
  String get loading => 'Carregando…';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get editionNumber => 'Edição';

  @override
  String byAuthor(String author) {
    return 'por $author';
  }

  @override
  String get verlaConfirm => 'Confirmar';

  @override
  String get undo => 'Desfazer';

  @override
  String get markAllRead => 'Marcar tudo como lido';

  @override
  String get markedAllRead => 'Matérias marcadas como lidas';

  @override
  String get scopeSubtitle => 'Rio filtrado: pasta, tópico ou fonte';

  @override
  String get closeReading => 'Fechar leitura';

  @override
  String get navSearch => 'Busca';

  @override
  String get searchTitle => 'Buscar matérias';

  @override
  String get searchSub =>
      'Busca em todas as matérias coletadas, com filtros de tópico, fonte e não lidas.';

  @override
  String get filterUnread => 'Não lidas';

  @override
  String get filterTopic => 'Tópico';

  @override
  String get filterSource => 'Fonte';

  @override
  String get filterAll => 'Todas';

  @override
  String searchResults(int count) {
    return '$count resultados';
  }

  @override
  String get searchEmpty => 'Nenhuma matéria combina com essa busca.';

  @override
  String get expandColumn => 'Abrir coluna de fontes';

  @override
  String get collapseColumn => 'Recolher coluna de fontes';

  @override
  String get folders => 'Pastas';

  @override
  String get newFolder => 'Nova pasta';

  @override
  String get foldersEmpty =>
      'Nenhuma pasta ainda. Agrupe fontes relacionadas numa pasta.';

  @override
  String get foldersTreeEmpty => 'Nenhuma pasta ainda';

  @override
  String get folderName => 'Nome da pasta';

  @override
  String get folder => 'Pasta';

  @override
  String get noFolder => 'Sem pasta';

  @override
  String get saveFolder => 'Salvar pasta';

  @override
  String get renameFolder => 'Renomear pasta';

  @override
  String get deleteFolder => 'Excluir pasta';

  @override
  String get folderDeleted => 'Pasta excluída. As fontes continuam no leitor.';

  @override
  String deleteFolderConfirm(String name) {
    return 'Excluir a pasta $name? As fontes dentro dela continuam coletando e ficam no leitor.';
  }

  @override
  String get delete => 'Excluir';

  @override
  String sourcesInFolder(int count) {
    return '$count fontes';
  }

  @override
  String get moveToFolder => 'Mover para pasta';

  @override
  String get mySources => 'Minhas fontes';

  @override
  String get topicsFollowed => 'Tópicos seguidos';

  @override
  String get topicsFollowedEmpty =>
      'Siga um tópico na tela de fontes para subi-lo na edição.';

  @override
  String get sourcesTreeEmpty =>
      'Nenhuma fonte ainda. Adicione uma para começar a edição.';

  @override
  String get sourceDeleted =>
      'Fonte removida. As matérias das outras fontes continuam.';

  @override
  String get opmlExport => 'Exportar OPML';

  @override
  String get opmlImport => 'Importar OPML';

  @override
  String opmlExported(String filename) {
    return 'OPML salvo como $filename';
  }

  @override
  String opmlImported(int imported, int duplicated) {
    return 'OPML importado: $imported fontes, $duplicated já existiam.';
  }

  @override
  String get opmlPasteTitle => 'Colar o OPML';

  @override
  String get opmlPasteBody =>
      'Cole o conteúdo do arquivo OPML para importar os feeds listados nele.';

  @override
  String get reportTitle => 'Relatório de leitura';

  @override
  String get reportUnavailable =>
      'O relatório de leitura aparece depois da primeira coleta.';

  @override
  String get reportRead => 'Lidas';

  @override
  String get reportUnread => 'Não lidas';

  @override
  String get reportFavorites => 'Favoritas';

  @override
  String get reportOffline => 'Offline';

  @override
  String get reportLast7 => 'Últimos 7 dias';

  @override
  String get reportCollected => 'Coletadas';

  @override
  String get reportReadLabel => 'Lidas';

  @override
  String get exportData => 'Exportar dados';

  @override
  String exportDone(String filename) {
    return 'Dados exportados como $filename';
  }

  @override
  String get landingLimitNote =>
      'Resumo e digest por e-mail dependem de chaves de ambiente; sem elas, a função avisa — nunca finge.';

  @override
  String get landingHowTitle => 'Como funciona';

  @override
  String get landingStep1Title => 'Escolher fontes e pastas';

  @override
  String get landingStep1Body =>
      'O endereço do feed é conferido de verdade antes de salvar. Pastas agrupam fontes relacionadas; tópicos sobem matérias na edição.';

  @override
  String get landingStep2Title => 'Coleta com deduplicação';

  @override
  String get landingStep2Body =>
      'A mesma manchete vinda de duas fontes aparece uma vez, por URL canônica e título normalizado.';

  @override
  String get landingStep3Title => 'Leitura limpa, favoritos, offline';

  @override
  String get landingStep3Body =>
      'O texto coletado abre sem a bagunça da página da fonte; favoritos e leitura offline ficam salvos no aparelho também.';

  @override
  String get landingStep4Title => 'Digest na hora escolhida';

  @override
  String get landingStep4Body =>
      'As matérias não lidas do dia vão por e-mail na hora escolhida na conta.';

  @override
  String get landingProofKicker => 'Prova viva da interface';

  @override
  String get proofReset => 'Recomeçar a prova';

  @override
  String get proofTopicsTitle => 'Escolha os tópicos e a edição se monta';

  @override
  String get proofTopicsBody =>
      'A prova usa matérias de exemplo rotuladas para mostrar o fluxo real: tópicos, deduplicação, leitura e digest.';

  @override
  String get proofTopicsLabel => 'Tópicos de exemplo';

  @override
  String get proofTopicCity => 'Cidade';

  @override
  String get proofTopicWorld => 'Mundo';

  @override
  String get proofTopicTech => 'Tecnologia';

  @override
  String get proofAssemble => 'Montar edição';

  @override
  String get proofAssembleNote =>
      'A mesma regra do leitor real: o que entra uma vez, não repete.';

  @override
  String get proofEditionLabel => 'Edição do dia';

  @override
  String get proofEditionTitle =>
      'Edição deduplicada, do mais novo para o mais antigo';

  @override
  String get proofDuplicateNote =>
      'Manchete igual por duas fontes — aparece uma vez.';

  @override
  String get proofEditionNote =>
      'Toque numa matéria para abrir a leitura limpa.';

  @override
  String get proofStory1Title =>
      'Cúpula fecha acordo do clima após noite de negociação';

  @override
  String get proofStory1Source => 'Fio do Mundo';

  @override
  String get proofStory2Title =>
      'Feira do centro abre no sábado com produtores da região';

  @override
  String get proofStory2Source => 'Jornal da Cidade';

  @override
  String get proofStory3Title =>
      'Biblioteca pública amplia horário e abre sala de leitura';

  @override
  String get proofStory3Source => 'Jornal da Cidade';

  @override
  String get proofStory4Title =>
      'Leitores de feed voltam a crescer com a fadiga das redes';

  @override
  String get proofStory4Source => 'Circuito';

  @override
  String get proofReadingKicker => 'Leitura limpa';

  @override
  String get proofReadingBody =>
      'O texto coletado abre na leitura limpa, sem a página cheia da fonte. O resumo opcional usa só este texto e sempre devolve o link do original.';

  @override
  String get proofFavorite => 'Favoritar';

  @override
  String get proofOffline => 'Salvar offline';

  @override
  String get proofBackEdition => 'Voltar à edição';

  @override
  String get proofDigestNext => 'Marcar o digest';

  @override
  String get proofDigestTitle => 'Digest por e-mail';

  @override
  String get proofDigestHeading => 'Escolher a hora do digest';

  @override
  String get proofDigestBody =>
      'Na hora escolhida, as matérias não lidas do dia vão por e-mail, com a fonte de cada uma.';

  @override
  String proofDigestSent(String hour) {
    return 'Digest marcado para as $hour:00. Nessa hora, as não lidas do dia vão para o e-mail.';
  }

  @override
  String get proofBackReading => 'Voltar à leitura';

  @override
  String get landingFaq => 'Perguntas';

  @override
  String get faq1Q => 'O resumo inventa alguma coisa?';

  @override
  String get faq1A =>
      'Não. O resumo só sai com uma chave OpenRouter configurada, e usa só o texto coletado. Sem a chave, o botão avisa com clareza.';

  @override
  String get faq2Q => 'As fontes podem vir de outro leitor?';

  @override
  String get faq2A =>
      'Sim. As fontes importam de OPML e exportam de volta para OPML, com cada feed conferido na importação.';

  @override
  String get faq3Q => 'Quanto custa o Pro?';

  @override
  String get faq3A =>
      'R\$ 19,90 por mês, com Pix, Mercado Pago ou Stripe, em 1 a 12 parcelas. Uma parte pode ser paga agora e o resto depois; o plano só liga quando está totalmente pago.';

  @override
  String get faq4Q => 'Onde a leitura acontece?';

  @override
  String get faq4A =>
      'No Android, na web e no iOS. A edição fica em cache para leitura offline, e todo o estado da conta (fontes, pastas, favoritos, lidas) sincroniza ao entrar.';

  @override
  String get landingFooterNote =>
      'O conteúdo das notícias é das fontes; a Verla guarda o que os feeds publicam e sempre linka o original. Domínios e provedores de pagamento são configurados por ambiente no deploy.';

  @override
  String get planNote =>
      'Os provedores de pagamento são configurados por ambiente no deploy; provedor sem chave falha com erro claro.';
}
