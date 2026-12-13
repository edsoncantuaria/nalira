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
  String get landingKicker => 'Edición diaria, desde las fuentes elegidas';

  @override
  String get landingHeadline => 'Noticias elegidas, en una edición al día.';

  @override
  String get landingSub =>
      'Feeds RSS y Atom de confianza, temas seguidos y Verla recopila, deduplica y arma la edición — con favoritos, lectura sin conexión y resumen por correo.';

  @override
  String get landingStart => 'Empezar edición';

  @override
  String get landingHaveAccount => 'Ya tiene cuenta';

  @override
  String get landingRule1Title => 'Fuentes validadas';

  @override
  String get landingRule1Body =>
      'La dirección del feed se comprueba de verdad antes de guardarla. Ninguna fuente muerta entra en la edición.';

  @override
  String get landingRule2Title => 'Una nota, una vez';

  @override
  String get landingRule2Body =>
      'El mismo titular de dos fuentes aparece una vez en la edición. Tiempo leyendo, no saltando repetidos.';

  @override
  String get landingRule3Title => 'Lo que importa, guardado';

  @override
  String get landingRule3Body =>
      'Favoritos, lectura sin conexión y resumen que solo usa el texto recopilado, siempre con el enlace de la fuente.';

  @override
  String get landingPlans => 'Plan';

  @override
  String get planFree => 'Gratis';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 fuentes, edición diaria, favoritos y lectura sin conexión.';

  @override
  String get planProBody =>
      '100 fuentes, resúmenes con enlace de la fuente, resumen por correo y recopilación prioritaria.';

  @override
  String get perMonth => '/mes';

  @override
  String get authLoginTitle => 'Abrir edición';

  @override
  String get authRegisterTitle => 'Crear cuenta';

  @override
  String get authForgotTitle => 'Recuperar contraseña';

  @override
  String get authResetTitle => 'Definir nueva contraseña';

  @override
  String get name => 'Nombre';

  @override
  String get email => 'Correo';

  @override
  String get password => 'Contraseña';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get login => 'Entrar';

  @override
  String get register => 'Crear cuenta';

  @override
  String get forgot => 'Recuperar contraseña';

  @override
  String get sendReset => 'Enviar enlace de recuperación';

  @override
  String get resetDone => 'Contraseña definida. Entrar ahora.';

  @override
  String get forgotSent =>
      'Si el correo tiene cuenta, el enlace de recuperación va en camino.';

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
  String get editionTitle => 'Edición del día';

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
  String get collecting => 'Recopilando fuentes…';

  @override
  String collectedNew(int count) {
    return '$count notas nuevas en la edición';
  }

  @override
  String get editionEmptyTitle => 'Edición vacía';

  @override
  String get editionEmptyBody =>
      'Registrar la primera fuente para que Verla recopile la primera edición.';

  @override
  String get addSource => 'Agregar fuente';

  @override
  String get offlineBanner => 'Sin conexión — mostrando la edición guardada';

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
  String get summarize => 'Resumir';

  @override
  String get summaryTitle => 'Resumen';

  @override
  String summarySource(String source) {
    return 'Resumen del texto recopilado de $source';
  }

  @override
  String get summaryUnavailable =>
      'Los resúmenes aún no están configurados en este servidor. La nota completa sigue disponible en la fuente.';

  @override
  String get markRead => 'Marcar como leída';

  @override
  String get markUnread => 'Marcar como no leída';

  @override
  String get sourcesTitle => 'Fuentes';

  @override
  String get sourcesSub =>
      'Los feeds elegidos alimentan la edición, con validación antes de guardar.';

  @override
  String get feedUrl => 'Dirección del feed (RSS o Atom)';

  @override
  String get sourceName => 'Nombre de la fuente';

  @override
  String get sourceTopic => 'Tema';

  @override
  String get validate => 'Validar feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed comprobado: $count notas, la última es «$title».';
  }

  @override
  String get feedInvalid =>
      'No se pudo leer este feed. Revisar la dirección e intentar de nuevo.';

  @override
  String get saveSource => 'Guardar fuente';

  @override
  String get suggested => 'Fuentes para agregar en un toque';

  @override
  String get sourcesEmptyTitle => 'Aún no hay fuentes';

  @override
  String get sourcesEmptyBody =>
      'Agrega una primera fuente para que Verla recoja una primera edición.';

  @override
  String get addSelected => 'Añadir seleccionadas';

  @override
  String get newTopic => 'Nuevo tema';

  @override
  String get chooseTopic => 'Elegir tema';

  @override
  String get moreActions => 'Más acciones';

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
      'Esta fuente y sus notas salen de la edición.';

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
  String get savedTitle => 'Guardados';

  @override
  String get savedFavorites => 'Favoritos';

  @override
  String get savedOfflineTab => 'Lectura sin conexión';

  @override
  String get savedEmpty =>
      'Nada aquí aún. Marcar una nota como favorita o guardarla sin conexión.';

  @override
  String get topicsTitle => 'Temas seguidos';

  @override
  String get topicsSub =>
      'El titular principal viene primero de los temas seguidos.';

  @override
  String get following => 'Siguiendo';

  @override
  String get follow => 'Seguir';

  @override
  String get topicsEmpty =>
      'Los temas aparecen cuando las fuentes tienen temas.';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get profile => 'Perfil';

  @override
  String get avatar => 'Foto';

  @override
  String get language => 'Idioma';

  @override
  String get save => 'Guardar';

  @override
  String get saved => 'Guardado.';

  @override
  String get digestTitle => 'Resumen por correo';

  @override
  String get digestBody => 'Notas sin leer por correo a la hora elegida (UTC).';

  @override
  String get digestOn => 'Enviar resumen';

  @override
  String get digestHour => 'A esta hora';

  @override
  String get digestSendNow => 'Enviar resumen ahora';

  @override
  String digestSent(int count) {
    return 'Resumen en camino con $count notas.';
  }

  @override
  String get smtpUnavailable =>
      'El correo aún no está configurado en este servidor, así que el resumen no puede enviarse.';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get passwordChanged => 'Contraseña cambiada.';

  @override
  String get signOut => 'Salir';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirm =>
      'Cuenta, fuentes y notas guardadas se eliminan. No se puede deshacer.';

  @override
  String get billingTitle => 'Plan y pagos';

  @override
  String get currentPlan => 'Plan actual';

  @override
  String get payWith => 'Forma de pago';

  @override
  String get installments => 'Cuotas';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Pagar una parte ahora';

  @override
  String get amountNow => 'Monto a pagar ahora (R\$)';

  @override
  String get checkout => 'Empezar pago';

  @override
  String get openCheckout => 'Abrir checkout';

  @override
  String get pixCopy => 'Pix copia y pega';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado.';

  @override
  String get providerUnavailable =>
      'Este medio de pago aún no está configurado en este servidor. Elegir otro.';

  @override
  String get paymentsHistory => 'Pagos';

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
  String get noPayments => 'Aún no hay pagos.';

  @override
  String get searchStories => 'Buscar en las notas';

  @override
  String get errorGeneric => 'Algo falló. Intentar de nuevo.';

  @override
  String get errorCredentials => 'Correo o contraseña no coincide.';

  @override
  String get errorEmailInUse =>
      'Este correo ya tiene cuenta. Entrar en lugar de crear otra cuenta.';

  @override
  String get errorShortPassword =>
      'La contraseña necesita al menos 8 caracteres.';

  @override
  String get errorInvalidData => 'Revisar los campos e intentar de nuevo.';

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
