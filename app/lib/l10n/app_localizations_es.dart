// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Verla';

  @override
  String get landingKicker => 'Mi edición, de mis fuentes';

  @override
  String get landingHeadline =>
      'Leo las noticias que elegí, en una edición al día.';

  @override
  String get landingSub =>
      'Registro los feeds RSS y Atom en los que confío, sigo mis temas y Verla recopila, deduplica y arma mi edición — con favoritos, lectura sin conexión y resumen por correo.';

  @override
  String get landingStart => 'Empiezo mi edición';

  @override
  String get landingHaveAccount => 'Ya tengo cuenta';

  @override
  String get landingRule1Title => 'Mis fuentes, validadas';

  @override
  String get landingRule1Body =>
      'Pego la dirección del feed y Verla la comprueba de verdad antes de guardarla. Ninguna fuente muerta entra en mi edición.';

  @override
  String get landingRule2Title => 'Una nota, una vez';

  @override
  String get landingRule2Body =>
      'El mismo titular de dos fuentes aparece una vez en mi edición. Gasto mi tiempo leyendo, no saltando repetidos.';

  @override
  String get landingRule3Title => 'Guardo lo que importa';

  @override
  String get landingRule3Body =>
      'Marco favoritos, guardo para leer sin conexión y pido un resumen que solo usa el texto recopilado, siempre con el enlace de la fuente.';

  @override
  String get landingPlans => 'Mi plan';

  @override
  String get planFree => 'Gratis';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 fuentes, mi edición diaria, favoritos y lectura sin conexión.';

  @override
  String get planProBody =>
      '100 fuentes, resúmenes con enlace de la fuente, resumen por correo y recopilación prioritaria.';

  @override
  String get perMonth => '/mes';

  @override
  String get authLoginTitle => 'Abro mi edición';

  @override
  String get authRegisterTitle => 'Creo mi cuenta';

  @override
  String get authForgotTitle => 'Recupero mi contraseña';

  @override
  String get authResetTitle => 'Defino una nueva contraseña';

  @override
  String get name => 'Mi nombre';

  @override
  String get email => 'Mi correo';

  @override
  String get password => 'Mi contraseña';

  @override
  String get newPassword => 'Mi nueva contraseña';

  @override
  String get currentPassword => 'Mi contraseña actual';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Crear mi cuenta';

  @override
  String get forgot => 'Olvidé mi contraseña';

  @override
  String get sendReset => 'Enviar mi enlace de recuperación';

  @override
  String get resetDone => 'Mi contraseña está definida. Entro ahora.';

  @override
  String get forgotSent =>
      'Si mi correo tiene cuenta, mi enlace de recuperación va en camino.';

  @override
  String get back => 'Volver';

  @override
  String get navEdition => 'Edición';

  @override
  String get navSources => 'Fuentes';

  @override
  String get navSaved => 'Guardados';

  @override
  String get navTopics => 'Temas';

  @override
  String get navAccount => 'Cuenta';

  @override
  String get editionTitle => 'Mi edición del día';

  @override
  String get editionLead => 'Titular principal';

  @override
  String unreadCount(int count) {
    return '$count sin leer';
  }

  @override
  String sourcesCount(int count) {
    return '$count fuentes';
  }

  @override
  String get collectNow => 'Recopilar ahora';

  @override
  String get collecting => 'Recopilando mis fuentes…';

  @override
  String collectedNew(int count) {
    return '$count notas nuevas en mi edición';
  }

  @override
  String get editionEmptyTitle => 'Mi edición está vacía';

  @override
  String get editionEmptyBody =>
      'Registro mi primera fuente y Verla recopila mi primera edición.';

  @override
  String get addSource => 'Agregar fuente';

  @override
  String get offlineBanner =>
      'Estoy sin conexión — muestro mi edición guardada';

  @override
  String get read => 'Leída';

  @override
  String get unread => 'Sin leer';

  @override
  String get favorite => 'Favorito';

  @override
  String get unfavorite => 'Quitar favorito';

  @override
  String get saveOffline => 'Guardar sin conexión';

  @override
  String get savedOffline => 'Guardada sin conexión';

  @override
  String get openOriginal => 'Leer en la fuente';

  @override
  String get summarize => 'Resumir para mí';

  @override
  String get summaryTitle => 'Mi resumen';

  @override
  String summarySource(String source) {
    return 'Resumen del texto recopilado de $source';
  }

  @override
  String get summaryUnavailable =>
      'Los resúmenes aún no están configurados en este servidor. Igual leo la nota completa en la fuente.';

  @override
  String get markRead => 'Marcar como leída';

  @override
  String get markUnread => 'Marcar como no leída';

  @override
  String get sourcesTitle => 'Mis fuentes';

  @override
  String get sourcesSub =>
      'Los feeds que elegí alimentan mi edición. Valido antes de guardar.';

  @override
  String get feedUrl => 'Dirección del feed (RSS o Atom)';

  @override
  String get sourceName => 'Nombre de la fuente';

  @override
  String get sourceTopic => 'Tema';

  @override
  String get validate => 'Validar mi feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed comprobado: $count notas, la última es «$title».';
  }

  @override
  String get feedInvalid =>
      'No pude leer este feed. Reviso la dirección e intento de nuevo.';

  @override
  String get saveSource => 'Guardar mi fuente';

  @override
  String get suggested => 'Fuentes que agrego en un toque';

  @override
  String get lastCollect => 'Última recopilación';

  @override
  String get neverCollected => 'Aún no recopilada';

  @override
  String articlesInSource(int count) {
    return '$count notas';
  }

  @override
  String get editSource => 'Editar';

  @override
  String get deleteSource => 'Quitar fuente';

  @override
  String get deleteSourceConfirm =>
      'Quito esta fuente y sus notas de mi edición.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get logo => 'Logo de la fuente';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get savedTitle => 'Lo que guardé';

  @override
  String get savedFavorites => 'Mis favoritos';

  @override
  String get savedOfflineTab => 'Mi lectura sin conexión';

  @override
  String get savedEmpty =>
      'Nada aquí aún. Marco una nota como favorita o la guardo sin conexión.';

  @override
  String get topicsTitle => 'Temas que sigo';

  @override
  String get topicsSub =>
      'Mi titular principal viene primero de los temas que sigo.';

  @override
  String get following => 'Siguiendo';

  @override
  String get follow => 'Seguir';

  @override
  String get topicsEmpty =>
      'Mis temas aparecen cuando mis fuentes tienen temas.';

  @override
  String get accountTitle => 'Mi cuenta';

  @override
  String get profile => 'Mi perfil';

  @override
  String get avatar => 'Mi foto';

  @override
  String get language => 'Mi idioma';

  @override
  String get save => 'Guardar';

  @override
  String get saved => 'Guardado.';

  @override
  String get digestTitle => 'Mi resumen por correo';

  @override
  String get digestBody =>
      'Recibo mis notas sin leer por correo a la hora que elija (UTC).';

  @override
  String get digestOn => 'Enviar mi resumen';

  @override
  String get digestHour => 'A esta hora';

  @override
  String get digestSendNow => 'Enviar mi resumen ahora';

  @override
  String digestSent(int count) {
    return 'Mi resumen va en camino con $count notas.';
  }

  @override
  String get smtpUnavailable =>
      'El correo aún no está configurado en este servidor, así que mi resumen no puede enviarse.';

  @override
  String get changePassword => 'Cambiar mi contraseña';

  @override
  String get passwordChanged => 'Mi contraseña fue cambiada.';

  @override
  String get signOut => 'Salir';

  @override
  String get deleteAccount => 'Eliminar mi cuenta';

  @override
  String get deleteAccountConfirm =>
      'Elimino mi cuenta, mis fuentes y mis notas guardadas. No se puede deshacer.';

  @override
  String get billingTitle => 'Mi plan y pagos';

  @override
  String get currentPlan => 'Mi plan actual';

  @override
  String get payWith => 'Pago con';

  @override
  String get installments => 'Cuotas';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Pago una parte ahora';

  @override
  String get amountNow => 'Monto que pago ahora (R\$)';

  @override
  String get checkout => 'Empezar mi pago';

  @override
  String get openCheckout => 'Abrir mi checkout';

  @override
  String get pixCopy => 'Mi Pix copia y pega';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado.';

  @override
  String get providerUnavailable =>
      'Este medio de pago aún no está configurado en este servidor. Elijo otro.';

  @override
  String get paymentsHistory => 'Mis pagos';

  @override
  String get paymentPending => 'Pendiente';

  @override
  String get paymentPartial => 'Pagado en parte';

  @override
  String get paymentPaid => 'Pagado';

  @override
  String get remaining => 'Restante';

  @override
  String get payRemainder => 'Pagar el resto con Pix';

  @override
  String get noPayments => 'Aún no tengo pagos.';

  @override
  String get searchStories => 'Buscar en mis notas';

  @override
  String get errorGeneric => 'Algo falló. Intento de nuevo.';

  @override
  String get errorCredentials => 'Mi correo o mi contraseña no coincide.';

  @override
  String get errorEmailInUse =>
      'Este correo ya tiene cuenta. Entro en lugar de registrarme.';

  @override
  String get errorShortPassword =>
      'Mi contraseña necesita al menos 8 caracteres.';

  @override
  String get errorInvalidData => 'Reviso los campos e intento de nuevo.';

  @override
  String get loading => 'Cargando…';

  @override
  String get retry => 'Intentar de nuevo';

  @override
  String get editionNumber => 'Edición';

  @override
  String byAuthor(String author) {
    return 'por $author';
  }
}
