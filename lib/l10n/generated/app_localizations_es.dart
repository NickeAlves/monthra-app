// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get preferencesLanguage => 'Idioma';

  @override
  String get preferencesTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get authTagline => 'Tus finanzas, mes a mes.';

  @override
  String get authSignInTitle => 'Iniciar sesión';

  @override
  String get authSignInSubtitle => 'Qué bueno verte de nuevo.';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authNewPasswordHint => 'Al menos 10 caracteres.';

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authHidePassword => 'Ocultar contraseña';

  @override
  String get authForgotPasswordLink => '¿Olvidaste tu contraseña?';

  @override
  String get authSignInButton => 'Iniciar sesión';

  @override
  String get authNoAccount => '¿Aún no tienes cuenta?';

  @override
  String get authCreateAccountLink => 'Crear cuenta';

  @override
  String get authHaveAccount => '¿Ya tienes cuenta?';

  @override
  String get authNoticeSessionExpired =>
      'Tu sesión terminó. Vuelve a iniciar sesión.';

  @override
  String get authNoticePasswordReset =>
      'Contraseña cambiada. Inicia sesión con la nueva.';

  @override
  String get authNoticeMfaExpired =>
      'La verificación caducó. Vuelve a iniciar sesión.';

  @override
  String get authEmailNotVerified =>
      'Confirma tu correo antes de iniciar sesión. El enlace está en tu bandeja de entrada.';

  @override
  String get authResendVerification => 'Reenviar correo';

  @override
  String authResendIn(int seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String authVerificationSent(String email) {
    return 'Enviamos un nuevo enlace a $email.';
  }

  @override
  String get authMfaTitle => 'Verificación en dos pasos';

  @override
  String get authMfaSubtitle =>
      'Introduce el código de 6 dígitos de tu app de autenticación.';

  @override
  String get authMfaCodeLabel => 'Código';

  @override
  String get authMfaRecoverySubtitle =>
      'Introduce uno de tus códigos de recuperación. Cada uno funciona una vez.';

  @override
  String get authMfaRecoveryLabel => 'Código de recuperación';

  @override
  String get authMfaUseRecovery => 'Usar un código de recuperación';

  @override
  String get authMfaUseApp => 'Usar la app de autenticación';

  @override
  String get authMfaVerifyButton => 'Verificar';

  @override
  String get authBackToSignIn => 'Volver a iniciar sesión';

  @override
  String get authRegisterTitle => 'Crea tu cuenta';

  @override
  String get authRegisterSubtitle =>
      'Gastos, ingresos e inversiones en un solo lugar.';

  @override
  String get authNameLabel => 'Nombre';

  @override
  String get authRegisterButton => 'Crear cuenta';

  @override
  String get authCheckInboxTitle => 'Revisa tu bandeja de entrada';

  @override
  String authCheckInboxMessage(String email) {
    return 'Enviamos un enlace de confirmación a $email. Es válido durante 30 minutos. Si no llega, revisa la carpeta de spam.';
  }

  @override
  String get authForgotTitle => 'Restablecer la contraseña';

  @override
  String get authForgotSubtitle =>
      'Introduce el correo de tu cuenta y te enviaremos un enlace.';

  @override
  String get authForgotButton => 'Enviar enlace';

  @override
  String authForgotSentMessage(String email) {
    return 'Si existe una cuenta para $email, el enlace llegará en breve. Es válido durante 15 minutos.';
  }

  @override
  String get authResetTitle => 'Elige una nueva contraseña';

  @override
  String get authResetSubtitle =>
      'Se cerrará la sesión en todos los dispositivos.';

  @override
  String get authResetButton => 'Cambiar contraseña';

  @override
  String get authLinkInvalidTitle => 'Este enlace ya no funciona';

  @override
  String get authResetLinkInvalidMessage =>
      'Caducó o ya se usó. Pide uno nuevo.';

  @override
  String get authRequestNewLink => 'Pedir un nuevo enlace';

  @override
  String get authVerifyingTitle => 'Confirmando tu correo…';

  @override
  String get authVerifiedTitle => 'Correo confirmado';

  @override
  String get authVerifiedMessage =>
      'Tu cuenta está lista. Inicia sesión para empezar.';

  @override
  String get authVerifyLinkInvalidMessage =>
      'Caducó o ya se usó. Introduce tu correo para recibir uno nuevo.';

  @override
  String get authContinue => 'Continuar';

  @override
  String get appUnavailableTitle => 'No podemos conectar con Monthra';

  @override
  String get appRetry => 'Reintentar';

  @override
  String get appLoading => 'Cargando';

  @override
  String get notFoundTitle => 'Página no encontrada';

  @override
  String get notFoundMessage =>
      'La dirección puede ser incorrecta, o la página cambió de lugar.';

  @override
  String get notFoundHome => 'Ir al inicio';

  @override
  String dashboardGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get dashboardPreviousMonth => 'Mes anterior';

  @override
  String get dashboardNextMonth => 'Mes siguiente';

  @override
  String get dashboardThisMonth => 'Este mes';

  @override
  String get dashboardRefresh => 'Actualizar';

  @override
  String get dashboardLoading => 'Cargando el panel';

  @override
  String get dashboardLoadError => 'No se pudo cargar el panel';

  @override
  String get dashboardEmptyTitle => 'Aún no hay cuentas';

  @override
  String get dashboardEmptyMessage =>
      'Tu mes aparecerá aquí en cuanto añadas una cuenta.';

  @override
  String get dashboardBalance => 'Saldo';

  @override
  String dashboardBalanceOn(String date) {
    return 'Al $date';
  }

  @override
  String get dashboardIncome => 'Ingresos';

  @override
  String get dashboardExpenses => 'Gastos';

  @override
  String get dashboardNet => 'Resultado del mes';

  @override
  String get dashboardNetHint => 'Ingresos menos gastos';

  @override
  String dashboardScheduled(String amount) {
    return '$amount aún previsto';
  }

  @override
  String get dashboardNothingScheduled => 'Nada más previsto';

  @override
  String get dashboardUpcomingTitle => 'Próximos movimientos';

  @override
  String dashboardUpcomingDescription(int days) {
    return 'Próximos $days días';
  }

  @override
  String dashboardUpcomingEmpty(int days) {
    return 'Nada previsto en los próximos $days días.';
  }

  @override
  String get dashboardUpcomingSeeAll => 'Ver todos';

  @override
  String get dashboardUpcomingLoadError =>
      'No se pudieron cargar los próximos movimientos';

  @override
  String get dashboardUpcomingLoading => 'Cargando los próximos movimientos';

  @override
  String get dashboardByCategory => 'Por categoría';

  @override
  String get dashboardCategoryKind => 'Mostrar';

  @override
  String get dashboardNoExpenses => 'Ningún gasto este mes';

  @override
  String get dashboardNoIncome => 'Ningún ingreso este mes';

  @override
  String get dashboardOtherCategories => 'Otras';

  @override
  String get dashboardUnknownCategory => 'Categoría';

  @override
  String dashboardEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String dashboardCategoryShare(String name, String amount, String percent) {
    return '$name: $amount, $percent';
  }

  @override
  String dashboardExpensesChart(String parts) {
    return 'Gastos por categoría: $parts';
  }

  @override
  String dashboardIncomeChart(String parts) {
    return 'Ingresos por categoría: $parts';
  }

  @override
  String get dashboardCashFlow => 'Ingresos y gastos';

  @override
  String get dashboardLast12Months => 'Últimos 12 meses';

  @override
  String dashboardCashFlowChart(
    String first,
    String last,
    String month,
    String income,
    String expense,
  ) {
    return 'Ingresos y gastos de $first a $last. En $month: ingresos $income, gastos $expense.';
  }

  @override
  String get dashboardNetWorth => 'Patrimonio';

  @override
  String dashboardNetWorthChart(
    String first,
    String last,
    String start,
    String end,
  ) {
    return 'Patrimonio de $first a $last: de $start a $end.';
  }

  @override
  String get dashboardNoNetWorth =>
      'Los meses que aún no llegan no tienen patrimonio.';

  @override
  String get dashboardAccounts => 'Cuentas';

  @override
  String get dashboardArchived => 'Archivada';

  @override
  String get dashboardUnknownAccount => 'Cuenta';

  @override
  String get accountTypeChecking => 'Cuenta corriente';

  @override
  String get accountTypeSavings => 'Ahorros';

  @override
  String get accountTypeCreditCard => 'Tarjeta de crédito';

  @override
  String get accountTypeCash => 'Efectivo';

  @override
  String get accountTypeBrokerage => 'Cuenta de inversión';

  @override
  String get accountTypeOther => 'Cuenta';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String errorRateLimited(int seconds) {
    return 'Demasiados intentos. Vuelve a intentarlo en $seconds s.';
  }

  @override
  String get errorRateLimitedSoon =>
      'Demasiados intentos. Vuelve a intentarlo en un momento.';

  @override
  String get errorCaptcha =>
      'Demasiados intentos seguidos. Espera unos minutos y vuelve a intentarlo.';

  @override
  String get authCaptchaLabel => 'Verificación de seguridad';

  @override
  String get authCaptchaPrompt =>
      'Demasiados intentos seguidos. Completa la verificación de seguridad de abajo para continuar.';

  @override
  String get authCaptchaRejected =>
      'La verificación de seguridad no se aceptó. Vuelve a hacerla abajo.';

  @override
  String get authCaptchaFailed =>
      'No se pudo cargar la verificación de seguridad. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authCaptchaUnsupported =>
      'Este navegador no puede hacer la verificación de seguridad. Actualízalo o usa otro.';

  @override
  String get authCaptchaHint => 'Esperando la verificación de seguridad…';

  @override
  String get errorMfaCodeInvalid =>
      'Código incorrecto o ya usado. Espera al siguiente.';

  @override
  String get errorOffline =>
      'Sin conexión con el servidor. Revisa tu conexión a internet.';

  @override
  String get errorTimeout =>
      'El servidor tardó demasiado en responder. Vuelve a intentarlo.';

  @override
  String get errorUnavailable =>
      'El servicio no está disponible ahora. Vuelve a intentarlo en un momento.';

  @override
  String get errorCheckFields => 'Revisa los campos resaltados.';

  @override
  String get errorGeneric => 'Algo salió mal. Vuelve a intentarlo.';

  @override
  String errorReference(String id) {
    return 'Referencia: $id';
  }

  @override
  String get errorFieldRequired => 'Obligatorio.';

  @override
  String get errorEmailInvalid => 'Introduce un correo válido.';

  @override
  String get errorFieldInvalid => 'Valor no válido.';

  @override
  String errorTooShort(int min) {
    return 'Usa al menos $min caracteres.';
  }

  @override
  String errorTooLong(int max) {
    return 'Usa como máximo $max caracteres.';
  }

  @override
  String get errorPasswordBreached =>
      'Esta contraseña apareció en filtraciones de datos. Elige otra.';

  @override
  String get errorMfaCodeFormat => 'Introduce los 6 dígitos.';

  @override
  String get appClose => 'Cerrar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsProfileTitle => 'Perfil';

  @override
  String get settingsProfileDescription => 'Cómo te llama Monthra.';

  @override
  String get settingsNameLabel => 'Nombre';

  @override
  String get settingsSaveName => 'Guardar nombre';

  @override
  String get settingsNameSaved => 'Nombre guardado.';

  @override
  String get settingsEmailLabel => 'Correo electrónico';

  @override
  String get settingsEmailHint =>
      'La dirección con la que inicias sesión. Aún no se puede cambiar.';

  @override
  String get settingsPreferencesTitle => 'Preferencias';

  @override
  String get settingsPreferencesDescription =>
      'Se guardan en tu cuenta, en todos tus dispositivos.';

  @override
  String get settingsLanguageDescription => 'La app y los correos que recibes.';

  @override
  String get settingsThemeDescription => 'Sistema sigue a tu dispositivo.';

  @override
  String get settingsCurrencyLabel => 'Moneda predeterminada';

  @override
  String get settingsCurrencyDescription => 'Se sugiere al crear una cuenta.';

  @override
  String get settingsBudgetAlertsLabel => 'Alertas de presupuesto por correo';

  @override
  String get settingsBudgetAlertsDescription =>
      'Un correo cuando un presupuesto llega a su nivel de aviso o a su límite.';

  @override
  String get settingsSaveFailed => 'Tu cambio no se guardó';

  @override
  String get currencyBrl => 'Real brasileño (BRL)';

  @override
  String get currencyUsd => 'Dólar estadounidense (USD)';

  @override
  String get currencyEur => 'Euro (EUR)';

  @override
  String get navDashboard => 'Panel';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get navMore => 'Más';

  @override
  String get shellNavigationLabel => 'Navegación principal';

  @override
  String get shellSignOut => 'Cerrar sesión';

  @override
  String get shellSignOutFailed => 'Sigues con la sesión iniciada';

  @override
  String get shellDesignSystem => 'Sistema de diseño';

  @override
  String shellSignedInAs(String name) {
    return 'Sesión iniciada como $name';
  }

  @override
  String get settingsSecurityTitle => 'Seguridad';

  @override
  String get settingsSecurityDescription =>
      'Tu contraseña y la verificación en dos pasos.';

  @override
  String get settingsPasswordLabel => 'Contraseña';

  @override
  String get settingsPasswordDescription =>
      'Al cambiarla, se cierran tus otras sesiones.';

  @override
  String get settingsPasswordChange => 'Cambiar contraseña';

  @override
  String get passwordPageDescription =>
      'Escribe tu contraseña actual y luego la nueva.';

  @override
  String get passwordCurrentLabel => 'Contraseña actual';

  @override
  String get passwordNewLabel => 'Nueva contraseña';

  @override
  String get passwordSubmit => 'Guardar nueva contraseña';

  @override
  String get passwordChanged => 'Contraseña cambiada';

  @override
  String get passwordChangedDescription => 'Tus otras sesiones se cerraron.';

  @override
  String get errorPasswordIncorrect => 'Esa no es tu contraseña actual.';

  @override
  String get settingsMfaLabel => 'Verificación en dos pasos';

  @override
  String get settingsMfaOn => 'Activada';

  @override
  String get settingsMfaOff => 'Desactivada';

  @override
  String get settingsMfaOnDescription =>
      'El inicio de sesión también pide un código de tu app de autenticación.';

  @override
  String get settingsMfaOffDescription =>
      'Pide un código de una app de autenticación al iniciar sesión, además de la contraseña.';

  @override
  String get settingsMfaTurnOn => 'Activar';

  @override
  String get settingsMfaTurnOff => 'Desactivar';

  @override
  String get settingsRecoveryCodesLabel => 'Códigos de recuperación';

  @override
  String settingsRecoveryCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count códigos.',
      one: 'Queda 1 código.',
      zero: 'No quedan códigos.',
    );
    return '$_temp0 Cada uno inicia sesión una vez sin la app.';
  }

  @override
  String get settingsRecoveryCodesLow =>
      'Genera nuevos antes de que se acaben.';

  @override
  String get settingsRecoveryCodesNew => 'Generar nuevos códigos';

  @override
  String get mfaEnableTitle => 'Activar la verificación en dos pasos';

  @override
  String get mfaEnablePasswordDescription =>
      'Confirma tu contraseña para empezar.';

  @override
  String get mfaContinue => 'Continuar';

  @override
  String get mfaScanDescription =>
      'Agrega Monthra a tu app de autenticación y escribe el código que muestre.';

  @override
  String get mfaScanStep => 'Escanea este código QR con la app.';

  @override
  String get mfaQrLabel =>
      'Código QR para agregar Monthra a la app de autenticación';

  @override
  String get mfaOpenAuthenticator => 'Abrir en la app de autenticación';

  @override
  String get mfaNoAuthenticator =>
      'No se abrió ninguna app de autenticación. Escribe la clave.';

  @override
  String get mfaSecretLabel => 'O escribe esta clave en la app';

  @override
  String get mfaCopySecret => 'Copiar clave';

  @override
  String get mfaSecretCopied => 'Clave copiada.';

  @override
  String get mfaConfirmStep =>
      'Luego escribe el código de 6 dígitos que muestre la app.';

  @override
  String get mfaEnableSubmit => 'Activar';

  @override
  String get mfaSetupExpired => 'La configuración caducó. Empieza de nuevo.';

  @override
  String get mfaAlreadyOn => 'La verificación en dos pasos ya está activada.';

  @override
  String get mfaAlreadyOff => 'La verificación en dos pasos está desactivada.';

  @override
  String get mfaEnabledToast => 'Verificación en dos pasos activada';

  @override
  String get mfaDisableTitle => 'Desactivar la verificación en dos pasos';

  @override
  String get mfaDisableDescription =>
      'El inicio de sesión pedirá solo el correo y la contraseña. Confirma con tu contraseña y un código.';

  @override
  String get mfaDisableSubmit => 'Desactivar';

  @override
  String get mfaDisabledToast => 'Verificación en dos pasos desactivada';

  @override
  String get recoveryRegenerateDescription =>
      'Los códigos que tienes ahora dejan de funcionar. Confirma con tu contraseña y un código.';

  @override
  String get recoveryRegenerateSubmit => 'Generar nuevos códigos';

  @override
  String get recoveryCodesTitle => 'Guarda tus códigos de recuperación';

  @override
  String get recoveryCodesDescription =>
      'Cada código inicia sesión una vez si pierdes la app de autenticación. Solo se muestran ahora: guárdalos en un lugar seguro, como un gestor de contraseñas.';

  @override
  String get recoveryCodesListLabel => 'Códigos de recuperación';

  @override
  String get recoveryCodesCopy => 'Copiar todos';

  @override
  String get recoveryCodesCopied => 'Códigos copiados.';

  @override
  String get recoveryCodesSaved => 'Guardé estos códigos en un lugar seguro';

  @override
  String get recoveryCodesDone => 'Listo';

  @override
  String get recoveryCodesLeaveTitle => '¿Salir sin guardar los códigos?';

  @override
  String get recoveryCodesLeaveDescription =>
      'No se volverán a mostrar. Puedes generar nuevos en Ajustes.';

  @override
  String get recoveryCodesLeave => 'Salir de todos modos';

  @override
  String get recoveryCodesStay => 'Quedarme';

  @override
  String get recoveryCodesNewToast =>
      'Nuevos códigos de recuperación generados';

  @override
  String get appCancel => 'Cancelar';

  @override
  String get sessionsTitle => 'Sesiones';

  @override
  String get sessionsDescription =>
      'Dispositivos con sesión iniciada en tu cuenta. Cierra los que no reconozcas.';

  @override
  String get sessionsThisDevice => 'Este dispositivo';

  @override
  String get sessionsActiveNow => 'En uso ahora';

  @override
  String sessionsLastActive(String date) {
    return 'Activa por última vez el $date';
  }

  @override
  String sessionsIp(String ip) {
    return 'IP $ip';
  }

  @override
  String sessionsDevice(String browser, String os) {
    return '$browser en $os';
  }

  @override
  String sessionsApp(String os) {
    return 'App Monthra en $os';
  }

  @override
  String get sessionsUnknownDevice => 'Dispositivo desconocido';

  @override
  String get sessionsRevoke => 'Cerrar sesión';

  @override
  String sessionsRevokeLabel(String device) {
    return 'Cerrar sesión en $device';
  }

  @override
  String get sessionsRevoked => 'Sesión cerrada.';

  @override
  String get sessionsRevokeOthers => 'Cerrar todas las demás sesiones';

  @override
  String get sessionsRevokeOthersTitle => '¿Cerrar todas las demás sesiones?';

  @override
  String get sessionsRevokeOthersDescription =>
      'Los demás dispositivos tendrán que iniciar sesión de nuevo. Este sigue conectado.';

  @override
  String get sessionsRevokeOthersConfirm => 'Cerrar las demás';

  @override
  String get sessionsOthersRevoked => 'Otras sesiones cerradas.';

  @override
  String get sessionsNoOthers =>
      'Ningún otro dispositivo tiene la sesión iniciada.';

  @override
  String get sessionsLoadFailed => 'No se pudieron cargar las sesiones';

  @override
  String get sessionsRevokeFailed => 'No se cerró la sesión';

  @override
  String get settingsDataTitle => 'Tus datos';

  @override
  String get settingsDataDescription =>
      'Descarga una copia de todo lo que hay en tu cuenta o elimínala.';

  @override
  String get settingsExportLabel => 'Exportar mis datos';

  @override
  String get settingsExportDescription =>
      'Un archivo ZIP con tus registros en JSON. Te avisamos por correo en cada exportación.';

  @override
  String get settingsExportOpen => 'Exportar';

  @override
  String get settingsDeleteLabel => 'Eliminar cuenta';

  @override
  String get settingsDeleteDescription =>
      'Borra la cuenta y todos sus datos. No se puede deshacer.';

  @override
  String get settingsDeleteOpen => 'Eliminar mi cuenta';

  @override
  String get exportDataTitle => 'Exportar mis datos';

  @override
  String get exportDataDescription =>
      'Descarga una copia de todo lo que guarda tu cuenta, para conservarla o llevarla a otro servicio.';

  @override
  String get exportDataContentsTitle => 'Qué contiene el archivo';

  @override
  String get exportDataIncludes =>
      'Tu perfil, cuentas, categorías, transacciones, recurrencias, presupuestos, inversiones y sus movimientos, sesiones y eventos de seguridad, en archivos JSON.';

  @override
  String get exportDataExcludes =>
      'Nunca tu contraseña, la clave de la verificación en dos pasos ni los códigos de recuperación.';

  @override
  String exportDataEmail(String email) {
    return 'Cada exportación envía un correo a $email. Puedes exportar algunas veces por hora.';
  }

  @override
  String get exportDataConfirmTitle => 'Confirma que eres tú';

  @override
  String get exportDataSubmit => 'Exportar';

  @override
  String get exportDataBusy => 'Preparando el archivo…';

  @override
  String get exportDataReadyTitle => 'Tu archivo está listo';

  @override
  String exportDataReadyDescription(String name) {
    return '$name. Guárdalo en un lugar al que solo tú accedas: contiene tus registros financieros.';
  }

  @override
  String get exportDataSave => 'Guardar archivo';

  @override
  String get fileSaved => 'Archivo guardado';

  @override
  String get fileNotSaved =>
      'El archivo no se guardó. Puedes guardarlo de nuevo sin exportar otra vez.';

  @override
  String get fileSaveFailed =>
      'No se pudo guardar el archivo. Inténtalo de nuevo.';

  @override
  String get deleteAccountTitle => 'Eliminar cuenta';

  @override
  String get deleteAccountDescription =>
      'Esto borra tu cuenta y todo lo que contiene, en todos los dispositivos.';

  @override
  String get deleteAccountWhatTitle => 'Qué ocurre';

  @override
  String get deleteAccountErased =>
      'Se borran tus cuentas, transacciones, categorías, recurrencias, presupuestos e inversiones.';

  @override
  String get deleteAccountSignedOut =>
      'Todas las sesiones terminan, en este dispositivo y en los demás.';

  @override
  String get deleteAccountKept =>
      'Solo el registro de seguridad, sin direcciones, se conserva durante su plazo de retención.';

  @override
  String deleteAccountEmail(String email) {
    return 'Enviamos una confirmación a $email.';
  }

  @override
  String get deleteAccountFinal => 'No se puede deshacer.';

  @override
  String get deleteAccountExportFirst => 'Exportar mis datos antes';

  @override
  String get deleteAccountConfirmTitle => 'Confirma que eres tú';

  @override
  String get deleteAccountSubmit => 'Eliminar cuenta';

  @override
  String get deleteAccountDialogTitle => '¿Eliminar tu cuenta para siempre?';

  @override
  String get deleteAccountDialogDescription =>
      'Tus datos se borran ahora y no se pueden recuperar.';

  @override
  String get deleteAccountDialogConfirm => 'Eliminar para siempre';

  @override
  String get authNoticeAccountDeleted =>
      'Tu cuenta y sus datos se eliminaron. Te enviamos una confirmación por correo.';

  @override
  String get recoveryCodesDownload => 'Descargar .txt';

  @override
  String get recoveryCodesFileTitle => 'Códigos de recuperación de Monthra';

  @override
  String recoveryCodesFileAccount(String email) {
    return 'Cuenta: $email';
  }

  @override
  String recoveryCodesFileCreated(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Generados el: $dateString';
  }

  @override
  String get recoveryCodesFileNote =>
      'Cada código inicia sesión una vez, en lugar de un código de la app de autenticación.';

  @override
  String get navAccounts => 'Cuentas';

  @override
  String get accountsTitle => 'Cuentas';

  @override
  String get accountsDescription =>
      'Cuentas, tarjetas, efectivo y brókeres, con su saldo de hoy.';

  @override
  String get accountsNew => 'Nueva cuenta';

  @override
  String get accountsEmptyTitle => 'Aún no hay cuentas';

  @override
  String get accountsEmptyMessage =>
      'Añade dónde está tu dinero: una cuenta, una tarjeta, efectivo o un bróker.';

  @override
  String get accountsCreateFirst => 'Crear cuenta';

  @override
  String get accountsLoadError => 'No se pudieron cargar tus cuentas';

  @override
  String get accountsLoading => 'Cargando las cuentas';

  @override
  String accountsGroupTotal(String currency) {
    return 'Total en $currency';
  }

  @override
  String accountsShowArchived(int count) {
    return 'Mostrar archivadas ($count)';
  }

  @override
  String get accountsHideArchived => 'Ocultar archivadas';

  @override
  String get accountsArchivedTitle => 'Archivadas';

  @override
  String get accountsArchived => 'Archivada';

  @override
  String get accountsImported => 'Importada';

  @override
  String accountsCardAvailable(String amount) {
    return '$amount disponible';
  }

  @override
  String accountsCardDue(int day) {
    return 'Vence el día $day';
  }

  @override
  String get accountFormEditTitle => 'Editar cuenta';

  @override
  String get accountFormNewDescription =>
      'El tipo y la moneda no se pueden cambiar después.';

  @override
  String get accountFormName => 'Nombre';

  @override
  String get accountFormType => 'Tipo';

  @override
  String get accountFormCurrency => 'Moneda';

  @override
  String get accountFormFixed =>
      'El tipo y la moneda de una cuenta no cambian.';

  @override
  String get accountFormInitialBalance => 'Saldo inicial';

  @override
  String get accountFormInitialBalanceHint =>
      'Lo que tiene hoy, antes de lo que registres aquí.';

  @override
  String get accountFormInitialBalanceEditHint =>
      'El saldo antes de las transacciones registradas aquí: cambiarlo mueve todos los saldos.';

  @override
  String get accountFormNegative => 'Saldo negativo (descubierto)';

  @override
  String get accountFormCardDebt => 'Deuda hoy';

  @override
  String get accountFormCardDebtHint =>
      'Lo que debes en la tarjeta hoy, antes de lo que registres aquí.';

  @override
  String get accountFormCardDebtEdit => 'Deuda inicial';

  @override
  String get accountFormCardDebtEditHint =>
      'Lo que debía la tarjeta antes de las transacciones registradas aquí: cambiarla mueve todas las facturas.';

  @override
  String get accountFormCardCredit => 'La tarjeta tiene saldo a favor';

  @override
  String get accountFormClosingDay => 'Día de cierre';

  @override
  String get accountFormDueDay => 'Día de vencimiento';

  @override
  String get accountFormDayHint => 'En los meses más cortos, el último día.';

  @override
  String accountFormDay(int day) {
    return 'Día $day';
  }

  @override
  String get accountFormLimit => 'Límite de crédito';

  @override
  String get accountFormLimitHint => 'Opcional.';

  @override
  String accountFormCyclePreview(String closing, String due) {
    return 'La próxima factura cierra el $closing y vence el $due.';
  }

  @override
  String get accountFormCreate => 'Crear cuenta';

  @override
  String get accountFormSave => 'Guardar cambios';

  @override
  String get accountFormCreated => 'Cuenta creada';

  @override
  String get accountFormSaved => 'Cambios guardados';

  @override
  String get accountFormLimitReached =>
      'Llegaste al límite de cuentas. Archiva o elimina una antes.';

  @override
  String get formDiscardTitle => '¿Descartar los cambios?';

  @override
  String get formDiscard => 'Descartar';

  @override
  String get formKeepEditing => 'Seguir editando';

  @override
  String get accountFormDayPlaceholder => 'Elige';

  @override
  String get accountDetailBalance => 'Saldo hoy';

  @override
  String accountDetailProjected(String amount) {
    return 'Con las transacciones futuras: $amount';
  }

  @override
  String get accountDetailEdit => 'Editar';

  @override
  String get accountDetailArchive => 'Archivar';

  @override
  String get accountDetailUnarchive => 'Desarchivar';

  @override
  String get accountDetailDelete => 'Eliminar';

  @override
  String get accountDetailArchivedToast => 'Cuenta archivada';

  @override
  String get accountDetailUnarchivedToast => 'Cuenta desarchivada';

  @override
  String get accountDetailArchivedNotice =>
      'Archivada: conserva su historial, fuera de tus listas y de nuevas transacciones.';

  @override
  String get accountDetailActionFailed => 'No se pudo cambiar la cuenta';

  @override
  String get accountDeleteTitle => '¿Eliminar esta cuenta?';

  @override
  String get accountDeleteMessage =>
      'Se elimina para siempre. Solo se puede eliminar una cuenta sin transacciones; archiva las que las tienen.';

  @override
  String get accountDeletedToast => 'Cuenta eliminada';

  @override
  String get accountInUseTitle => 'Esta cuenta tiene transacciones';

  @override
  String get accountInUseMessage =>
      'Archívala: conserva su historial y sale de tus listas.';

  @override
  String get accountUsedByRecurrence =>
      'Una transacción recurrente usa esta cuenta. Termínala o muévela a otra cuenta antes.';

  @override
  String get accountNotFoundTitle => 'Cuenta no encontrada';

  @override
  String get accountNotFoundMessage => 'Puede que se haya eliminado.';

  @override
  String get accountBackToAccounts => 'Volver a las cuentas';

  @override
  String get accountCardLimit => 'Límite de la tarjeta';

  @override
  String accountCardUsed(String amount) {
    return '$amount usado';
  }

  @override
  String accountCardOverLimit(String amount) {
    return '$amount por encima del límite';
  }

  @override
  String get accountCardNoLimit => 'Sin límite definido';

  @override
  String accountCardCycle(int closing, int due) {
    return 'Cierra el día $closing, vence el día $due';
  }

  @override
  String get invoicesTitle => 'Facturas';

  @override
  String get invoicesPrevious => 'Factura anterior';

  @override
  String get invoicesNext => 'Factura siguiente';

  @override
  String get invoicesOpen => 'Factura abierta';

  @override
  String get invoicesAround => 'Meses alrededor';

  @override
  String get invoicesLoadError => 'No se pudieron cargar las facturas';

  @override
  String get invoicesLoading => 'Cargando las facturas';

  @override
  String get invoiceStatusUpcoming => 'Próxima';

  @override
  String get invoiceStatusOpen => 'Abierta';

  @override
  String get invoiceStatusClosed => 'Cerrada';

  @override
  String get invoiceStatusPaid => 'Pagada';

  @override
  String get invoiceStatusOverdue => 'Vencida';

  @override
  String get invoiceStatusCarriedOver => 'Pasada a la siguiente';

  @override
  String get invoiceStatusUnknown => 'Otro';

  @override
  String invoiceDates(String closing, String due) {
    return 'Cierra el $closing · vence el $due';
  }

  @override
  String get invoicePreviousBalance => 'Saldo anterior';

  @override
  String get invoiceCharges => 'Compras y cargos';

  @override
  String get invoiceCredits => 'Reembolsos y créditos';

  @override
  String get invoiceTotal => 'Total de la factura';

  @override
  String invoiceScheduled(String amount) {
    return '+ $amount previsto';
  }

  @override
  String get invoicePaid => 'Pagado';

  @override
  String get invoiceRemaining => 'Por pagar';

  @override
  String get invoiceCredit => 'Crédito para la siguiente factura';

  @override
  String get invoicePay => 'Pagar factura';

  @override
  String get invoiceEntriesTitle => 'Movimientos de la factura';

  @override
  String get invoiceEntriesEmptyTitle => 'Ningún movimiento en esta factura';

  @override
  String get invoiceEntriesEmptyMessage =>
      'Las compras, los créditos y los pagos de esta factura aparecen aquí.';

  @override
  String get accountStatementTitle => 'Extracto';

  @override
  String get accountStatementOpening => 'Saldo inicial';

  @override
  String get accountStatementClosing => 'Saldo final';

  @override
  String accountStatementDayBalance(String amount) {
    return 'Saldo $amount';
  }

  @override
  String accountStatementDayBalanceSemantics(String amount) {
    return 'Saldo al final del día: $amount';
  }

  @override
  String get accountStatementEmptyMessage =>
      'Las transacciones de esta cuenta en el mes aparecen aquí.';

  @override
  String get accountStatementSeeAll => 'Ver en Transacciones';

  @override
  String get accountStatementLoading => 'Cargando el extracto';

  @override
  String get accountStatementLoadError => 'No se pudo cargar el extracto';

  @override
  String get navCategories => 'Categorías';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get categoriesDescription =>
      'Organiza tus gastos e ingresos, cada categoría con un icono y un color.';

  @override
  String categoriesCount(int count, int max) {
    return '$count de $max categorías';
  }

  @override
  String get categoriesNew => 'Nueva categoría';

  @override
  String get categoriesExpenses => 'Gastos';

  @override
  String get categoriesIncome => 'Ingresos';

  @override
  String get categoriesNoExpense => 'Ninguna categoría de gasto.';

  @override
  String get categoriesNoIncome => 'Ninguna categoría de ingreso.';

  @override
  String get categoriesEmptyTitle => 'Ninguna categoría';

  @override
  String get categoriesEmptyMessage =>
      'Crea categorías para organizar tus gastos e ingresos.';

  @override
  String get categoriesCreateFirst => 'Crear categoría';

  @override
  String get categoriesLoadError => 'No se pudieron cargar tus categorías';

  @override
  String get categoriesLoading => 'Cargando las categorías';

  @override
  String categoriesLimitReached(int max) {
    return 'Llegaste al límite de $max categorías. Elimina una para crear otra.';
  }

  @override
  String get categoryKindExpense => 'Gasto';

  @override
  String get categoryKindIncome => 'Ingreso';

  @override
  String get categoryFormNewDescription =>
      'Elige un nombre, un icono y un color.';

  @override
  String get categoryFormEditTitle => 'Editar categoría';

  @override
  String get categoryFormName => 'Nombre';

  @override
  String get categoryFormKind => 'Tipo';

  @override
  String get categoryFormKindFixed => 'El tipo de una categoría no cambia.';

  @override
  String get categoryFormIcon => 'Icono';

  @override
  String get categoryFormChangeIcon => 'Cambiar icono';

  @override
  String get categoryFormColor => 'Color';

  @override
  String get categoryFormDefaultHint =>
      'Las categorías predeterminadas siguen el idioma de la app hasta que las renombras; el nombre que les des queda igual en todos los idiomas.';

  @override
  String get categoryFormCreate => 'Crear categoría';

  @override
  String get categoryFormSave => 'Guardar';

  @override
  String get categoryFormCreated => 'Categoría creada';

  @override
  String get categoryFormSaved => 'Categoría guardada';

  @override
  String get categoryFormDelete => 'Eliminar categoría';

  @override
  String get categoryDeleteTitle => '¿Eliminar esta categoría?';

  @override
  String get categoryDeleteMessage =>
      'Se eliminará para siempre, junto con sus presupuestos de todos los meses.';

  @override
  String get categoryDeleteConfirm => 'Eliminar';

  @override
  String get categoryDeletedToast => 'Categoría eliminada';

  @override
  String get categoryReassignTitle => 'Mover los movimientos';

  @override
  String categoryReassignMessage(String name) {
    return '“$name” tiene movimientos o recurrencias. Elige la categoría que los recibirá; después “$name” se elimina con sus presupuestos.';
  }

  @override
  String get categoryReassignTarget => 'Mover a';

  @override
  String get categoryReassignPlaceholder => 'Elige una categoría';

  @override
  String get categoryReassignConfirm => 'Mover y eliminar';

  @override
  String categoryReassignNoTarget(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'income':
          'No hay otra categoría de ingreso para recibirlos. Crea una primero.',
      'other':
          'No hay otra categoría de gasto para recibirlos. Crea una primero.',
    });
    return '$_temp0';
  }

  @override
  String get categoryReassignGone =>
      'La categoría elegida ya no existe. Elige otra.';

  @override
  String get categoryIconPickerTitle => 'Elige un icono';

  @override
  String categoryIconGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'home': 'Hogar',
      'food': 'Comida y bebida',
      'transport': 'Transporte',
      'health': 'Salud y cuidado',
      'leisure': 'Ocio',
      'shopping': 'Compras',
      'work': 'Trabajo y estudios',
      'finance': 'Dinero',
      'other': 'Otros',
    });
    return '$_temp0';
  }

  @override
  String categoryIconName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'house': 'Casa',
      'sofa': 'Sofá',
      'lamp': 'Lámpara',
      'bed': 'Cama',
      'key_round': 'Llave',
      'hammer': 'Martillo',
      'wrench': 'Llave inglesa',
      'plug': 'Enchufe',
      'droplets': 'Gotas de agua',
      'flame': 'Llama',
      'wifi': 'Wi-Fi',
      'zap': 'Rayo',
      'shopping_cart': 'Carrito de compras',
      'utensils': 'Cubiertos',
      'coffee': 'Café',
      'pizza': 'Pizza',
      'apple': 'Manzana',
      'beer': 'Cerveza',
      'wine': 'Vino',
      'croissant': 'Cruasán',
      'car': 'Coche',
      'bus': 'Autobús',
      'train_front': 'Tren',
      'bike': 'Bicicleta',
      'fuel': 'Surtidor de combustible',
      'plane': 'Avión',
      'ship': 'Barco',
      'square_parking': 'Aparcamiento',
      'heart_pulse': 'Latidos',
      'pill': 'Pastilla',
      'stethoscope': 'Estetoscopio',
      'dumbbell': 'Mancuerna',
      'sparkles': 'Destellos',
      'scissors': 'Tijeras',
      'baby': 'Bebé',
      'party_popper': 'Fiesta',
      'film': 'Película',
      'music': 'Música',
      'gamepad_2': 'Mando de videojuegos',
      'ticket': 'Entrada',
      'book_open': 'Libro',
      'tv': 'Televisión',
      'palette': 'Paleta de pintura',
      'camera': 'Cámara',
      'shopping_bag': 'Bolsa de compras',
      'shirt': 'Camiseta',
      'gift': 'Regalo',
      'smartphone': 'Móvil',
      'watch': 'Reloj',
      'gem': 'Joya',
      'briefcase': 'Maletín',
      'laptop': 'Portátil',
      'graduation_cap': 'Birrete',
      'pencil': 'Lápiz',
      'building_2': 'Edificio de oficinas',
      'landmark': 'Edificio de banco',
      'wallet': 'Cartera',
      'piggy_bank': 'Hucha',
      'credit_card': 'Tarjeta de crédito',
      'banknote': 'Billete',
      'coins': 'Monedas',
      'trending_up': 'Gráfico al alza',
      'receipt': 'Recibo',
      'percent': 'Porcentaje',
      'rotate_ccw': 'Flecha de vuelta',
      'hand_heart': 'Mano con corazón',
      'circle_plus': 'Signo de más',
      'paw_print': 'Huella de pata',
      'repeat': 'Repetir',
      'circle_ellipsis': 'Puntos suspensivos',
      'tag': 'Etiqueta',
      'globe': 'Globo',
      'heart': 'Corazón',
      'star': 'Estrella',
      'users': 'Personas',
      'leaf': 'Hoja',
      'other': 'Icono',
    });
    return '$_temp0';
  }

  @override
  String categoryColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Rojo',
      'orange': 'Naranja',
      'amber': 'Ámbar',
      'brown': 'Marrón',
      'yellow': 'Amarillo',
      'lime': 'Lima',
      'green': 'Verde',
      'emerald': 'Esmeralda',
      'forest': 'Verde bosque',
      'teal': 'Verde azulado',
      'cyan': 'Cian',
      'sky': 'Azul cielo',
      'blue': 'Azul',
      'indigo': 'Índigo',
      'violet': 'Violeta',
      'purple': 'Morado',
      'fuchsia': 'Fucsia',
      'pink': 'Rosa',
      'rose': 'Frambuesa',
      'slate': 'Pizarra',
      'stone': 'Piedra',
      'gray': 'Gris',
      'other': 'Color personalizado',
    });
    return '$_temp0';
  }

  @override
  String get errorFieldOutOfRange => 'Fuera del rango permitido.';

  @override
  String get errorFieldArchived => 'Archivada: elige otra.';

  @override
  String get errorFieldKindMismatch => 'Es de otro tipo: elige otra.';

  @override
  String get tagsLabel => 'Etiquetas';

  @override
  String get tagsPlaceholder => 'Añadir etiqueta';

  @override
  String tagsHelp(int max) {
    return 'Intro o una coma la añaden. Hasta $max etiquetas.';
  }

  @override
  String tagsFull(int max) {
    return 'Límite de $max etiquetas alcanzado';
  }

  @override
  String tagsRemove(String tag) {
    return 'Quitar etiqueta $tag';
  }

  @override
  String tagsAdd(String tag) {
    return 'Añadir etiqueta $tag';
  }

  @override
  String get tagsSuggested => 'Tus etiquetas';

  @override
  String get dayToday => 'Hoy';

  @override
  String get dayYesterday => 'Ayer';

  @override
  String get dayTomorrow => 'Mañana';

  @override
  String get navTransactions => 'Transacciones';

  @override
  String get shellNewTransaction => 'Nueva transacción';

  @override
  String transactionKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Gasto',
      'income': 'Ingreso',
      'transfer': 'Transferencia',
      'other': 'Transacción',
    });
    return '$_temp0';
  }

  @override
  String transactionKindPlural(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Gastos',
      'income': 'Ingresos',
      'transfer': 'Transferencias',
      'other': 'Todas',
    });
    return '$_temp0';
  }

  @override
  String get transactionsSearch => 'Buscar en la descripción';

  @override
  String get transactionsClearSearch => 'Borrar búsqueda';

  @override
  String get transactionsFilters => 'Filtros';

  @override
  String transactionsFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros, $count activos',
      one: 'Filtros, 1 activo',
      zero: 'Filtros',
    );
    return '$_temp0';
  }

  @override
  String get transactionsFilterKind => 'Tipo';

  @override
  String get transactionsFilterAccount => 'Cuenta';

  @override
  String get transactionsFilterAnyAccount => 'Cualquier cuenta';

  @override
  String get transactionsFilterCategory => 'Categoría';

  @override
  String get transactionsFilterAnyCategory => 'Cualquier categoría';

  @override
  String get transactionsFilterNoCategory =>
      'Las transferencias no tienen categoría.';

  @override
  String get transactionsFilterTag => 'Etiqueta';

  @override
  String get transactionsFilterAnyTag => 'Cualquier etiqueta';

  @override
  String transactionsFilterArchived(String name) {
    return '$name (archivada)';
  }

  @override
  String get transactionsFiltersApply => 'Mostrar resultados';

  @override
  String get transactionsFiltersClear => 'Borrar filtros';

  @override
  String transactionsFilterRemove(String filter) {
    return 'Quitar filtro: $filter';
  }

  @override
  String transactionsSearchChip(String text) {
    return '«$text»';
  }

  @override
  String get transactionsLoading => 'Cargando transacciones';

  @override
  String get transactionsLoadError => 'No se pudieron cargar las transacciones';

  @override
  String get transactionsLoadMore => 'Cargar más';

  @override
  String get transactionsLoadMoreError =>
      'No se pudieron cargar más transacciones.';

  @override
  String transactionsEmptyTitle(String month) {
    return 'Nada en $month';
  }

  @override
  String get transactionsEmptyMessage =>
      'Registra un gasto, un ingreso o una transferencia y aparecerá aquí.';

  @override
  String get transactionsNoMatchTitle => 'Sin resultados';

  @override
  String get transactionsNoMatchMessage =>
      'Cambia o borra los filtros, o mira otro mes.';

  @override
  String get transactionsNoAccountsTitle => 'Crea una cuenta primero';

  @override
  String get transactionsNoAccountsMessage =>
      'Toda transacción pertenece a una cuenta o billetera.';

  @override
  String get transactionsScheduled => 'Programada';

  @override
  String transactionsTransferRoute(String from, String to) {
    return '$from → $to';
  }

  @override
  String transactionsInstallmentShort(int number, int count) {
    return '$number/$count';
  }

  @override
  String get transactionsRepeats => 'Recurrente';

  @override
  String transactionsReceived(String amount) {
    return '$amount recibidos';
  }

  @override
  String transactionsSent(String amount) {
    return '$amount enviados';
  }

  @override
  String transactionsInvoiceChip(String month) {
    return 'Factura $month';
  }

  @override
  String transactionsInvoiceEmptyTitle(String month) {
    return 'Nada en la factura de $month';
  }

  @override
  String get transactionsUncategorized => 'Sin categoría';

  @override
  String get transactionsUnknownAccount => 'Cuenta eliminada';

  @override
  String get transactionFormEditTitle => 'Editar transacción';

  @override
  String get transactionFormKind => 'Tipo';

  @override
  String get transactionFormAmount => 'Importe';

  @override
  String get transactionFormTotal => 'Importe total';

  @override
  String get transactionFormDescription => 'Descripción';

  @override
  String get transactionFormDescriptionHint => 'Opcional. Qué fue, dónde.';

  @override
  String get transactionFormCategory => 'Categoría';

  @override
  String get transactionFormCategoryPlaceholder => 'Elige una categoría';

  @override
  String get transactionFormNoCategories =>
      'Aún no tienes categorías de este tipo.';

  @override
  String get transactionFormManageCategories => 'Gestionar categorías';

  @override
  String get transactionFormAccount => 'Cuenta';

  @override
  String get transactionFormFromAccount => 'Desde';

  @override
  String get transactionFormToAccount => 'A';

  @override
  String get transactionFormAccountPlaceholder => 'Elige una cuenta';

  @override
  String get transactionFormSameAccount => 'Elige otra cuenta.';

  @override
  String get transactionFormToAmount => 'Importe recibido';

  @override
  String get transactionFormToAmountHint =>
      'Las cuentas usan monedas distintas: indica cuánto llegó.';

  @override
  String get transactionFormDate => 'Fecha';

  @override
  String get transactionFormInstallments => 'Cuotas';

  @override
  String get transactionFormInstallmentsOne => 'En un pago';

  @override
  String transactionFormInstallmentsCount(int count) {
    return '$count cuotas';
  }

  @override
  String transactionFormPlanEven(int count, String each) {
    return '$count cuotas de $each';
  }

  @override
  String transactionFormPlanUneven(String first, int rest, String each) {
    return 'La 1.ª de $first y $rest más de $each';
  }

  @override
  String transactionFormPlanLast(String date) {
    return 'La última el $date.';
  }

  @override
  String get transactionFormPlanTooSmall =>
      'El importe necesita al menos un céntimo por cuota.';

  @override
  String get transactionFormInvoice => 'Factura';

  @override
  String get transactionFormFirstInvoice => 'Primera factura';

  @override
  String get transactionFormInvoiceHint =>
      'Elegida por la fecha. Cámbiala si el banco la puso en otra.';

  @override
  String get transactionFormToInvoice => 'Factura pagada';

  @override
  String get transactionFormToInvoiceHint =>
      'La última cerrada hasta la fecha, salvo que elijas otra.';

  @override
  String transactionFormInstallmentOf(int number, int count) {
    return 'Cuota $number de $count';
  }

  @override
  String get transactionFormInstallmentHint =>
      'Al guardar, eliges qué cuotas cambian.';

  @override
  String get transactionFormRecurring => 'Transacción recurrente';

  @override
  String get transactionFormRecurringHint =>
      'Al guardar, eliges qué repeticiones cambian.';

  @override
  String get transactionFormImported =>
      'Importada de tu banco: el importe y la fecha quedan como los envió el banco.';

  @override
  String get transactionFormKindFixed =>
      'El tipo de una transacción no cambia.';

  @override
  String get transactionFormCreate => 'Añadir transacción';

  @override
  String get transactionFormSave => 'Guardar';

  @override
  String get transactionFormDelete => 'Eliminar transacción';

  @override
  String get transactionFormNoAccounts =>
      'Crea una cuenta para registrar transacciones en ella.';

  @override
  String get transactionCreated => 'Transacción añadida';

  @override
  String transactionCreatedInstallments(int count) {
    return 'Compra añadida en $count cuotas';
  }

  @override
  String get transactionSaved => 'Transacción guardada';

  @override
  String get transactionDeleted => 'Transacción eliminada';

  @override
  String get transactionDeleteTitle => '¿Eliminar esta transacción?';

  @override
  String get transactionDeleteMessage =>
      'Los saldos y las facturas se recalculan sin ella.';

  @override
  String get transactionDeleteConfirm => 'Eliminar';

  @override
  String get transactionScopeEditTitle => '¿Cuáles cambian?';

  @override
  String get transactionScopeDeleteTitle => '¿Cuáles eliminar?';

  @override
  String transactionScopeInstallment(int number, int count) {
    return 'Esta es la cuota $number de $count.';
  }

  @override
  String get transactionScopeRecurring => 'Esta transacción se repite.';

  @override
  String get transactionScopeAccountMoves =>
      'Una compra en cuotas queda en una sola cuenta: cambiar la cuenta cambia todas las cuotas.';

  @override
  String transactionScope(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'this': 'Solo esta',
      'future': 'Esta y las siguientes',
      'all': 'Todas',
      'other': 'Solo esta',
    });
    return '$_temp0';
  }

  @override
  String get navRecurrences => 'Recurrencias';

  @override
  String get recurrencesTitle => 'Recurrencias';

  @override
  String get recurrencesDescription =>
      'Alquiler, salario, suscripciones: lo que se repite se registra solo en su día.';

  @override
  String get recurrencesNew => 'Nueva recurrencia';

  @override
  String get recurrencesEmptyTitle => 'Ninguna recurrencia';

  @override
  String get recurrencesEmptyMessage =>
      'Añade una transacción que se repite, como el alquiler o el salario, y cada una se registra en su día.';

  @override
  String recurrencesLimitReached(int max) {
    return 'Llegaste al límite de $max recurrencias, contando las finalizadas. Elimina una para crear otra.';
  }

  @override
  String get recurrencesLoadError => 'No se pudieron cargar las recurrencias';

  @override
  String recurrencesSection(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Gastos',
      'income': 'Ingresos',
      'transfer': 'Transferencias',
      'other': 'Otras',
    });
    return '$_temp0';
  }

  @override
  String get recurrencesEndedSection => 'Finalizadas';

  @override
  String get recurrencesTotalsExpense => 'Gastos recurrentes';

  @override
  String get recurrencesTotalsIncome => 'Ingresos recurrentes';

  @override
  String recurrencesPerMonth(String amount) {
    return '$amount al mes';
  }

  @override
  String recurrencesPerMonthSemantics(String amount) {
    return 'Cerca de $amount al mes';
  }

  @override
  String get recurrencesTotalsHint => 'Promedio mensual de las activas.';

  @override
  String recurrencesUpcomingTitle(int days) {
    return 'Próximos $days días';
  }

  @override
  String recurrencesUpcomingEmpty(int days) {
    return 'Nada previsto en los próximos $days días.';
  }

  @override
  String recurrencesUpcomingShowAll(int count) {
    return 'Mostrar todas ($count)';
  }

  @override
  String get recurrencesProjected => 'Prevista';

  @override
  String recurrencesNext(String date) {
    return 'Próxima: $date';
  }

  @override
  String get recurrencesEnded => 'Finalizada';

  @override
  String recurrencesEndedOn(String date) {
    return 'Finalizada el $date';
  }

  @override
  String recurrenceTransferTitle(String account) {
    return 'Transferencia a $account';
  }

  @override
  String recurrenceEveryDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count días',
      one: 'Todos los días',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count semanas',
      one: 'Todas las semanas',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses',
      one: 'Todos los meses',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count años',
      one: 'Todos los años',
    );
    return '$_temp0';
  }

  @override
  String recurrenceOnDay(int day) {
    return 'día $day';
  }

  @override
  String recurrenceFrequency(String frequency) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'daily': 'Diaria',
      'weekly': 'Semanal',
      'monthly': 'Mensual',
      'yearly': 'Anual',
      'other': 'Otra',
    });
    return '$_temp0';
  }

  @override
  String recurrenceUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semanas',
      one: 'semana',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meses',
      one: 'mes',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'años',
      one: 'año',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceEdit => 'Editar';

  @override
  String get recurrenceStop => 'Finalizar';

  @override
  String get recurrenceStopTitle => '¿Finalizar esta recurrencia?';

  @override
  String get recurrenceStopMessage =>
      'Desde mañana no se registra nada nuevo; lo ya registrado se queda. Puedes retomarla editando el final.';

  @override
  String get recurrenceStoppedToast => 'Recurrencia finalizada';

  @override
  String get recurrenceDelete => 'Eliminar';

  @override
  String get recurrenceDeleteTitle => '¿Eliminar esta recurrencia?';

  @override
  String get recurrenceDeleteMessage =>
      'Sale de tu lista y no registra nada más. Las transacciones que ya registró se quedan.';

  @override
  String get recurrenceDeletedToast => 'Recurrencia eliminada';

  @override
  String get recurrenceActionFailed => 'No se pudo cambiar la recurrencia';

  @override
  String get recurrenceCreatedToast => 'Recurrencia creada';

  @override
  String get recurrenceSavedToast => 'Recurrencia guardada';

  @override
  String get recurrenceDetailRule => 'Se repite';

  @override
  String get recurrenceDetailStart => 'Inicio';

  @override
  String get recurrenceDetailEnd => 'Fin';

  @override
  String get recurrenceDetailNoEnd => 'Sin fin';

  @override
  String get recurrenceDetailNext => 'Próxima';

  @override
  String get recurrenceDetailUpcoming => 'Próximas ocurrencias';

  @override
  String get recurrenceDetailUpcomingEmpty =>
      'Ninguna ocurrencia en el próximo año.';

  @override
  String get recurrenceDetailCreated => 'Ya registradas';

  @override
  String get recurrenceDetailCreatedEmpty => 'Nada registrado todavía.';

  @override
  String get recurrenceNotFoundTitle => 'Recurrencia no encontrada';

  @override
  String get recurrenceNotFoundMessage => 'Puede que se haya eliminado.';

  @override
  String get transactionFormRepeat => 'Repetir';

  @override
  String get transactionFormRepeatHint =>
      'Se registra sola en cada día de la regla.';

  @override
  String get transactionFormStartsOn => 'Empieza el';

  @override
  String get transactionFormNextOccurrence => 'Próxima ocurrencia';

  @override
  String get transactionFormFrequency => 'Frecuencia';

  @override
  String get transactionFormEvery => 'Cada';

  @override
  String get transactionFormEnds => 'Termina';

  @override
  String transactionFormEnd(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'never': 'Nunca',
      'onDay': 'En una fecha',
      'afterCount': 'Tras un número de veces',
      'other': 'Nunca',
    });
    return '$_temp0';
  }

  @override
  String get transactionFormEndDate => 'Último día';

  @override
  String get transactionFormCount => 'Número de veces';

  @override
  String get transactionFormEndBeforeStart =>
      'El último día no puede ser antes del inicio.';

  @override
  String transactionFormRulePreview(String dates) {
    return 'Próximas: $dates';
  }

  @override
  String transactionFormRuleLast(String date) {
    return 'La última el $date';
  }

  @override
  String get transactionFormRuleNone =>
      'No queda ninguna ocurrencia con estas opciones.';

  @override
  String get transactionFormShortMonths =>
      'En los meses más cortos, el último día.';

  @override
  String transactionFormAfterLast(String date) {
    return 'Elige un día después del $date, la última registrada.';
  }

  @override
  String get transactionFormRecurrenceHint =>
      'Los cambios valen para las próximas ocurrencias; las ya registradas quedan como están.';

  @override
  String get transactionFormRecurrenceEnded =>
      'Esta recurrencia terminó. Elige un último día posterior, o Nunca, para retomarla.';

  @override
  String get transactionFormEditRecurrence => 'Editar recurrencia';

  @override
  String get transactionFormCreateRecurrence => 'Añadir recurrencia';

  @override
  String get transactionFormSeeRecurrence => 'Ver recurrencia';

  @override
  String get navBudgets => 'Presupuestos';

  @override
  String get budgetsTitle => 'Presupuestos';

  @override
  String get budgetsDescription =>
      'Un límite mensual para cada categoría de gasto, con un aviso antes de que se agote.';

  @override
  String get budgetsNew => 'Nuevo presupuesto';

  @override
  String get budgetsScopeCurrent =>
      'Los cambios valen para este mes y los siguientes.';

  @override
  String budgetsScopePast(String month) {
    return 'Los cambios valen solo para $month.';
  }

  @override
  String budgetsScopeProjected(String month) {
    return 'Proyección: los presupuestos de $month se copian cuando empiece este mes.';
  }

  @override
  String budgetsEmptyTitle(String month) {
    return 'Ningún presupuesto en $month';
  }

  @override
  String get budgetsEmptyMessage =>
      'Define un límite para una categoría y mira cuánto de él usan los gastos del mes.';

  @override
  String get budgetsEmptyProjectedTitle => 'Nada que copiar todavía';

  @override
  String budgetsEmptyProjectedMessage(String month) {
    return 'Los presupuestos creados en $month pasan a los meses siguientes.';
  }

  @override
  String get budgetsAllBudgeted =>
      'Todas las categorías de gasto ya tienen presupuesto este mes.';

  @override
  String get budgetsLoadError => 'No se pudieron cargar tus presupuestos';

  @override
  String get budgetsLoading => 'Cargando los presupuestos';

  @override
  String get budgetsTotal => 'Total';

  @override
  String budgetsSpentOf(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String budgetsRemaining(String amount) {
    return 'Quedan $amount';
  }

  @override
  String budgetsOver(String amount) {
    return '$amount por encima del límite';
  }

  @override
  String budgetsScheduled(String amount) {
    return '+ $amount previsto';
  }

  @override
  String get budgetStatusWarning => 'Cerca del límite';

  @override
  String get budgetStatusExceeded => 'Por encima del límite';

  @override
  String get budgetsCategoryGone => 'Categoría eliminada';

  @override
  String get budgetSeeTransactions => 'Ver movimientos';

  @override
  String get budgetFormEditTitle => 'Editar presupuesto';

  @override
  String budgetFormMonth(String month) {
    return 'Para $month.';
  }

  @override
  String get budgetFormCategory => 'Categoría';

  @override
  String get budgetFormCategoryPlaceholder => 'Elige una categoría de gasto';

  @override
  String get budgetFormCurrency => 'Moneda';

  @override
  String get budgetFormCurrencyHint =>
      'Solo cuentan los gastos en esta moneda.';

  @override
  String get budgetFormLimit => 'Límite del mes';

  @override
  String get budgetFormWarnAt => 'Avisar al';

  @override
  String get budgetFormWarnAtHint =>
      'Desde esta parte del límite el presupuesto queda “Cerca del límite”, y se envía un correo si las alertas de presupuesto están activadas.';

  @override
  String budgetFormWarnAtOption(String percent) {
    return '$percent del límite';
  }

  @override
  String get budgetFormCreate => 'Crear presupuesto';

  @override
  String get budgetFormSave => 'Guardar';

  @override
  String get budgetFormDelete => 'Eliminar presupuesto';

  @override
  String get budgetDeleteTitle => '¿Eliminar este presupuesto?';

  @override
  String get budgetDeleteMessageCurrent =>
      'Sale de este mes y de los siguientes. Los gastos se quedan.';

  @override
  String budgetDeleteMessagePast(String month) {
    return 'Sale solo de $month. Los gastos se quedan.';
  }

  @override
  String get budgetDeleteConfirm => 'Eliminar';

  @override
  String get budgetCreatedToast => 'Presupuesto creado';

  @override
  String get budgetSavedToast => 'Presupuesto guardado';

  @override
  String get budgetDeletedToast => 'Presupuesto eliminado';

  @override
  String get budgetExists =>
      'Esta categoría ya tiene presupuesto este mes. Cambia su límite.';

  @override
  String get budgetGone => 'Este presupuesto ya no existe.';

  @override
  String get dashboardBudgetsTitle => 'Presupuestos en alerta';

  @override
  String get dashboardBudgetsSeeAll => 'Ver todos';

  @override
  String get navInvestments => 'Inversiones';

  @override
  String get investmentsTitle => 'Inversiones';

  @override
  String get investmentsDescription =>
      'Tu cartera por tipo, con lo que aportaste y lo que rindió.';

  @override
  String get investmentsNew => 'Nueva inversión';

  @override
  String get investmentsLoadError => 'No se pudieron cargar tus inversiones.';

  @override
  String get investmentsEmptyTitle => 'Aún no hay inversiones';

  @override
  String get investmentsEmptyMessage =>
      'Agrega una acción, un fondo, un plazo fijo u otra inversión y registra compras, ventas, rendimientos y cotizaciones.';

  @override
  String get investmentsLimitReached =>
      'Llegaste al límite de 200 inversiones. Elimina una para agregar otra.';

  @override
  String get investmentsValue => 'Valor actual';

  @override
  String get investmentsContributed => 'Total aportado';

  @override
  String get investmentsReturn => 'Rentabilidad';

  @override
  String get investmentsIncome => 'Rendimientos';

  @override
  String get investmentsAllocationOthers => 'Otros';

  @override
  String get investmentTypeFixedIncome => 'Renta fija';

  @override
  String get investmentTypeStock => 'Acciones';

  @override
  String get investmentTypeRealEstateFund => 'Fondos inmobiliarios';

  @override
  String get investmentTypeEtf => 'ETF';

  @override
  String get investmentTypeCrypto => 'Cripto';

  @override
  String get investmentTypeFund => 'Fondos';

  @override
  String get investmentTypePension => 'Previsión';

  @override
  String get investmentTypeOther => 'Otros';

  @override
  String get investmentModeUnits => 'Por unidades';

  @override
  String get investmentModeValue => 'Por valor';

  @override
  String get investmentClosed => 'Posición cerrada';

  @override
  String investmentUnitsAt(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String investmentUnits(String quantity) {
    return '$quantity unidades';
  }

  @override
  String investmentValuedOn(String day) {
    return 'Valor del $day';
  }

  @override
  String get investmentNoValuation => 'Sin valoración aún';

  @override
  String get investmentNoQuote => 'Sin cotización aún';

  @override
  String get investmentNotFoundTitle => 'Inversión no encontrada';

  @override
  String get investmentNotFoundMessage => 'Puede que se haya eliminado.';

  @override
  String get investmentUpdateQuote => 'Actualizar cotización';

  @override
  String get investmentUpdateValue => 'Actualizar valor';

  @override
  String get investmentEdit => 'Editar';

  @override
  String get investmentInvested => 'Costo de la posición';

  @override
  String get investmentQuantity => 'Unidades';

  @override
  String get investmentAveragePrice => 'Precio promedio';

  @override
  String get investmentLastQuote => 'Última cotización';

  @override
  String investmentQuoteOn(String price, String day) {
    return '$price el $day';
  }

  @override
  String get investmentLastValuation => 'Última valoración';

  @override
  String get investmentUnrealizedGain => 'Ganancia no realizada';

  @override
  String get investmentRealizedGain => 'Ganancia realizada';

  @override
  String get investmentFees => 'Comisiones';

  @override
  String get investmentFormEditTitle => 'Editar inversión';

  @override
  String get investmentFormDescription =>
      'Después de crearla, registra los movimientos en su página.';

  @override
  String get investmentFormName => 'Nombre';

  @override
  String get investmentFormNamePlaceholder =>
      'ej.: Petrobras, plazo fijo Banco X';

  @override
  String get investmentFormType => 'Tipo';

  @override
  String get investmentFormTypePlaceholder => 'Elige un tipo';

  @override
  String get investmentFormMode => 'Seguimiento';

  @override
  String get investmentFormModeUnitsHint =>
      'Cantidades a un precio unitario, como en la nota del bróker.';

  @override
  String get investmentFormModeValueHint =>
      'Solo por el valor, como en el extracto del banco.';

  @override
  String get investmentFormCurrency => 'Moneda';

  @override
  String get investmentFormFixedHint =>
      'El modo de seguimiento y la moneda no cambian después.';

  @override
  String investmentFormFixed(String mode, String currency) {
    return '$mode · $currency. El modo y la moneda no cambian después de crearlo.';
  }

  @override
  String get investmentFormTicker => 'Código (opcional)';

  @override
  String get investmentFormTickerPlaceholder => 'ej.: PETR4';

  @override
  String get investmentFormTickerHint => 'Letras, números, puntos y guiones.';

  @override
  String get investmentTickerInvalid =>
      'Usa letras, números, puntos y guiones, empezando por letra o número.';

  @override
  String get investmentFormAccount => 'Cuenta (opcional)';

  @override
  String get investmentFormAccountHint =>
      'Solo para agrupar: los movimientos no cambian su saldo.';

  @override
  String get investmentFormNoAccount => 'Ninguna cuenta';

  @override
  String get investmentAccountCurrencyMismatch =>
      'Elige una cuenta en la moneda de la inversión.';

  @override
  String get investmentFormCreate => 'Crear inversión';

  @override
  String get investmentFormSave => 'Guardar';

  @override
  String get investmentFormDelete => 'Eliminar inversión';

  @override
  String get investmentDeleteTitle => '¿Eliminar esta inversión?';

  @override
  String get investmentDeleteMessage =>
      'Todos sus movimientos se van también, y sus rendimientos salen de tus ingresos.';

  @override
  String get investmentDeleteConfirm => 'Eliminar';

  @override
  String get investmentCreatedToast => 'Inversión creada.';

  @override
  String get investmentSavedToast => 'Inversión guardada.';

  @override
  String get investmentDeletedToast => 'Inversión eliminada.';

  @override
  String get investmentGone => 'Esa inversión ya no existe.';

  @override
  String get movementsTitle => 'Movimientos';

  @override
  String get movementsNew => 'Nuevo movimiento';

  @override
  String get movementsFilter => 'Tipo';

  @override
  String get movementsFilterAll => 'Todos los tipos';

  @override
  String get movementsEmpty =>
      'Aún no hay movimientos. Registra una compra o una valoración para empezar.';

  @override
  String get movementsEmptyFiltered => 'No hay movimientos de este tipo.';

  @override
  String get movementsLoadError => 'No se pudieron cargar los movimientos.';

  @override
  String get movementsLoadMoreError => 'No se pudieron cargar más movimientos.';

  @override
  String get movementTypeBuy => 'Compra';

  @override
  String get movementTypeSell => 'Venta';

  @override
  String get movementTypeIncome => 'Rendimiento';

  @override
  String get movementTypeFee => 'Comisión';

  @override
  String get movementTypeQuote => 'Cotización';

  @override
  String get movementTypeValuation => 'Valoración';

  @override
  String get movementTypeUnknown => 'Movimiento';

  @override
  String movementUnitsAt(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String movementFees(String amount) {
    return 'comisiones $amount';
  }

  @override
  String get movementHintBuy => 'Dinero aportado. No sale de ninguna cuenta.';

  @override
  String get movementHintSell =>
      'Dinero retirado, con la ganancia o pérdida que dio.';

  @override
  String get movementHintIncome =>
      'Dividendos o intereses: cuentan como ingreso del mes.';

  @override
  String get movementHintFee =>
      'Una comisión de custodia o administración, que reduce la rentabilidad.';

  @override
  String get movementHintQuote =>
      'El precio de una unidad ese día: actualiza el valor actual.';

  @override
  String get movementHintValuation =>
      'Lo que muestra el extracto ese día: actualiza el valor actual.';

  @override
  String movementFormEditTitle(String type) {
    return 'Editar $type';
  }

  @override
  String get movementFormType => 'Tipo';

  @override
  String get movementFormDate => 'Fecha';

  @override
  String get movementFormDateFuture => 'Elige hoy o un día anterior.';

  @override
  String get movementFormQuantity => 'Cantidad';

  @override
  String movementFormHeld(String quantity) {
    return 'Tienes $quantity.';
  }

  @override
  String movementFormUnitPrice(String currency) {
    return 'Precio unitario ($currency)';
  }

  @override
  String movementFormQuote(String currency) {
    return 'Cotización de la unidad ($currency)';
  }

  @override
  String movementFormTotal(String total) {
    return 'Total: $total';
  }

  @override
  String movementFormTotalWithFees(String total, String net) {
    return 'Total: $total · con comisiones: $net';
  }

  @override
  String get movementFormTotalPending =>
      'Escribe la cantidad y el precio unitario para ver el total.';

  @override
  String get movementFormAmountBuy => 'Valor aportado';

  @override
  String get movementFormAmountSell => 'Valor retirado';

  @override
  String get movementFormAmountIncome => 'Valor recibido';

  @override
  String get movementFormAmountFee => 'Valor de la comisión';

  @override
  String get movementFormAmountValuation => 'Valor actual';

  @override
  String get movementFormValueHint =>
      'El valor de toda la posición ese día, que puede ser cero.';

  @override
  String get movementFormFees => 'Comisiones (opcional)';

  @override
  String get movementFormFeesHint =>
      'Corretaje y otros costos de esta operación.';

  @override
  String get movementFormCategory => 'Categoría de ingreso';

  @override
  String get movementFormCategoryHint =>
      'El rendimiento aparece en esta categoría en el panel.';

  @override
  String get movementFormCategoryPlaceholder => 'Elige una categoría';

  @override
  String get movementFormCreate => 'Registrar';

  @override
  String get movementFormSave => 'Guardar';

  @override
  String get movementFormDelete => 'Eliminar movimiento';

  @override
  String movementExceedsPosition(String quantity) {
    return 'Más de lo que tenías ese día. Hoy tienes $quantity.';
  }

  @override
  String get movementExceedsPositionUnknown => 'Más de lo que tenías ese día.';

  @override
  String get movementDeleteUncovers =>
      'Una venta posterior superaría la posición. Cambia o elimina esa venta antes.';

  @override
  String get movementLimitReached =>
      'Esta inversión llegó al límite de 5000 movimientos.';

  @override
  String get movementDeleteTitle => '¿Eliminar este movimiento?';

  @override
  String get movementDeleteMessage => 'La posición se recalcula sin él.';

  @override
  String get movementDeleteConfirm => 'Eliminar';

  @override
  String get movementCreatedToast => 'Movimiento registrado.';

  @override
  String get movementSavedToast => 'Movimiento guardado.';

  @override
  String get movementDeletedToast => 'Movimiento eliminado.';

  @override
  String get movementGone => 'Ese movimiento ya no existe.';

  @override
  String get assistantsTitle => 'Asistentes';

  @override
  String get assistantsDescription =>
      'Asistentes de IA que leen tus finanzas. Cambiar la contraseña los desconecta a todos.';

  @override
  String get assistantsScopeRead =>
      'Ver tus finanzas: cuentas, transacciones, presupuestos e inversiones. No cambia nada.';

  @override
  String assistantsScopeUnknown(String scope) {
    return 'Otro permiso: $scope';
  }

  @override
  String get assistantsPaused => 'En pausa';

  @override
  String get assistantsNeverUsed => 'Aún no ha leído nada';

  @override
  String assistantsLastUsed(String date) {
    return 'Último uso: $date';
  }

  @override
  String get assistantsPause => 'Pausar';

  @override
  String assistantsPauseLabel(String name) {
    return 'Pausar $name';
  }

  @override
  String get assistantsResume => 'Reanudar';

  @override
  String assistantsResumeLabel(String name) {
    return 'Reanudar $name';
  }

  @override
  String get assistantsDisconnect => 'Desconectar';

  @override
  String assistantsDisconnectLabel(String name) {
    return 'Desconectar $name';
  }

  @override
  String assistantsDisconnectTitle(String name) {
    return '¿Desconectar $name?';
  }

  @override
  String get assistantsDisconnectDescription =>
      'El acceso termina ahora. Para volver a usarlo, conéctalo de nuevo desde el asistente.';

  @override
  String assistantsPausedToast(String name) {
    return '$name está en pausa.';
  }

  @override
  String assistantsResumedToast(String name) {
    return '$name puede leer de nuevo.';
  }

  @override
  String assistantsDisconnectedToast(String name) {
    return '$name se desconectó.';
  }

  @override
  String assistantsGone(String name) {
    return '$name ya se había desconectado.';
  }

  @override
  String assistantsChangeFailed(String name) {
    return 'Nada cambió en $name';
  }

  @override
  String get assistantsLoadFailed => 'No se pudieron cargar los asistentes';

  @override
  String get assistantsConnectTitle => 'Conectar un asistente';

  @override
  String get assistantsConnectHelp =>
      'En Claude o ChatGPT, agrega un conector personalizado con esta dirección. Volverás aquí para autorizarlo.';

  @override
  String get assistantsCopyAddress => 'Copiar dirección';

  @override
  String get assistantsAddressCopied => 'Dirección copiada.';

  @override
  String get connectAssistantLoadingTitle => 'Conectar un asistente';

  @override
  String connectAssistantTitle(String name) {
    return '¿Conectar $name a Monthra?';
  }

  @override
  String get connectAssistantSubtitle =>
      'Continúa solo si empezaste tú esta conexión.';

  @override
  String connectAssistantHost(String host) {
    return 'Dominio verificado: $host';
  }

  @override
  String connectAssistantAccount(String email) {
    return 'Cuenta: $email';
  }

  @override
  String connectAssistantSharing(String name) {
    return 'Lo que $name consulte se envía a la empresa responsable de él.';
  }

  @override
  String get connectAssistantControl =>
      'Puedes pausarlo o desconectarlo cuando quieras, en Ajustes.';

  @override
  String get connectAssistantApprove => 'Conectar';

  @override
  String get connectAssistantDeny => 'No conectar';

  @override
  String connectAssistantDoneTitle(String name) {
    return '$name está conectado';
  }

  @override
  String get connectAssistantDeniedTitle => 'No se conectó nada';

  @override
  String connectAssistantLeaving(String name) {
    return 'Te llevamos de vuelta a $name. Si no pasa nada, usa el botón.';
  }

  @override
  String connectAssistantReturn(String name) {
    return 'Volver a $name';
  }

  @override
  String get connectAssistantGoneTitle => 'Esta solicitud ya no es válida';

  @override
  String get connectAssistantGone =>
      'Caducó, ya se respondió o se abrió con otra cuenta. Empieza de nuevo desde el asistente.';

  @override
  String get connectAssistantRefusedTitle => 'No se pudo conectar';

  @override
  String get connectAssistantUnavailable =>
      'El asistente no respondió a la verificación. Inténtalo de nuevo en unos minutos.';

  @override
  String get connectAssistantUnknownClient =>
      'Monthra no reconoce este asistente. Hoy funcionan Claude y ChatGPT.';

  @override
  String get connectAssistantInvalid =>
      'La solicitud del asistente llegó incompleta. Empieza de nuevo desde él.';

  @override
  String get connectAssistantFullTitle => 'Límite de asistentes alcanzado';

  @override
  String get connectAssistantFull =>
      'Desconecta uno en Ajustes y empieza de nuevo desde el asistente.';

  @override
  String get connectAssistantHome => 'Ir al panel';
}
