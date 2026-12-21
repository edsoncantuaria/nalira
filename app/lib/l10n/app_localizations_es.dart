// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Nalira';

  @override
  String get landingKicker => 'Edición diaria, desde las fuentes elegidas';

  @override
  String get landingHeadline => 'Noticias elegidas, en una edición al día.';

  @override
  String get landingSub =>
      'Feeds RSS y Atom de confianza, temas seguidos y Nalira recopila, deduplica y arma la edición — con favoritos, lectura sin conexión y resumen por correo.';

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
      'Registrar la primera fuente para que Nalira recopile la primera edición.';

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
      'Agrega una primera fuente para que Nalira recoja una primera edición.';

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

  @override
  String get naliraConfirm => 'Confirmar';

  @override
  String get undo => 'Deshacer';

  @override
  String get markAllRead => 'Marcar todo como leído';

  @override
  String get markedAllRead => 'Historias marcadas como leídas';

  @override
  String get scopeSubtitle => 'Río filtrado: carpeta, tema o fuente';

  @override
  String get closeReading => 'Cerrar lectura';

  @override
  String get navSearch => 'Búsqueda';

  @override
  String get searchTitle => 'Buscar historias';

  @override
  String get searchSub =>
      'Busca en todas las historias recogidas, con filtros de tema, fuente y no leídas.';

  @override
  String get filterUnread => 'No leídas';

  @override
  String get filterTopic => 'Tema';

  @override
  String get filterSource => 'Fuente';

  @override
  String get filterAll => 'Todas';

  @override
  String searchResults(int count) {
    return '$count resultados';
  }

  @override
  String get searchEmpty => 'Ninguna historia coincide con esta búsqueda.';

  @override
  String get expandColumn => 'Abrir columna de fuentes';

  @override
  String get collapseColumn => 'Contraer columna de fuentes';

  @override
  String get folders => 'Carpetas';

  @override
  String get newFolder => 'Nueva carpeta';

  @override
  String get foldersEmpty =>
      'Aún no hay carpetas. Agrupa fuentes relacionadas en una carpeta.';

  @override
  String get foldersTreeEmpty => 'Aún no hay carpetas';

  @override
  String get folderName => 'Nombre de la carpeta';

  @override
  String get folder => 'Carpeta';

  @override
  String get noFolder => 'Sin carpeta';

  @override
  String get saveFolder => 'Guardar carpeta';

  @override
  String get renameFolder => 'Renombrar carpeta';

  @override
  String get deleteFolder => 'Eliminar carpeta';

  @override
  String get folderDeleted =>
      'Carpeta eliminada. Las fuentes siguen en el lector.';

  @override
  String deleteFolderConfirm(String name) {
    return '¿Eliminar la carpeta $name? Las fuentes dentro siguen recogiendo y quedan en el lector.';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String sourcesInFolder(int count) {
    return '$count fuentes';
  }

  @override
  String get moveToFolder => 'Mover a carpeta';

  @override
  String get mySources => 'Fuentes';

  @override
  String get topicsFollowed => 'Temas seguidos';

  @override
  String get topicsFollowedEmpty =>
      'Sigue un tema en la pantalla de fuentes para subirlo en la edición.';

  @override
  String get sourcesTreeEmpty =>
      'Aún no hay fuentes. Añade una para empezar la edición.';

  @override
  String get sourceDeleted =>
      'Fuente eliminada. Las historias de las otras fuentes siguen.';

  @override
  String get opmlExport => 'Exportar OPML';

  @override
  String get opmlImport => 'Importar OPML';

  @override
  String opmlExported(String filename) {
    return 'OPML guardado como $filename';
  }

  @override
  String opmlImported(int imported, int duplicated) {
    return 'OPML importado: $imported fuentes, $duplicated ya existían.';
  }

  @override
  String get opmlPasteTitle => 'Pegar el OPML';

  @override
  String get opmlPasteBody =>
      'Pega el contenido del archivo OPML para importar los feeds listados en él.';

  @override
  String get reportTitle => 'Informe de lectura';

  @override
  String get reportUnavailable =>
      'El informe de lectura aparece después de la primera recogida.';

  @override
  String get reportRead => 'Leídas';

  @override
  String get reportUnread => 'No leídas';

  @override
  String get reportFavorites => 'Favoritas';

  @override
  String get reportOffline => 'Sin conexión';

  @override
  String get reportLast7 => 'Últimos 7 días';

  @override
  String get reportCollected => 'Recogidas';

  @override
  String get reportReadLabel => 'Leídas';

  @override
  String get exportData => 'Exportar datos';

  @override
  String exportDone(String filename) {
    return 'Datos exportados como $filename';
  }

  @override
  String get landingLimitNote =>
      'El resumen y el digest por correo dependen de claves de entorno; sin ellas, la función avisa — nunca finge.';

  @override
  String get landingHowTitle => 'Cómo funciona';

  @override
  String get landingStep1Title => 'Elegir fuentes y carpetas';

  @override
  String get landingStep1Body =>
      'La dirección del feed se comprueba de verdad antes de guardar. Las carpetas agrupan fuentes relacionadas; los temas suben historias en la edición.';

  @override
  String get landingStep2Title => 'Recogida con deduplicación';

  @override
  String get landingStep2Body =>
      'El mismo titular de dos fuentes aparece una vez, por URL canónica y título normalizado.';

  @override
  String get landingStep3Title => 'Lectura limpia, favoritas, sin conexión';

  @override
  String get landingStep3Body =>
      'El texto recogido se abre sin el desorden de la página de la fuente; favoritas y lectura sin conexión quedan en el aparato también.';

  @override
  String get landingStep4Title => 'Digest a la hora elegida';

  @override
  String get landingStep4Body =>
      'Las historias no leídas del día van por correo a la hora elegida en la cuenta.';

  @override
  String get landingProofKicker => 'Prueba viva de la interfaz';

  @override
  String get proofReset => 'Reiniciar la prueba';

  @override
  String get proofTopicsTitle => 'Elige los temas y la edición se arma';

  @override
  String get proofTopicsBody =>
      'La prueba usa historias de ejemplo etiquetadas para mostrar el flujo real: temas, deduplicación, lectura y digest.';

  @override
  String get proofTopicsLabel => 'Temas de ejemplo';

  @override
  String get proofTopicCity => 'Ciudad';

  @override
  String get proofTopicWorld => 'Mundo';

  @override
  String get proofTopicTech => 'Tecnología';

  @override
  String get proofAssemble => 'Armar edición';

  @override
  String get proofAssembleNote =>
      'La misma regla del lector real: lo que entra una vez, no se repite.';

  @override
  String get proofEditionLabel => 'Edición del día';

  @override
  String get proofEditionTitle =>
      'Edición deduplicada, de lo más nuevo a lo más viejo';

  @override
  String get proofDuplicateNote =>
      'Titular igual por dos fuentes — aparece una vez.';

  @override
  String get proofEditionNote =>
      'Toca una historia para abrir la lectura limpia.';

  @override
  String get proofStory1Title =>
      'La cumbre cierra el acuerdo climático tras una noche de negociación';

  @override
  String get proofStory1Source => 'Fio do Mundo';

  @override
  String get proofStory2Title =>
      'La feria del centro abre el sábado con productores de la región';

  @override
  String get proofStory2Source => 'Jornal da Cidade';

  @override
  String get proofStory3Title =>
      'La biblioteca pública amplía horario y abre sala de lectura';

  @override
  String get proofStory3Source => 'Jornal da Cidade';

  @override
  String get proofStory4Title =>
      'Los lectores de feeds vuelven a crecer con la fatia de las redes';

  @override
  String get proofStory4Source => 'Circuito';

  @override
  String get proofReadingKicker => 'Lectura limpia';

  @override
  String get proofReadingBody =>
      'El texto recogido se abre en lectura limpia, sin la página llena de la fuente. El resumen opcional usa solo este texto y siempre devuelve el enlace del original.';

  @override
  String get proofFavorite => 'Favorita';

  @override
  String get proofOffline => 'Guardar sin conexión';

  @override
  String get proofBackEdition => 'Volver a la edición';

  @override
  String get proofDigestNext => 'Marcar el digest';

  @override
  String get proofDigestTitle => 'Digest por correo';

  @override
  String get proofDigestHeading => 'Elegir la hora del digest';

  @override
  String get proofDigestBody =>
      'A la hora elegida, las historias no leídas del día van por correo, con la fuente de cada una.';

  @override
  String proofDigestSent(String hour) {
    return 'Digest marcado para las $hour:00. A esa hora, las no leídas del día van al correo.';
  }

  @override
  String get proofBackReading => 'Volver a la lectura';

  @override
  String get landingFaq => 'Preguntas';

  @override
  String get faq1Q => '¿El resumen inventa algo?';

  @override
  String get faq1A =>
      'No. El resumen solo sale con una clave OpenRouter configurada, y usa solo el texto recogido. Sin la clave, el botón avisa con claridad.';

  @override
  String get faq2Q => '¿Las fuentes pueden venir de otro lector?';

  @override
  String get faq2A =>
      'Sí. Las fuentes se importan de OPML y se exportan de vuelta a OPML, con cada feed comprobado en la importación.';

  @override
  String get faq3Q => '¿Cuánto cuesta Pro?';

  @override
  String get faq3A =>
      'R\$ 19,90 al mes, con Pix, Mercado Pago o Stripe, en 1 a 12 cuotas. Una parte se puede pagar ahora y el resto después; el plan solo se activa cuando está totalmente pagado.';

  @override
  String get faq4Q => '¿Dónde se lee?';

  @override
  String get faq4A =>
      'En Android, en la web y en iOS. La edición queda en caché para lectura sin conexión, y todo el estado de la cuenta (fuentes, carpetas, favoritas, leídas) se sincroniza al entrar.';

  @override
  String get landingFooterNote =>
      'El contenido de las noticias es de las fuentes; Nalira guarda lo que los feeds publican y siempre enlaza el original. Dominios y proveedores de pago se configuran por entorno en el despliegue.';

  @override
  String get planNote =>
      'Los proveedores de pago se configuran por entorno en el despliegue; un proveedor sin clave falla con un error claro.';
}
