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
  String get landingKicker => 'Minha edição, das minhas fontes';

  @override
  String get landingHeadline =>
      'Eu leio as notícias que eu escolhi, numa edição por dia.';

  @override
  String get landingSub =>
      'Eu cadastro os feeds RSS e Atom em que confio, sigo meus tópicos e a Verla coleta, deduplica e monta minha edição — com favoritos, leitura offline e resumo por e-mail.';

  @override
  String get landingStart => 'Eu começo minha edição';

  @override
  String get landingHaveAccount => 'Já tenho conta';

  @override
  String get landingRule1Title => 'Minhas fontes, validadas';

  @override
  String get landingRule1Body =>
      'Eu colo o endereço do feed e a Verla confere de verdade antes de eu salvar. Fonte morta não entra na minha edição.';

  @override
  String get landingRule2Title => 'Uma matéria, uma vez';

  @override
  String get landingRule2Body =>
      'A mesma manchete de duas fontes aparece uma vez na minha edição. Eu gasto meu tempo lendo, não pulando repetição.';

  @override
  String get landingRule3Title => 'Eu guardo o que importa';

  @override
  String get landingRule3Body =>
      'Eu favorito, salvo para ler offline e peço um resumo que só usa o texto coletado, sempre com o link da fonte.';

  @override
  String get landingPlans => 'Meu plano';

  @override
  String get planFree => 'Grátis';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 fontes, minha edição diária, favoritos e leitura offline.';

  @override
  String get planProBody =>
      '100 fontes, resumos com link da fonte, resumo por e-mail e coleta prioritária.';

  @override
  String get perMonth => '/mês';

  @override
  String get authLoginTitle => 'Eu abro minha edição';

  @override
  String get authRegisterTitle => 'Eu crio minha conta';

  @override
  String get authForgotTitle => 'Eu recupero minha senha';

  @override
  String get authResetTitle => 'Eu defino uma nova senha';

  @override
  String get name => 'Meu nome';

  @override
  String get email => 'Meu e-mail';

  @override
  String get password => 'Minha senha';

  @override
  String get newPassword => 'Minha nova senha';

  @override
  String get currentPassword => 'Minha senha atual';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Criar minha conta';

  @override
  String get forgot => 'Esqueci minha senha';

  @override
  String get sendReset => 'Enviar meu link de recuperação';

  @override
  String get resetDone => 'Minha senha está definida. Eu entro agora.';

  @override
  String get forgotSent =>
      'Se meu e-mail tiver conta, meu link de recuperação está a caminho.';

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
  String get editionTitle => 'Minha edição do dia';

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
  String get collecting => 'Coletando minhas fontes…';

  @override
  String collectedNew(int count) {
    return '$count matérias novas na minha edição';
  }

  @override
  String get editionEmptyTitle => 'Minha edição está vazia';

  @override
  String get editionEmptyBody =>
      'Eu cadastro minha primeira fonte e a Verla coleta minha primeira edição.';

  @override
  String get addSource => 'Adicionar fonte';

  @override
  String get offlineBanner => 'Estou offline — mostrando minha edição salva';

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
  String get summarize => 'Resumir para mim';

  @override
  String get summaryTitle => 'Meu resumo';

  @override
  String summarySource(String source) {
    return 'Resumo do texto coletado de $source';
  }

  @override
  String get summaryUnavailable =>
      'Os resumos ainda não estão configurados neste servidor. Eu ainda leio a matéria completa na fonte.';

  @override
  String get markRead => 'Marcar como lida';

  @override
  String get markUnread => 'Marcar como não lida';

  @override
  String get sourcesTitle => 'Minhas fontes';

  @override
  String get sourcesSub =>
      'Os feeds que eu escolhi alimentam minha edição. Eu valido antes de salvar.';

  @override
  String get feedUrl => 'Endereço do feed (RSS ou Atom)';

  @override
  String get sourceName => 'Nome da fonte';

  @override
  String get sourceTopic => 'Tópico';

  @override
  String get validate => 'Validar meu feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed conferido: $count matérias, a última é “$title”.';
  }

  @override
  String get feedInvalid =>
      'Não consegui ler este feed. Eu confiro o endereço e tento de novo.';

  @override
  String get saveSource => 'Salvar minha fonte';

  @override
  String get suggested => 'Fontes que eu adiciono num toque';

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
      'Eu removo esta fonte e as matérias dela da minha edição.';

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
  String get savedTitle => 'O que eu salvei';

  @override
  String get savedFavorites => 'Meus favoritos';

  @override
  String get savedOfflineTab => 'Minha leitura offline';

  @override
  String get savedEmpty =>
      'Nada aqui ainda. Eu favorito uma matéria ou salvo para offline.';

  @override
  String get topicsTitle => 'Tópicos que eu sigo';

  @override
  String get topicsSub =>
      'Minha manchete vem primeiro dos tópicos que eu sigo.';

  @override
  String get following => 'Seguindo';

  @override
  String get follow => 'Seguir';

  @override
  String get topicsEmpty =>
      'Meus tópicos aparecem quando minhas fontes têm tópicos.';

  @override
  String get accountTitle => 'Minha conta';

  @override
  String get profile => 'Meu perfil';

  @override
  String get avatar => 'Minha foto';

  @override
  String get language => 'Meu idioma';

  @override
  String get save => 'Salvar';

  @override
  String get saved => 'Salvo.';

  @override
  String get digestTitle => 'Meu resumo por e-mail';

  @override
  String get digestBody =>
      'Eu recebo minhas matérias não lidas por e-mail na hora que eu escolher (UTC).';

  @override
  String get digestOn => 'Enviar meu resumo';

  @override
  String get digestHour => 'Nesta hora';

  @override
  String get digestSendNow => 'Enviar meu resumo agora';

  @override
  String digestSent(int count) {
    return 'Meu resumo está a caminho com $count matérias.';
  }

  @override
  String get smtpUnavailable =>
      'O e-mail ainda não está configurado neste servidor, então meu resumo não pode ser enviado.';

  @override
  String get changePassword => 'Trocar minha senha';

  @override
  String get passwordChanged => 'Minha senha foi trocada.';

  @override
  String get signOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir minha conta';

  @override
  String get deleteAccountConfirm =>
      'Eu excluo minha conta, minhas fontes e minhas matérias salvas. Não dá para desfazer.';

  @override
  String get billingTitle => 'Meu plano e pagamentos';

  @override
  String get currentPlan => 'Meu plano atual';

  @override
  String get payWith => 'Eu pago com';

  @override
  String get installments => 'Parcelas';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Eu pago uma parte agora';

  @override
  String get amountNow => 'Valor que eu pago agora (R\$)';

  @override
  String get checkout => 'Começar meu pagamento';

  @override
  String get openCheckout => 'Abrir meu checkout';

  @override
  String get pixCopy => 'Meu Pix copia e cola';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado.';

  @override
  String get providerUnavailable =>
      'Este meio de pagamento ainda não está configurado neste servidor. Eu escolho outro.';

  @override
  String get paymentsHistory => 'Meus pagamentos';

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
  String get noPayments => 'Ainda não tenho pagamentos.';

  @override
  String get searchStories => 'Buscar nas minhas matérias';

  @override
  String get errorGeneric => 'Algo falhou. Eu tento de novo.';

  @override
  String get errorCredentials => 'Meu e-mail ou minha senha não confere.';

  @override
  String get errorEmailInUse =>
      'Este e-mail já tem conta. Eu entro em vez de cadastrar.';

  @override
  String get errorShortPassword =>
      'Minha senha precisa de pelo menos 8 caracteres.';

  @override
  String get errorInvalidData => 'Eu confiro os campos e tento de novo.';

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
  String get landingKicker => 'Minha edição, das minhas fontes';

  @override
  String get landingHeadline =>
      'Eu leio as notícias que eu escolhi, numa edição por dia.';

  @override
  String get landingSub =>
      'Eu cadastro os feeds RSS e Atom em que confio, sigo meus tópicos e a Verla coleta, deduplica e monta minha edição — com favoritos, leitura offline e resumo por e-mail.';

  @override
  String get landingStart => 'Eu começo minha edição';

  @override
  String get landingHaveAccount => 'Já tenho conta';

  @override
  String get landingRule1Title => 'Minhas fontes, validadas';

  @override
  String get landingRule1Body =>
      'Eu colo o endereço do feed e a Verla confere de verdade antes de eu salvar. Fonte morta não entra na minha edição.';

  @override
  String get landingRule2Title => 'Uma matéria, uma vez';

  @override
  String get landingRule2Body =>
      'A mesma manchete de duas fontes aparece uma vez na minha edição. Eu gasto meu tempo lendo, não pulando repetição.';

  @override
  String get landingRule3Title => 'Eu guardo o que importa';

  @override
  String get landingRule3Body =>
      'Eu favorito, salvo para ler offline e peço um resumo que só usa o texto coletado, sempre com o link da fonte.';

  @override
  String get landingPlans => 'Meu plano';

  @override
  String get planFree => 'Grátis';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 fontes, minha edição diária, favoritos e leitura offline.';

  @override
  String get planProBody =>
      '100 fontes, resumos com link da fonte, resumo por e-mail e coleta prioritária.';

  @override
  String get perMonth => '/mês';

  @override
  String get authLoginTitle => 'Eu abro minha edição';

  @override
  String get authRegisterTitle => 'Eu crio minha conta';

  @override
  String get authForgotTitle => 'Eu recupero minha senha';

  @override
  String get authResetTitle => 'Eu defino uma nova senha';

  @override
  String get name => 'Meu nome';

  @override
  String get email => 'Meu e-mail';

  @override
  String get password => 'Minha senha';

  @override
  String get newPassword => 'Minha nova senha';

  @override
  String get currentPassword => 'Minha senha atual';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Criar minha conta';

  @override
  String get forgot => 'Esqueci minha senha';

  @override
  String get sendReset => 'Enviar meu link de recuperação';

  @override
  String get resetDone => 'Minha senha está definida. Eu entro agora.';

  @override
  String get forgotSent =>
      'Se meu e-mail tiver conta, meu link de recuperação está a caminho.';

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
  String get editionTitle => 'Minha edição do dia';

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
  String get collecting => 'Coletando minhas fontes…';

  @override
  String collectedNew(int count) {
    return '$count matérias novas na minha edição';
  }

  @override
  String get editionEmptyTitle => 'Minha edição está vazia';

  @override
  String get editionEmptyBody =>
      'Eu cadastro minha primeira fonte e a Verla coleta minha primeira edição.';

  @override
  String get addSource => 'Adicionar fonte';

  @override
  String get offlineBanner => 'Estou offline — mostrando minha edição salva';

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
  String get summarize => 'Resumir para mim';

  @override
  String get summaryTitle => 'Meu resumo';

  @override
  String summarySource(String source) {
    return 'Resumo do texto coletado de $source';
  }

  @override
  String get summaryUnavailable =>
      'Os resumos ainda não estão configurados neste servidor. Eu ainda leio a matéria completa na fonte.';

  @override
  String get markRead => 'Marcar como lida';

  @override
  String get markUnread => 'Marcar como não lida';

  @override
  String get sourcesTitle => 'Minhas fontes';

  @override
  String get sourcesSub =>
      'Os feeds que eu escolhi alimentam minha edição. Eu valido antes de salvar.';

  @override
  String get feedUrl => 'Endereço do feed (RSS ou Atom)';

  @override
  String get sourceName => 'Nome da fonte';

  @override
  String get sourceTopic => 'Tópico';

  @override
  String get validate => 'Validar meu feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed conferido: $count matérias, a última é “$title”.';
  }

  @override
  String get feedInvalid =>
      'Não consegui ler este feed. Eu confiro o endereço e tento de novo.';

  @override
  String get saveSource => 'Salvar minha fonte';

  @override
  String get suggested => 'Fontes que eu adiciono num toque';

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
      'Eu removo esta fonte e as matérias dela da minha edição.';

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
  String get savedTitle => 'O que eu salvei';

  @override
  String get savedFavorites => 'Meus favoritos';

  @override
  String get savedOfflineTab => 'Minha leitura offline';

  @override
  String get savedEmpty =>
      'Nada aqui ainda. Eu favorito uma matéria ou salvo para offline.';

  @override
  String get topicsTitle => 'Tópicos que eu sigo';

  @override
  String get topicsSub =>
      'Minha manchete vem primeiro dos tópicos que eu sigo.';

  @override
  String get following => 'Seguindo';

  @override
  String get follow => 'Seguir';

  @override
  String get topicsEmpty =>
      'Meus tópicos aparecem quando minhas fontes têm tópicos.';

  @override
  String get accountTitle => 'Minha conta';

  @override
  String get profile => 'Meu perfil';

  @override
  String get avatar => 'Minha foto';

  @override
  String get language => 'Meu idioma';

  @override
  String get save => 'Salvar';

  @override
  String get saved => 'Salvo.';

  @override
  String get digestTitle => 'Meu resumo por e-mail';

  @override
  String get digestBody =>
      'Eu recebo minhas matérias não lidas por e-mail na hora que eu escolher (UTC).';

  @override
  String get digestOn => 'Enviar meu resumo';

  @override
  String get digestHour => 'Nesta hora';

  @override
  String get digestSendNow => 'Enviar meu resumo agora';

  @override
  String digestSent(int count) {
    return 'Meu resumo está a caminho com $count matérias.';
  }

  @override
  String get smtpUnavailable =>
      'O e-mail ainda não está configurado neste servidor, então meu resumo não pode ser enviado.';

  @override
  String get changePassword => 'Trocar minha senha';

  @override
  String get passwordChanged => 'Minha senha foi trocada.';

  @override
  String get signOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir minha conta';

  @override
  String get deleteAccountConfirm =>
      'Eu excluo minha conta, minhas fontes e minhas matérias salvas. Não dá para desfazer.';

  @override
  String get billingTitle => 'Meu plano e pagamentos';

  @override
  String get currentPlan => 'Meu plano atual';

  @override
  String get payWith => 'Eu pago com';

  @override
  String get installments => 'Parcelas';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Eu pago uma parte agora';

  @override
  String get amountNow => 'Valor que eu pago agora (R\$)';

  @override
  String get checkout => 'Começar meu pagamento';

  @override
  String get openCheckout => 'Abrir meu checkout';

  @override
  String get pixCopy => 'Meu Pix copia e cola';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado.';

  @override
  String get providerUnavailable =>
      'Este meio de pagamento ainda não está configurado neste servidor. Eu escolho outro.';

  @override
  String get paymentsHistory => 'Meus pagamentos';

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
  String get noPayments => 'Ainda não tenho pagamentos.';

  @override
  String get searchStories => 'Buscar nas minhas matérias';

  @override
  String get errorGeneric => 'Algo falhou. Eu tento de novo.';

  @override
  String get errorCredentials => 'Meu e-mail ou minha senha não confere.';

  @override
  String get errorEmailInUse =>
      'Este e-mail já tem conta. Eu entro em vez de cadastrar.';

  @override
  String get errorShortPassword =>
      'Minha senha precisa de pelo menos 8 caracteres.';

  @override
  String get errorInvalidData => 'Eu confiro os campos e tento de novo.';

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
