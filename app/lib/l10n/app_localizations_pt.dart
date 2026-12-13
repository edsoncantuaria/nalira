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
}
