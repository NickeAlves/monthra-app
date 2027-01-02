// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get preferencesLanguage => 'Idioma';

  @override
  String get preferencesTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get authTagline => 'Suas finanças, mês a mês.';

  @override
  String get authSignInTitle => 'Entrar';

  @override
  String get authSignInSubtitle => 'Que bom ver você de novo.';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Senha';

  @override
  String get authNewPasswordHint => 'Pelo menos 10 caracteres.';

  @override
  String get authShowPassword => 'Mostrar senha';

  @override
  String get authHidePassword => 'Ocultar senha';

  @override
  String get authForgotPasswordLink => 'Esqueceu a senha?';

  @override
  String get authSignInButton => 'Entrar';

  @override
  String get authNoAccount => 'Ainda não tem conta?';

  @override
  String get authCreateAccountLink => 'Criar conta';

  @override
  String get authHaveAccount => 'Já tem conta?';

  @override
  String get authNoticeSessionExpired => 'Sua sessão terminou. Entre de novo.';

  @override
  String get authNoticePasswordReset =>
      'Senha alterada. Entre com a nova senha.';

  @override
  String get authNoticeMfaExpired => 'A verificação expirou. Entre de novo.';

  @override
  String get authEmailNotVerified =>
      'Confirme seu e-mail antes de entrar. O link está na sua caixa de entrada.';

  @override
  String get authResendVerification => 'Reenviar e-mail';

  @override
  String authResendIn(int seconds) {
    return 'Reenviar em $seconds s';
  }

  @override
  String authVerificationSent(String email) {
    return 'Enviamos um novo link para $email.';
  }

  @override
  String get authMfaTitle => 'Verificação em duas etapas';

  @override
  String get authMfaSubtitle =>
      'Digite o código de 6 dígitos do seu app autenticador.';

  @override
  String get authMfaCodeLabel => 'Código';

  @override
  String get authMfaRecoverySubtitle =>
      'Digite um dos seus códigos de recuperação. Cada um funciona uma vez.';

  @override
  String get authMfaRecoveryLabel => 'Código de recuperação';

  @override
  String get authMfaUseRecovery => 'Usar um código de recuperação';

  @override
  String get authMfaUseApp => 'Usar o app autenticador';

  @override
  String get authMfaVerifyButton => 'Verificar';

  @override
  String get authBackToSignIn => 'Voltar para entrar';

  @override
  String get authRegisterTitle => 'Crie sua conta';

  @override
  String get authRegisterSubtitle =>
      'Gastos, entradas e investimentos num só lugar.';

  @override
  String get authNameLabel => 'Nome';

  @override
  String get authRegisterButton => 'Criar conta';

  @override
  String get authCheckInboxTitle => 'Confira sua caixa de entrada';

  @override
  String authCheckInboxMessage(String email) {
    return 'Enviamos um link de confirmação para $email. Ele vale por 30 minutos. Se não chegar, confira o spam.';
  }

  @override
  String get authForgotTitle => 'Redefinir a senha';

  @override
  String get authForgotSubtitle =>
      'Digite o e-mail da sua conta e enviaremos um link.';

  @override
  String get authForgotButton => 'Enviar link';

  @override
  String authForgotSentMessage(String email) {
    return 'Se houver uma conta para $email, o link de redefinição chega em instantes. Ele vale por 15 minutos.';
  }

  @override
  String get authResetTitle => 'Escolha uma nova senha';

  @override
  String get authResetSubtitle => 'Todos os aparelhos serão desconectados.';

  @override
  String get authResetButton => 'Alterar senha';

  @override
  String get authLinkInvalidTitle => 'Este link não funciona mais';

  @override
  String get authResetLinkInvalidMessage =>
      'Ele expirou ou já foi usado. Peça um novo.';

  @override
  String get authRequestNewLink => 'Pedir um novo link';

  @override
  String get authVerifyingTitle => 'Confirmando seu e-mail…';

  @override
  String get authVerifiedTitle => 'E-mail confirmado';

  @override
  String get authVerifiedMessage =>
      'Sua conta está pronta. Entre para começar.';

  @override
  String get authVerifyLinkInvalidMessage =>
      'Ele expirou ou já foi usado. Digite seu e-mail para receber um novo.';

  @override
  String get authContinue => 'Continuar';

  @override
  String get appUnavailableTitle => 'Não conseguimos falar com o Monthra';

  @override
  String get appRetry => 'Tentar de novo';

  @override
  String get appLoading => 'Carregando';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get notFoundMessage =>
      'O endereço pode estar errado, ou a página mudou de lugar.';

  @override
  String get notFoundHome => 'Ir para o início';

  @override
  String dashboardGreeting(String name) {
    return 'Olá, $name';
  }

  @override
  String get dashboardPreviousMonth => 'Mês anterior';

  @override
  String get dashboardNextMonth => 'Próximo mês';

  @override
  String get dashboardThisMonth => 'Este mês';

  @override
  String get dashboardRefresh => 'Atualizar';

  @override
  String get dashboardLoading => 'Carregando o painel';

  @override
  String get dashboardLoadError => 'Não foi possível carregar o painel';

  @override
  String get dashboardEmptyTitle => 'Nenhuma conta ainda';

  @override
  String get dashboardEmptyMessage =>
      'Seu mês aparece aqui assim que você adicionar uma conta.';

  @override
  String get dashboardBalance => 'Saldo';

  @override
  String dashboardBalanceOn(String date) {
    return 'Em $date';
  }

  @override
  String get dashboardIncome => 'Entradas';

  @override
  String get dashboardExpenses => 'Saídas';

  @override
  String get dashboardNet => 'Resultado do mês';

  @override
  String get dashboardNetHint => 'Entradas menos saídas';

  @override
  String dashboardScheduled(String amount) {
    return '$amount ainda previsto';
  }

  @override
  String get dashboardNothingScheduled => 'Nada mais previsto';

  @override
  String get dashboardUpcomingTitle => 'Próximos lançamentos';

  @override
  String dashboardUpcomingDescription(int days) {
    return 'Próximos $days dias';
  }

  @override
  String dashboardUpcomingEmpty(int days) {
    return 'Nada previsto nos próximos $days dias.';
  }

  @override
  String get dashboardUpcomingSeeAll => 'Ver todos';

  @override
  String get dashboardUpcomingLoadError =>
      'Não foi possível carregar os próximos lançamentos';

  @override
  String get dashboardUpcomingLoading => 'Carregando os próximos lançamentos';

  @override
  String get dashboardByCategory => 'Por categoria';

  @override
  String get dashboardCategoryKind => 'Mostrar';

  @override
  String get dashboardNoExpenses => 'Nenhuma saída neste mês';

  @override
  String get dashboardNoIncome => 'Nenhuma entrada neste mês';

  @override
  String get dashboardOtherCategories => 'Outras';

  @override
  String get dashboardUnknownCategory => 'Categoria';

  @override
  String dashboardEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lançamentos',
      one: '1 lançamento',
    );
    return '$_temp0';
  }

  @override
  String dashboardCategoryShare(String name, String amount, String percent) {
    return '$name: $amount, $percent';
  }

  @override
  String dashboardExpensesChart(String parts) {
    return 'Saídas por categoria: $parts';
  }

  @override
  String dashboardIncomeChart(String parts) {
    return 'Entradas por categoria: $parts';
  }

  @override
  String get dashboardCashFlow => 'Entradas e saídas';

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
    return 'Entradas e saídas de $first a $last. Em $month: entradas $income, saídas $expense.';
  }

  @override
  String get dashboardNetWorth => 'Patrimônio';

  @override
  String dashboardNetWorthChart(
    String first,
    String last,
    String start,
    String end,
  ) {
    return 'Patrimônio de $first a $last: de $start para $end.';
  }

  @override
  String get dashboardNoNetWorth =>
      'Meses que ainda não chegaram não têm patrimônio.';

  @override
  String get dashboardAccounts => 'Contas';

  @override
  String get dashboardArchived => 'Arquivada';

  @override
  String get dashboardUnknownAccount => 'Conta';

  @override
  String get accountTypeChecking => 'Conta corrente';

  @override
  String get accountTypeSavings => 'Poupança';

  @override
  String get accountTypeCreditCard => 'Cartão de crédito';

  @override
  String get accountTypeCash => 'Dinheiro';

  @override
  String get accountTypeBrokerage => 'Corretora';

  @override
  String get accountTypeOther => 'Conta';

  @override
  String get errorInvalidCredentials => 'E-mail ou senha incorretos.';

  @override
  String errorRateLimited(int seconds) {
    return 'Muitas tentativas. Tente de novo em $seconds s.';
  }

  @override
  String get errorRateLimitedSoon =>
      'Muitas tentativas. Tente de novo daqui a pouco.';

  @override
  String get errorCaptcha =>
      'Muitas tentativas seguidas. Espere alguns minutos e tente de novo.';

  @override
  String get authCaptchaLabel => 'Verificação de segurança';

  @override
  String get authCaptchaPrompt =>
      'Muitas tentativas seguidas. Complete a verificação de segurança abaixo para continuar.';

  @override
  String get authCaptchaRejected =>
      'A verificação de segurança não foi aceita. Faça de novo abaixo.';

  @override
  String get authCaptchaFailed =>
      'Não foi possível carregar a verificação de segurança. Confira sua conexão e tente de novo.';

  @override
  String get authCaptchaUnsupported =>
      'Este navegador não consegue fazer a verificação de segurança. Atualize-o ou use outro.';

  @override
  String get authCaptchaHint => 'Aguardando a verificação de segurança…';

  @override
  String get errorMfaCodeInvalid =>
      'Código incorreto ou já usado. Espere o próximo.';

  @override
  String get errorOffline =>
      'Sem conexão com o servidor. Confira sua internet.';

  @override
  String get errorTimeout =>
      'O servidor demorou para responder. Tente de novo.';

  @override
  String get errorUnavailable =>
      'O serviço está indisponível agora. Tente de novo em instantes.';

  @override
  String get errorCheckFields => 'Confira os campos destacados.';

  @override
  String get errorGeneric => 'Algo deu errado. Tente de novo.';

  @override
  String errorReference(String id) {
    return 'Referência: $id';
  }

  @override
  String get errorFieldRequired => 'Obrigatório.';

  @override
  String get errorEmailInvalid => 'Digite um e-mail válido.';

  @override
  String get errorFieldInvalid => 'Valor inválido.';

  @override
  String errorTooShort(int min) {
    return 'Use pelo menos $min caracteres.';
  }

  @override
  String errorTooLong(int max) {
    return 'Use no máximo $max caracteres.';
  }

  @override
  String get errorPasswordBreached =>
      'Essa senha apareceu em vazamentos de dados. Escolha outra.';

  @override
  String get errorMfaCodeFormat => 'Digite os 6 dígitos.';

  @override
  String get appClose => 'Fechar';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsProfileTitle => 'Perfil';

  @override
  String get settingsProfileDescription => 'Como o Monthra chama você.';

  @override
  String get settingsNameLabel => 'Nome';

  @override
  String get settingsSaveName => 'Salvar nome';

  @override
  String get settingsNameSaved => 'Nome salvo.';

  @override
  String get settingsEmailLabel => 'E-mail';

  @override
  String get settingsEmailHint =>
      'O endereço com que você entra. Ainda não é possível alterá-lo.';

  @override
  String get settingsPreferencesTitle => 'Preferências';

  @override
  String get settingsPreferencesDescription =>
      'Salvas na sua conta, em todos os dispositivos.';

  @override
  String get settingsLanguageDescription =>
      'O app e os e-mails que você recebe.';

  @override
  String get settingsThemeDescription => 'Sistema segue o seu dispositivo.';

  @override
  String get settingsCurrencyLabel => 'Moeda padrão';

  @override
  String get settingsCurrencyDescription =>
      'Sugerida quando você cria uma conta.';

  @override
  String get settingsBudgetAlertsLabel => 'Alertas de orçamento por e-mail';

  @override
  String get settingsBudgetAlertsDescription =>
      'Um e-mail quando um orçamento chega ao nível de aviso ou ao limite.';

  @override
  String get settingsSaveFailed => 'Sua alteração não foi salva';

  @override
  String get currencyBrl => 'Real brasileiro (BRL)';

  @override
  String get currencyUsd => 'Dólar americano (USD)';

  @override
  String get currencyEur => 'Euro (EUR)';

  @override
  String get navDashboard => 'Painel';

  @override
  String get navSettings => 'Configurações';

  @override
  String get navMore => 'Mais';

  @override
  String get shellNavigationLabel => 'Navegação principal';

  @override
  String get shellSignOut => 'Sair';

  @override
  String get shellSignOutFailed => 'Você continua conectado';

  @override
  String get shellDesignSystem => 'Design system';

  @override
  String shellSignedInAs(String name) {
    return 'Conectado como $name';
  }

  @override
  String get settingsSecurityTitle => 'Segurança';

  @override
  String get settingsSecurityDescription =>
      'Sua senha e a verificação em duas etapas.';

  @override
  String get settingsPasswordLabel => 'Senha';

  @override
  String get settingsPasswordDescription =>
      'Ao trocar, suas outras sessões são encerradas.';

  @override
  String get settingsPasswordChange => 'Alterar senha';

  @override
  String get passwordPageDescription => 'Digite a senha atual e depois a nova.';

  @override
  String get passwordCurrentLabel => 'Senha atual';

  @override
  String get passwordNewLabel => 'Nova senha';

  @override
  String get passwordSubmit => 'Salvar nova senha';

  @override
  String get passwordChanged => 'Senha alterada';

  @override
  String get passwordChangedDescription =>
      'Suas outras sessões foram encerradas.';

  @override
  String get errorPasswordIncorrect => 'Essa não é a sua senha atual.';

  @override
  String get settingsMfaLabel => 'Verificação em duas etapas';

  @override
  String get settingsMfaOn => 'Ativada';

  @override
  String get settingsMfaOff => 'Desativada';

  @override
  String get settingsMfaOnDescription =>
      'O login também pede um código do seu app autenticador.';

  @override
  String get settingsMfaOffDescription =>
      'Peça um código de um app autenticador no login, além da senha.';

  @override
  String get settingsMfaTurnOn => 'Ativar';

  @override
  String get settingsMfaTurnOff => 'Desativar';

  @override
  String get settingsRecoveryCodesLabel => 'Códigos de recuperação';

  @override
  String settingsRecoveryCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count códigos restantes.',
      one: '1 código restante.',
      zero: 'Nenhum código restante.',
    );
    return '$_temp0 Cada um faz login uma vez sem o app.';
  }

  @override
  String get settingsRecoveryCodesLow => 'Gere novos antes que acabem.';

  @override
  String get settingsRecoveryCodesNew => 'Gerar novos códigos';

  @override
  String get mfaEnableTitle => 'Ativar a verificação em duas etapas';

  @override
  String get mfaEnablePasswordDescription => 'Confirme sua senha para começar.';

  @override
  String get mfaContinue => 'Continuar';

  @override
  String get mfaScanDescription =>
      'Adicione o Monthra ao seu app autenticador e digite o código que ele mostrar.';

  @override
  String get mfaScanStep => 'Escaneie este código QR com o app.';

  @override
  String get mfaQrLabel =>
      'Código QR para adicionar o Monthra ao app autenticador';

  @override
  String get mfaOpenAuthenticator => 'Abrir no app autenticador';

  @override
  String get mfaNoAuthenticator =>
      'Nenhum app autenticador abriu. Digite a chave.';

  @override
  String get mfaSecretLabel => 'Ou digite esta chave no app';

  @override
  String get mfaCopySecret => 'Copiar chave';

  @override
  String get mfaSecretCopied => 'Chave copiada.';

  @override
  String get mfaConfirmStep =>
      'Depois digite o código de 6 dígitos que o app mostrar.';

  @override
  String get mfaEnableSubmit => 'Ativar';

  @override
  String get mfaSetupExpired => 'A configuração expirou. Comece de novo.';

  @override
  String get mfaAlreadyOn => 'A verificação em duas etapas já está ativada.';

  @override
  String get mfaAlreadyOff => 'A verificação em duas etapas está desativada.';

  @override
  String get mfaEnabledToast => 'Verificação em duas etapas ativada';

  @override
  String get mfaDisableTitle => 'Desativar a verificação em duas etapas';

  @override
  String get mfaDisableDescription =>
      'O login vai pedir só o e-mail e a senha. Confirme com a sua senha e um código.';

  @override
  String get mfaDisableSubmit => 'Desativar';

  @override
  String get mfaDisabledToast => 'Verificação em duas etapas desativada';

  @override
  String get recoveryRegenerateDescription =>
      'Os códigos que você tem agora deixam de valer. Confirme com a sua senha e um código.';

  @override
  String get recoveryRegenerateSubmit => 'Gerar novos códigos';

  @override
  String get recoveryCodesTitle => 'Guarde seus códigos de recuperação';

  @override
  String get recoveryCodesDescription =>
      'Cada código faz login uma vez se você perder o app autenticador. Eles só aparecem agora: guarde-os num lugar seguro, como um gerenciador de senhas.';

  @override
  String get recoveryCodesListLabel => 'Códigos de recuperação';

  @override
  String get recoveryCodesCopy => 'Copiar todos';

  @override
  String get recoveryCodesCopied => 'Códigos copiados.';

  @override
  String get recoveryCodesSaved => 'Guardei estes códigos num lugar seguro';

  @override
  String get recoveryCodesDone => 'Concluir';

  @override
  String get recoveryCodesLeaveTitle => 'Sair sem guardar os códigos?';

  @override
  String get recoveryCodesLeaveDescription =>
      'Eles não vão aparecer de novo. Você pode gerar novos em Configurações.';

  @override
  String get recoveryCodesLeave => 'Sair mesmo assim';

  @override
  String get recoveryCodesStay => 'Ficar';

  @override
  String get recoveryCodesNewToast => 'Novos códigos de recuperação gerados';

  @override
  String get appCancel => 'Cancelar';

  @override
  String get sessionsTitle => 'Sessões';

  @override
  String get sessionsDescription =>
      'Dispositivos conectados à sua conta. Encerre os que você não reconhecer.';

  @override
  String get sessionsThisDevice => 'Este dispositivo';

  @override
  String get sessionsActiveNow => 'Em uso agora';

  @override
  String sessionsLastActive(String date) {
    return 'Ativa por último em $date';
  }

  @override
  String sessionsIp(String ip) {
    return 'IP $ip';
  }

  @override
  String sessionsDevice(String browser, String os) {
    return '$browser no $os';
  }

  @override
  String sessionsApp(String os) {
    return 'App Monthra no $os';
  }

  @override
  String get sessionsUnknownDevice => 'Dispositivo desconhecido';

  @override
  String get sessionsRevoke => 'Encerrar';

  @override
  String sessionsRevokeLabel(String device) {
    return 'Encerrar $device';
  }

  @override
  String get sessionsRevoked => 'Sessão encerrada.';

  @override
  String get sessionsRevokeOthers => 'Encerrar todas as outras sessões';

  @override
  String get sessionsRevokeOthersTitle => 'Encerrar todas as outras sessões?';

  @override
  String get sessionsRevokeOthersDescription =>
      'Os outros dispositivos vão precisar entrar de novo. Este continua conectado.';

  @override
  String get sessionsRevokeOthersConfirm => 'Encerrar as outras';

  @override
  String get sessionsOthersRevoked => 'Outras sessões encerradas.';

  @override
  String get sessionsNoOthers => 'Nenhum outro dispositivo está conectado.';

  @override
  String get sessionsLoadFailed => 'Não foi possível carregar as sessões';

  @override
  String get sessionsRevokeFailed => 'A sessão não foi encerrada';

  @override
  String get settingsDataTitle => 'Seus dados';

  @override
  String get settingsDataDescription =>
      'Baixe uma cópia de tudo o que está na sua conta ou exclua a conta.';

  @override
  String get settingsExportLabel => 'Exportar meus dados';

  @override
  String get settingsExportDescription =>
      'Um arquivo ZIP com seus registros em JSON. Avisamos por e-mail a cada exportação.';

  @override
  String get settingsExportOpen => 'Exportar';

  @override
  String get settingsDeleteLabel => 'Excluir conta';

  @override
  String get settingsDeleteDescription =>
      'Apaga a conta e todos os dados dela. Não dá para desfazer.';

  @override
  String get settingsDeleteOpen => 'Excluir minha conta';

  @override
  String get exportDataTitle => 'Exportar meus dados';

  @override
  String get exportDataDescription =>
      'Baixe uma cópia de tudo o que a sua conta guarda, para guardar ou levar para outro serviço.';

  @override
  String get exportDataContentsTitle => 'O que vai no arquivo';

  @override
  String get exportDataIncludes =>
      'Seu perfil, contas, categorias, transações, recorrências, orçamentos, investimentos e seus movimentos, sessões e eventos de segurança, em arquivos JSON.';

  @override
  String get exportDataExcludes =>
      'Nunca a sua senha, a chave da verificação em duas etapas nem os códigos de recuperação.';

  @override
  String exportDataEmail(String email) {
    return 'Cada exportação envia um e-mail para $email. Dá para exportar algumas vezes por hora.';
  }

  @override
  String get exportDataConfirmTitle => 'Confirme que é você';

  @override
  String get exportDataSubmit => 'Exportar';

  @override
  String get exportDataBusy => 'Preparando o arquivo…';

  @override
  String get exportDataReadyTitle => 'Seu arquivo está pronto';

  @override
  String exportDataReadyDescription(String name) {
    return '$name. Salve num lugar que só você acessa: ele tem seus registros financeiros.';
  }

  @override
  String get exportDataSave => 'Salvar arquivo';

  @override
  String get fileSaved => 'Arquivo salvo';

  @override
  String get fileNotSaved =>
      'O arquivo não foi salvo. Dá para salvar de novo sem exportar outra vez.';

  @override
  String get fileSaveFailed =>
      'Não foi possível salvar o arquivo. Tente de novo.';

  @override
  String get deleteAccountTitle => 'Excluir conta';

  @override
  String get deleteAccountDescription =>
      'Isso apaga a sua conta e tudo o que há nela, em todos os aparelhos.';

  @override
  String get deleteAccountWhatTitle => 'O que acontece';

  @override
  String get deleteAccountErased =>
      'Suas contas, transações, categorias, recorrências, orçamentos e investimentos são apagados.';

  @override
  String get deleteAccountSignedOut =>
      'Todas as sessões terminam, neste aparelho e nos outros.';

  @override
  String get deleteAccountKept =>
      'Só o registro de segurança, sem endereços, fica guardado pelo prazo de retenção.';

  @override
  String deleteAccountEmail(String email) {
    return 'Enviamos uma confirmação para $email.';
  }

  @override
  String get deleteAccountFinal => 'Não dá para desfazer.';

  @override
  String get deleteAccountExportFirst => 'Exportar meus dados antes';

  @override
  String get deleteAccountConfirmTitle => 'Confirme que é você';

  @override
  String get deleteAccountSubmit => 'Excluir conta';

  @override
  String get deleteAccountDialogTitle => 'Excluir a sua conta para sempre?';

  @override
  String get deleteAccountDialogDescription =>
      'Seus dados são apagados agora e não podem ser recuperados.';

  @override
  String get deleteAccountDialogConfirm => 'Excluir para sempre';

  @override
  String get authNoticeAccountDeleted =>
      'Sua conta e os dados dela foram excluídos. Enviamos uma confirmação por e-mail.';

  @override
  String get recoveryCodesDownload => 'Baixar .txt';

  @override
  String get recoveryCodesFileTitle => 'Códigos de recuperação do Monthra';

  @override
  String recoveryCodesFileAccount(String email) {
    return 'Conta: $email';
  }

  @override
  String recoveryCodesFileCreated(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Gerados em: $dateString';
  }

  @override
  String get recoveryCodesFileNote =>
      'Cada código faz login uma vez, no lugar de um código do app autenticador.';

  @override
  String get navAccounts => 'Contas';

  @override
  String get accountsTitle => 'Contas';

  @override
  String get accountsDescription =>
      'Contas, cartões, dinheiro e corretoras, com o saldo de hoje.';

  @override
  String get accountsNew => 'Nova conta';

  @override
  String get accountsEmptyTitle => 'Nenhuma conta ainda';

  @override
  String get accountsEmptyMessage =>
      'Adicione onde seu dinheiro está: uma conta, um cartão, dinheiro ou uma corretora.';

  @override
  String get accountsCreateFirst => 'Criar conta';

  @override
  String get accountsLoadError => 'Não foi possível carregar suas contas';

  @override
  String get accountsLoading => 'Carregando as contas';

  @override
  String accountsGroupTotal(String currency) {
    return 'Total em $currency';
  }

  @override
  String accountsShowArchived(int count) {
    return 'Mostrar arquivadas ($count)';
  }

  @override
  String get accountsHideArchived => 'Ocultar arquivadas';

  @override
  String get accountsArchivedTitle => 'Arquivadas';

  @override
  String get accountsArchived => 'Arquivada';

  @override
  String get accountsImported => 'Importada';

  @override
  String accountsCardAvailable(String amount) {
    return '$amount disponível';
  }

  @override
  String accountsCardDue(int day) {
    return 'Vence dia $day';
  }

  @override
  String get accountFormEditTitle => 'Editar conta';

  @override
  String get accountFormNewDescription =>
      'O tipo e a moeda não podem ser alterados depois.';

  @override
  String get accountFormName => 'Nome';

  @override
  String get accountFormType => 'Tipo';

  @override
  String get accountFormCurrency => 'Moeda';

  @override
  String get accountFormFixed => 'O tipo e a moeda de uma conta não mudam.';

  @override
  String get accountFormInitialBalance => 'Saldo inicial';

  @override
  String get accountFormInitialBalanceHint =>
      'Quanto ela tem hoje, antes do que você registrar aqui.';

  @override
  String get accountFormInitialBalanceEditHint =>
      'O saldo antes das transações registradas aqui: alterá-lo muda todos os saldos.';

  @override
  String get accountFormNegative => 'Saldo negativo (cheque especial)';

  @override
  String get accountFormCardDebt => 'Dívida hoje';

  @override
  String get accountFormCardDebtHint =>
      'Quanto você deve no cartão hoje, antes do que registrar aqui.';

  @override
  String get accountFormCardDebtEdit => 'Dívida inicial';

  @override
  String get accountFormCardDebtEditHint =>
      'Quanto o cartão devia antes das transações registradas aqui: alterá-la muda todas as faturas.';

  @override
  String get accountFormCardCredit => 'O cartão tem saldo a favor';

  @override
  String get accountFormClosingDay => 'Dia de fechamento';

  @override
  String get accountFormDueDay => 'Dia de vencimento';

  @override
  String get accountFormDayHint => 'Em meses mais curtos, o último dia.';

  @override
  String accountFormDay(int day) {
    return 'Dia $day';
  }

  @override
  String get accountFormLimit => 'Limite';

  @override
  String get accountFormLimitHint => 'Opcional.';

  @override
  String accountFormCyclePreview(String closing, String due) {
    return 'A próxima fatura fecha em $closing e vence em $due.';
  }

  @override
  String get accountFormCreate => 'Criar conta';

  @override
  String get accountFormSave => 'Salvar alterações';

  @override
  String get accountFormCreated => 'Conta criada';

  @override
  String get accountFormSaved => 'Alterações salvas';

  @override
  String get accountFormLimitReached =>
      'Você chegou ao limite de contas. Arquive ou exclua uma antes.';

  @override
  String get formDiscardTitle => 'Descartar as alterações?';

  @override
  String get formDiscard => 'Descartar';

  @override
  String get formKeepEditing => 'Continuar editando';

  @override
  String get accountFormDayPlaceholder => 'Escolha';

  @override
  String get accountDetailBalance => 'Saldo hoje';

  @override
  String accountDetailProjected(String amount) {
    return 'Com as transações futuras: $amount';
  }

  @override
  String get accountDetailEdit => 'Editar';

  @override
  String get accountDetailArchive => 'Arquivar';

  @override
  String get accountDetailUnarchive => 'Desarquivar';

  @override
  String get accountDetailDelete => 'Excluir';

  @override
  String get accountDetailArchivedToast => 'Conta arquivada';

  @override
  String get accountDetailUnarchivedToast => 'Conta desarquivada';

  @override
  String get accountDetailArchivedNotice =>
      'Arquivada: mantém o histórico, fora das suas listas e de novas transações.';

  @override
  String get accountDetailActionFailed => 'Não foi possível alterar a conta';

  @override
  String get accountDeleteTitle => 'Excluir esta conta?';

  @override
  String get accountDeleteMessage =>
      'Ela será excluída de vez. Só uma conta sem transações pode ser excluída; arquive as que têm.';

  @override
  String get accountDeletedToast => 'Conta excluída';

  @override
  String get accountInUseTitle => 'Esta conta tem transações';

  @override
  String get accountInUseMessage =>
      'Arquive-a: ela mantém o histórico e sai das suas listas.';

  @override
  String get accountUsedByRecurrence =>
      'Uma recorrência usa esta conta. Encerre-a ou mova-a para outra conta antes.';

  @override
  String get accountNotFoundTitle => 'Conta não encontrada';

  @override
  String get accountNotFoundMessage => 'Ela pode ter sido excluída.';

  @override
  String get accountBackToAccounts => 'Voltar para as contas';

  @override
  String get accountCardLimit => 'Limite do cartão';

  @override
  String accountCardUsed(String amount) {
    return '$amount usado';
  }

  @override
  String accountCardOverLimit(String amount) {
    return '$amount acima do limite';
  }

  @override
  String get accountCardNoLimit => 'Sem limite definido';

  @override
  String accountCardCycle(int closing, int due) {
    return 'Fecha dia $closing, vence dia $due';
  }

  @override
  String get invoicesTitle => 'Faturas';

  @override
  String get invoicesPrevious => 'Fatura anterior';

  @override
  String get invoicesNext => 'Próxima fatura';

  @override
  String get invoicesOpen => 'Fatura aberta';

  @override
  String get invoicesAround => 'Meses em volta';

  @override
  String get invoicesLoadError => 'Não foi possível carregar as faturas';

  @override
  String get invoicesLoading => 'Carregando as faturas';

  @override
  String get invoiceStatusUpcoming => 'Futura';

  @override
  String get invoiceStatusOpen => 'Aberta';

  @override
  String get invoiceStatusClosed => 'Fechada';

  @override
  String get invoiceStatusPaid => 'Paga';

  @override
  String get invoiceStatusOverdue => 'Vencida';

  @override
  String get invoiceStatusCarriedOver => 'Levada à próxima';

  @override
  String get invoiceStatusUnknown => 'Outro';

  @override
  String invoiceDates(String closing, String due) {
    return 'Fecha em $closing · vence em $due';
  }

  @override
  String get invoicePreviousBalance => 'Saldo anterior';

  @override
  String get invoiceCharges => 'Compras e débitos';

  @override
  String get invoiceCredits => 'Estornos e créditos';

  @override
  String get invoiceTotal => 'Total da fatura';

  @override
  String invoiceScheduled(String amount) {
    return '+ $amount previsto';
  }

  @override
  String get invoicePaid => 'Pago';

  @override
  String get invoiceRemaining => 'Falta pagar';

  @override
  String get invoiceCredit => 'Crédito para a próxima fatura';

  @override
  String get invoicePay => 'Pagar fatura';

  @override
  String get invoiceEntriesTitle => 'Lançamentos da fatura';

  @override
  String get invoiceEntriesEmptyTitle => 'Nenhum lançamento nesta fatura';

  @override
  String get invoiceEntriesEmptyMessage =>
      'Compras, créditos e pagamentos desta fatura aparecem aqui.';

  @override
  String get accountStatementTitle => 'Extrato';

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
    return 'Saldo ao fim do dia: $amount';
  }

  @override
  String get accountStatementEmptyMessage =>
      'As transações desta conta no mês aparecem aqui.';

  @override
  String get accountStatementSeeAll => 'Ver em Transações';

  @override
  String get accountStatementLoading => 'Carregando o extrato';

  @override
  String get accountStatementLoadError => 'Não foi possível carregar o extrato';

  @override
  String get navCategories => 'Categorias';

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String get categoriesDescription =>
      'Organize suas saídas e entradas, cada categoria com um ícone e uma cor.';

  @override
  String categoriesCount(int count, int max) {
    return '$count de $max categorias';
  }

  @override
  String get categoriesNew => 'Nova categoria';

  @override
  String get categoriesExpenses => 'Saídas';

  @override
  String get categoriesIncome => 'Entradas';

  @override
  String get categoriesNoExpense => 'Nenhuma categoria de saída.';

  @override
  String get categoriesNoIncome => 'Nenhuma categoria de entrada.';

  @override
  String get categoriesEmptyTitle => 'Nenhuma categoria';

  @override
  String get categoriesEmptyMessage =>
      'Crie categorias para organizar suas saídas e entradas.';

  @override
  String get categoriesCreateFirst => 'Criar categoria';

  @override
  String get categoriesLoadError => 'Não foi possível carregar suas categorias';

  @override
  String get categoriesLoading => 'Carregando as categorias';

  @override
  String categoriesLimitReached(int max) {
    return 'Você chegou ao limite de $max categorias. Exclua uma para criar outra.';
  }

  @override
  String get categoryKindExpense => 'Saída';

  @override
  String get categoryKindIncome => 'Entrada';

  @override
  String get categoryFormNewDescription =>
      'Escolha um nome, um ícone e uma cor.';

  @override
  String get categoryFormEditTitle => 'Editar categoria';

  @override
  String get categoryFormName => 'Nome';

  @override
  String get categoryFormKind => 'Tipo';

  @override
  String get categoryFormKindFixed => 'O tipo de uma categoria não muda.';

  @override
  String get categoryFormIcon => 'Ícone';

  @override
  String get categoryFormChangeIcon => 'Trocar ícone';

  @override
  String get categoryFormColor => 'Cor';

  @override
  String get categoryFormDefaultHint =>
      'As categorias padrão seguem o idioma do app até serem renomeadas; o nome que você der fica igual em todos os idiomas.';

  @override
  String get categoryFormCreate => 'Criar categoria';

  @override
  String get categoryFormSave => 'Salvar';

  @override
  String get categoryFormCreated => 'Categoria criada';

  @override
  String get categoryFormSaved => 'Categoria salva';

  @override
  String get categoryFormDelete => 'Excluir categoria';

  @override
  String get categoryDeleteTitle => 'Excluir esta categoria?';

  @override
  String get categoryDeleteMessage =>
      'Ela será excluída de vez, junto com os orçamentos dela em todos os meses.';

  @override
  String get categoryDeleteConfirm => 'Excluir';

  @override
  String get categoryDeletedToast => 'Categoria excluída';

  @override
  String get categoryReassignTitle => 'Mover os lançamentos';

  @override
  String categoryReassignMessage(String name) {
    return '“$name” tem lançamentos ou recorrências. Escolha a categoria que vai recebê-los; depois “$name” é excluída com os orçamentos dela.';
  }

  @override
  String get categoryReassignTarget => 'Mover para';

  @override
  String get categoryReassignPlaceholder => 'Escolha uma categoria';

  @override
  String get categoryReassignConfirm => 'Mover e excluir';

  @override
  String categoryReassignNoTarget(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'income':
          'Não há outra categoria de entrada para recebê-los. Crie uma antes.',
      'other':
          'Não há outra categoria de saída para recebê-los. Crie uma antes.',
    });
    return '$_temp0';
  }

  @override
  String get categoryReassignGone =>
      'A categoria escolhida não existe mais. Escolha outra.';

  @override
  String get categoryIconPickerTitle => 'Escolha um ícone';

  @override
  String categoryIconGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'home': 'Casa',
      'food': 'Comida e bebida',
      'transport': 'Transporte',
      'health': 'Saúde e cuidados',
      'leisure': 'Lazer',
      'shopping': 'Compras',
      'work': 'Trabalho e estudo',
      'finance': 'Dinheiro',
      'other': 'Outros',
    });
    return '$_temp0';
  }

  @override
  String categoryIconName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'house': 'Casa',
      'sofa': 'Sofá',
      'lamp': 'Luminária',
      'bed': 'Cama',
      'key_round': 'Chave',
      'hammer': 'Martelo',
      'wrench': 'Chave inglesa',
      'plug': 'Tomada',
      'droplets': 'Gotas de água',
      'flame': 'Chama',
      'wifi': 'Wi-Fi',
      'zap': 'Raio',
      'shopping_cart': 'Carrinho de compras',
      'utensils': 'Talheres',
      'coffee': 'Café',
      'pizza': 'Pizza',
      'apple': 'Maçã',
      'beer': 'Cerveja',
      'wine': 'Vinho',
      'croissant': 'Croissant',
      'car': 'Carro',
      'bus': 'Ônibus',
      'train_front': 'Trem',
      'bike': 'Bicicleta',
      'fuel': 'Bomba de combustível',
      'plane': 'Avião',
      'ship': 'Navio',
      'square_parking': 'Estacionamento',
      'heart_pulse': 'Batimentos cardíacos',
      'pill': 'Comprimido',
      'stethoscope': 'Estetoscópio',
      'dumbbell': 'Haltere',
      'sparkles': 'Brilhos',
      'scissors': 'Tesoura',
      'baby': 'Bebê',
      'party_popper': 'Festa',
      'film': 'Filme',
      'music': 'Música',
      'gamepad_2': 'Controle de videogame',
      'ticket': 'Ingresso',
      'book_open': 'Livro',
      'tv': 'TV',
      'palette': 'Paleta de pintura',
      'camera': 'Câmera',
      'shopping_bag': 'Sacola de compras',
      'shirt': 'Camiseta',
      'gift': 'Presente',
      'smartphone': 'Celular',
      'watch': 'Relógio',
      'gem': 'Joia',
      'briefcase': 'Maleta',
      'laptop': 'Notebook',
      'graduation_cap': 'Capelo',
      'pencil': 'Lápis',
      'building_2': 'Prédio comercial',
      'landmark': 'Prédio de banco',
      'wallet': 'Carteira',
      'piggy_bank': 'Cofrinho',
      'credit_card': 'Cartão de crédito',
      'banknote': 'Cédula',
      'coins': 'Moedas',
      'trending_up': 'Gráfico em alta',
      'receipt': 'Recibo',
      'percent': 'Porcentagem',
      'rotate_ccw': 'Seta de retorno',
      'hand_heart': 'Mão com coração',
      'circle_plus': 'Sinal de mais',
      'paw_print': 'Pegada de pata',
      'repeat': 'Repetir',
      'circle_ellipsis': 'Reticências',
      'tag': 'Etiqueta',
      'globe': 'Globo',
      'heart': 'Coração',
      'star': 'Estrela',
      'users': 'Pessoas',
      'leaf': 'Folha',
      'other': 'Ícone',
    });
    return '$_temp0';
  }

  @override
  String categoryColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Vermelho',
      'orange': 'Laranja',
      'amber': 'Âmbar',
      'brown': 'Marrom',
      'yellow': 'Amarelo',
      'lime': 'Lima',
      'green': 'Verde',
      'emerald': 'Esmeralda',
      'forest': 'Verde-floresta',
      'teal': 'Verde-azulado',
      'cyan': 'Ciano',
      'sky': 'Azul-céu',
      'blue': 'Azul',
      'indigo': 'Índigo',
      'violet': 'Violeta',
      'purple': 'Roxo',
      'fuchsia': 'Fúcsia',
      'pink': 'Rosa',
      'rose': 'Framboesa',
      'slate': 'Ardósia',
      'stone': 'Pedra',
      'gray': 'Cinza',
      'other': 'Cor personalizada',
    });
    return '$_temp0';
  }

  @override
  String get errorFieldOutOfRange => 'Fora do intervalo permitido.';

  @override
  String get errorFieldArchived => 'Arquivada: escolha outra.';

  @override
  String get errorFieldKindMismatch => 'É de outro tipo: escolha outra.';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagsPlaceholder => 'Adicionar tag';

  @override
  String tagsHelp(int max) {
    return 'Enter ou vírgula adiciona. Até $max tags.';
  }

  @override
  String tagsFull(int max) {
    return 'Limite de $max tags atingido';
  }

  @override
  String tagsRemove(String tag) {
    return 'Remover tag $tag';
  }

  @override
  String tagsAdd(String tag) {
    return 'Adicionar tag $tag';
  }

  @override
  String get tagsSuggested => 'Suas tags';

  @override
  String get dayToday => 'Hoje';

  @override
  String get dayYesterday => 'Ontem';

  @override
  String get dayTomorrow => 'Amanhã';

  @override
  String get navTransactions => 'Transações';

  @override
  String get shellNewTransaction => 'Nova transação';

  @override
  String transactionKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Despesa',
      'income': 'Receita',
      'transfer': 'Transferência',
      'other': 'Transação',
    });
    return '$_temp0';
  }

  @override
  String transactionKindPlural(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Despesas',
      'income': 'Receitas',
      'transfer': 'Transferências',
      'other': 'Todas',
    });
    return '$_temp0';
  }

  @override
  String get transactionsSearch => 'Buscar na descrição';

  @override
  String get transactionsClearSearch => 'Limpar busca';

  @override
  String get transactionsFilters => 'Filtros';

  @override
  String transactionsFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros, $count ativos',
      one: 'Filtros, 1 ativo',
      zero: 'Filtros',
    );
    return '$_temp0';
  }

  @override
  String get transactionsFilterKind => 'Tipo';

  @override
  String get transactionsFilterAccount => 'Conta';

  @override
  String get transactionsFilterAnyAccount => 'Qualquer conta';

  @override
  String get transactionsFilterCategory => 'Categoria';

  @override
  String get transactionsFilterAnyCategory => 'Qualquer categoria';

  @override
  String get transactionsFilterNoCategory =>
      'Transferências não têm categoria.';

  @override
  String get transactionsFilterTag => 'Tag';

  @override
  String get transactionsFilterAnyTag => 'Qualquer tag';

  @override
  String transactionsFilterArchived(String name) {
    return '$name (arquivada)';
  }

  @override
  String get transactionsFiltersApply => 'Mostrar resultados';

  @override
  String get transactionsFiltersClear => 'Limpar filtros';

  @override
  String transactionsFilterRemove(String filter) {
    return 'Remover filtro: $filter';
  }

  @override
  String transactionsSearchChip(String text) {
    return '“$text”';
  }

  @override
  String get transactionsLoading => 'Carregando transações';

  @override
  String get transactionsLoadError => 'Não foi possível carregar as transações';

  @override
  String get transactionsLoadMore => 'Carregar mais';

  @override
  String get transactionsLoadMoreError =>
      'Não foi possível carregar mais transações.';

  @override
  String transactionsEmptyTitle(String month) {
    return 'Nada em $month';
  }

  @override
  String get transactionsEmptyMessage =>
      'Registre uma despesa, uma receita ou uma transferência e ela aparece aqui.';

  @override
  String get transactionsNoMatchTitle => 'Nada encontrado';

  @override
  String get transactionsNoMatchMessage =>
      'Mude ou limpe os filtros, ou veja outro mês.';

  @override
  String get transactionsNoAccountsTitle => 'Crie uma conta primeiro';

  @override
  String get transactionsNoAccountsMessage =>
      'Toda transação pertence a uma conta ou carteira.';

  @override
  String get transactionsScheduled => 'Agendada';

  @override
  String transactionsTransferRoute(String from, String to) {
    return '$from → $to';
  }

  @override
  String transactionsInstallmentShort(int number, int count) {
    return '$number/$count';
  }

  @override
  String get transactionsRepeats => 'Recorrente';

  @override
  String transactionsReceived(String amount) {
    return '$amount recebidos';
  }

  @override
  String transactionsSent(String amount) {
    return '$amount enviados';
  }

  @override
  String transactionsInvoiceChip(String month) {
    return 'Fatura $month';
  }

  @override
  String transactionsInvoiceEmptyTitle(String month) {
    return 'Nada na fatura de $month';
  }

  @override
  String get transactionsUncategorized => 'Sem categoria';

  @override
  String get transactionsUnknownAccount => 'Conta removida';

  @override
  String get transactionFormEditTitle => 'Editar transação';

  @override
  String get transactionFormKind => 'Tipo';

  @override
  String get transactionFormAmount => 'Valor';

  @override
  String get transactionFormTotal => 'Valor total';

  @override
  String get transactionFormDescription => 'Descrição';

  @override
  String get transactionFormDescriptionHint => 'Opcional. O que foi, onde.';

  @override
  String get transactionFormCategory => 'Categoria';

  @override
  String get transactionFormCategoryPlaceholder => 'Escolha uma categoria';

  @override
  String get transactionFormNoCategories =>
      'Você ainda não tem categoria deste tipo.';

  @override
  String get transactionFormManageCategories => 'Gerenciar categorias';

  @override
  String get transactionFormAccount => 'Conta';

  @override
  String get transactionFormFromAccount => 'De';

  @override
  String get transactionFormToAccount => 'Para';

  @override
  String get transactionFormAccountPlaceholder => 'Escolha uma conta';

  @override
  String get transactionFormSameAccount => 'Escolha outra conta.';

  @override
  String get transactionFormToAmount => 'Valor recebido';

  @override
  String get transactionFormToAmountHint =>
      'As contas usam moedas diferentes: informe quanto chegou.';

  @override
  String get transactionFormDate => 'Data';

  @override
  String get transactionFormInstallments => 'Parcelas';

  @override
  String get transactionFormInstallmentsOne => 'À vista';

  @override
  String transactionFormInstallmentsCount(int count) {
    return '$count parcelas';
  }

  @override
  String transactionFormPlanEven(int count, String each) {
    return '$count parcelas de $each';
  }

  @override
  String transactionFormPlanUneven(String first, int rest, String each) {
    return 'A 1ª de $first e mais $rest de $each';
  }

  @override
  String transactionFormPlanLast(String date) {
    return 'A última em $date.';
  }

  @override
  String get transactionFormPlanTooSmall =>
      'O valor precisa de pelo menos um centavo por parcela.';

  @override
  String get transactionFormInvoice => 'Fatura';

  @override
  String get transactionFormFirstInvoice => 'Primeira fatura';

  @override
  String get transactionFormInvoiceHint =>
      'Escolhida pela data. Mude se o banco lançou em outra.';

  @override
  String get transactionFormToInvoice => 'Fatura paga';

  @override
  String get transactionFormToInvoiceHint =>
      'A última fechada até a data, se você não escolher outra.';

  @override
  String transactionFormInstallmentOf(int number, int count) {
    return 'Parcela $number de $count';
  }

  @override
  String get transactionFormInstallmentHint =>
      'Ao salvar, você escolhe quais parcelas mudam.';

  @override
  String get transactionFormRecurring => 'Transação recorrente';

  @override
  String get transactionFormRecurringHint =>
      'Ao salvar, você escolhe quais ocorrências mudam.';

  @override
  String get transactionFormImported =>
      'Importada do seu banco: o valor e a data ficam como o banco enviou.';

  @override
  String get transactionFormKindFixed => 'O tipo de uma transação não muda.';

  @override
  String get transactionFormCreate => 'Adicionar transação';

  @override
  String get transactionFormSave => 'Salvar';

  @override
  String get transactionFormDelete => 'Excluir transação';

  @override
  String get transactionFormNoAccounts =>
      'Crie uma conta para registrar transações nela.';

  @override
  String get transactionCreated => 'Transação adicionada';

  @override
  String transactionCreatedInstallments(int count) {
    return 'Compra adicionada em $count parcelas';
  }

  @override
  String get transactionSaved => 'Transação salva';

  @override
  String get transactionDeleted => 'Transação excluída';

  @override
  String get transactionDeleteTitle => 'Excluir esta transação?';

  @override
  String get transactionDeleteMessage =>
      'Saldos e faturas são recalculados sem ela.';

  @override
  String get transactionDeleteConfirm => 'Excluir';

  @override
  String get transactionScopeEditTitle => 'Quais mudam?';

  @override
  String get transactionScopeDeleteTitle => 'Quais excluir?';

  @override
  String transactionScopeInstallment(int number, int count) {
    return 'Esta é a parcela $number de $count.';
  }

  @override
  String get transactionScopeRecurring => 'Esta transação se repete.';

  @override
  String get transactionScopeAccountMoves =>
      'Uma compra parcelada fica em uma conta só: mudar a conta muda todas as parcelas.';

  @override
  String transactionScope(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'this': 'Só esta',
      'future': 'Esta e as próximas',
      'all': 'Todas',
      'other': 'Só esta',
    });
    return '$_temp0';
  }

  @override
  String get navRecurrences => 'Recorrências';

  @override
  String get recurrencesTitle => 'Recorrências';

  @override
  String get recurrencesDescription =>
      'Aluguel, salário, assinaturas: o que se repete é lançado sozinho no dia.';

  @override
  String get recurrencesNew => 'Nova recorrência';

  @override
  String get recurrencesEmptyTitle => 'Nenhuma recorrência';

  @override
  String get recurrencesEmptyMessage =>
      'Adicione uma transação que se repete, como o aluguel ou o salário, e cada uma é lançada no dia dela.';

  @override
  String recurrencesLimitReached(int max) {
    return 'Você chegou ao limite de $max recorrências, contando as encerradas. Exclua uma para criar outra.';
  }

  @override
  String get recurrencesLoadError =>
      'Não foi possível carregar as recorrências';

  @override
  String recurrencesSection(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Despesas',
      'income': 'Receitas',
      'transfer': 'Transferências',
      'other': 'Outras',
    });
    return '$_temp0';
  }

  @override
  String get recurrencesEndedSection => 'Encerradas';

  @override
  String get recurrencesTotalsExpense => 'Despesas recorrentes';

  @override
  String get recurrencesTotalsIncome => 'Receitas recorrentes';

  @override
  String recurrencesPerMonth(String amount) {
    return '$amount por mês';
  }

  @override
  String recurrencesPerMonthSemantics(String amount) {
    return 'Cerca de $amount por mês';
  }

  @override
  String get recurrencesTotalsHint => 'Média mensal das ativas.';

  @override
  String recurrencesUpcomingTitle(int days) {
    return 'Próximos $days dias';
  }

  @override
  String recurrencesUpcomingEmpty(int days) {
    return 'Nada previsto nos próximos $days dias.';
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
  String get recurrencesEnded => 'Encerrada';

  @override
  String recurrencesEndedOn(String date) {
    return 'Encerrada em $date';
  }

  @override
  String recurrenceTransferTitle(String account) {
    return 'Transferência para $account';
  }

  @override
  String recurrenceEveryDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count dias',
      one: 'Todo dia',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count semanas',
      one: 'Toda semana',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count meses',
      one: 'Todo mês',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count anos',
      one: 'Todo ano',
    );
    return '$_temp0';
  }

  @override
  String recurrenceOnDay(int day) {
    return 'dia $day';
  }

  @override
  String recurrenceFrequency(String frequency) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'daily': 'Diária',
      'weekly': 'Semanal',
      'monthly': 'Mensal',
      'yearly': 'Anual',
      'other': 'Outra',
    });
    return '$_temp0';
  }

  @override
  String recurrenceUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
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
      one: 'mês',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'anos',
      one: 'ano',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceEdit => 'Editar';

  @override
  String get recurrenceStop => 'Encerrar';

  @override
  String get recurrenceStopTitle => 'Encerrar esta recorrência?';

  @override
  String get recurrenceStopMessage =>
      'Nada novo é lançado a partir de amanhã; o que já foi lançado fica. Dá para retomá-la editando o fim.';

  @override
  String get recurrenceStoppedToast => 'Recorrência encerrada';

  @override
  String get recurrenceDelete => 'Excluir';

  @override
  String get recurrenceDeleteTitle => 'Excluir esta recorrência?';

  @override
  String get recurrenceDeleteMessage =>
      'Ela sai da sua lista e não lança mais nada. As transações que já lançou ficam.';

  @override
  String get recurrenceDeletedToast => 'Recorrência excluída';

  @override
  String get recurrenceActionFailed => 'Não foi possível alterar a recorrência';

  @override
  String get recurrenceCreatedToast => 'Recorrência criada';

  @override
  String get recurrenceSavedToast => 'Recorrência salva';

  @override
  String get recurrenceDetailRule => 'Repete';

  @override
  String get recurrenceDetailStart => 'Início';

  @override
  String get recurrenceDetailEnd => 'Fim';

  @override
  String get recurrenceDetailNoEnd => 'Sem fim';

  @override
  String get recurrenceDetailNext => 'Próxima';

  @override
  String get recurrenceDetailUpcoming => 'Próximas ocorrências';

  @override
  String get recurrenceDetailUpcomingEmpty =>
      'Nenhuma ocorrência no próximo ano.';

  @override
  String get recurrenceDetailCreated => 'Já lançadas';

  @override
  String get recurrenceDetailCreatedEmpty => 'Nada lançado ainda.';

  @override
  String get recurrenceNotFoundTitle => 'Recorrência não encontrada';

  @override
  String get recurrenceNotFoundMessage => 'Ela pode ter sido excluída.';

  @override
  String get transactionFormRepeat => 'Repetir';

  @override
  String get transactionFormRepeatHint =>
      'Lançada sozinha em cada dia da regra.';

  @override
  String get transactionFormStartsOn => 'Começa em';

  @override
  String get transactionFormNextOccurrence => 'Próxima ocorrência';

  @override
  String get transactionFormFrequency => 'Frequência';

  @override
  String get transactionFormEvery => 'A cada';

  @override
  String get transactionFormEnds => 'Termina';

  @override
  String transactionFormEnd(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'never': 'Nunca',
      'onDay': 'Em uma data',
      'afterCount': 'Após um número de vezes',
      'other': 'Nunca',
    });
    return '$_temp0';
  }

  @override
  String get transactionFormEndDate => 'Último dia';

  @override
  String get transactionFormCount => 'Número de vezes';

  @override
  String get transactionFormEndBeforeStart =>
      'O último dia não pode vir antes do início.';

  @override
  String transactionFormRulePreview(String dates) {
    return 'Próximas: $dates';
  }

  @override
  String transactionFormRuleLast(String date) {
    return 'A última em $date';
  }

  @override
  String get transactionFormRuleNone =>
      'Nenhuma ocorrência sobra com essas escolhas.';

  @override
  String get transactionFormShortMonths =>
      'Nos meses mais curtos, no último dia.';

  @override
  String transactionFormAfterLast(String date) {
    return 'Escolha um dia depois de $date, a última lançada.';
  }

  @override
  String get transactionFormRecurrenceHint =>
      'As mudanças valem para as próximas ocorrências; as já lançadas ficam como estão.';

  @override
  String get transactionFormRecurrenceEnded =>
      'Esta recorrência foi encerrada. Escolha um último dia mais tarde, ou Nunca, para retomá-la.';

  @override
  String get transactionFormEditRecurrence => 'Editar recorrência';

  @override
  String get transactionFormCreateRecurrence => 'Adicionar recorrência';

  @override
  String get transactionFormSeeRecurrence => 'Ver recorrência';

  @override
  String get navBudgets => 'Orçamentos';

  @override
  String get budgetsTitle => 'Orçamentos';

  @override
  String get budgetsDescription =>
      'Um limite por mês para cada categoria de despesa, com um aviso antes de ele acabar.';

  @override
  String get budgetsNew => 'Novo orçamento';

  @override
  String get budgetsScopeCurrent =>
      'Mudanças valem para este mês e os próximos.';

  @override
  String budgetsScopePast(String month) {
    return 'Mudanças valem só para $month.';
  }

  @override
  String budgetsScopeProjected(String month) {
    return 'Projeção: os orçamentos de $month são copiados quando este mês começar.';
  }

  @override
  String budgetsEmptyTitle(String month) {
    return 'Nenhum orçamento em $month';
  }

  @override
  String get budgetsEmptyMessage =>
      'Defina um limite para uma categoria e veja quanto as despesas do mês já usaram dele.';

  @override
  String get budgetsEmptyProjectedTitle => 'Nada para copiar ainda';

  @override
  String budgetsEmptyProjectedMessage(String month) {
    return 'Os orçamentos criados em $month seguem para os próximos meses.';
  }

  @override
  String get budgetsAllBudgeted =>
      'Toda categoria de despesa já tem orçamento neste mês.';

  @override
  String get budgetsLoadError => 'Não foi possível carregar seus orçamentos';

  @override
  String get budgetsLoading => 'Carregando os orçamentos';

  @override
  String get budgetsTotal => 'Total';

  @override
  String budgetsSpentOf(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String budgetsRemaining(String amount) {
    return '$amount restantes';
  }

  @override
  String budgetsOver(String amount) {
    return '$amount acima do limite';
  }

  @override
  String budgetsScheduled(String amount) {
    return '+ $amount previsto';
  }

  @override
  String get budgetStatusWarning => 'Perto do limite';

  @override
  String get budgetStatusExceeded => 'Acima do limite';

  @override
  String get budgetsCategoryGone => 'Categoria excluída';

  @override
  String get budgetSeeTransactions => 'Ver lançamentos';

  @override
  String get budgetFormEditTitle => 'Editar orçamento';

  @override
  String budgetFormMonth(String month) {
    return 'Para $month.';
  }

  @override
  String get budgetFormCategory => 'Categoria';

  @override
  String get budgetFormCategoryPlaceholder =>
      'Escolha uma categoria de despesa';

  @override
  String get budgetFormCurrency => 'Moeda';

  @override
  String get budgetFormCurrencyHint => 'Só contam as despesas nessa moeda.';

  @override
  String get budgetFormLimit => 'Limite do mês';

  @override
  String get budgetFormWarnAt => 'Avisar em';

  @override
  String get budgetFormWarnAtHint =>
      'A partir dessa parte do limite o orçamento fica “Perto do limite”, e sai um e-mail se os alertas de orçamento estiverem ligados.';

  @override
  String budgetFormWarnAtOption(String percent) {
    return '$percent do limite';
  }

  @override
  String get budgetFormCreate => 'Criar orçamento';

  @override
  String get budgetFormSave => 'Salvar';

  @override
  String get budgetFormDelete => 'Excluir orçamento';

  @override
  String get budgetDeleteTitle => 'Excluir este orçamento?';

  @override
  String get budgetDeleteMessageCurrent =>
      'Ele sai deste mês e dos próximos. As despesas continuam.';

  @override
  String budgetDeleteMessagePast(String month) {
    return 'Ele sai só de $month. As despesas continuam.';
  }

  @override
  String get budgetDeleteConfirm => 'Excluir';

  @override
  String get budgetCreatedToast => 'Orçamento criado';

  @override
  String get budgetSavedToast => 'Orçamento salvo';

  @override
  String get budgetDeletedToast => 'Orçamento excluído';

  @override
  String get budgetExists =>
      'Essa categoria já tem orçamento neste mês. Mude o limite dele.';

  @override
  String get budgetGone => 'Esse orçamento não existe mais.';

  @override
  String get dashboardBudgetsTitle => 'Orçamentos em alerta';

  @override
  String get dashboardBudgetsSeeAll => 'Ver todos';

  @override
  String get navInvestments => 'Investimentos';

  @override
  String get investmentsTitle => 'Investimentos';

  @override
  String get investmentsDescription =>
      'Sua carteira por tipo, com quanto você aplicou e quanto rendeu.';

  @override
  String get investmentsNew => 'Novo investimento';

  @override
  String get investmentsLoadError =>
      'Não foi possível carregar seus investimentos.';

  @override
  String get investmentsEmptyTitle => 'Nenhum investimento ainda';

  @override
  String get investmentsEmptyMessage =>
      'Adicione uma ação, um fundo, um CDB ou outro investimento e registre compras, vendas, proventos e cotações.';

  @override
  String get investmentsLimitReached =>
      'Você chegou ao limite de 200 investimentos. Exclua um para adicionar outro.';

  @override
  String get investmentsValue => 'Valor atual';

  @override
  String get investmentsContributed => 'Total aplicado';

  @override
  String get investmentsReturn => 'Rentabilidade';

  @override
  String get investmentsIncome => 'Proventos';

  @override
  String get investmentsAllocationOthers => 'Outros';

  @override
  String get investmentTypeFixedIncome => 'Renda fixa';

  @override
  String get investmentTypeStock => 'Ações';

  @override
  String get investmentTypeRealEstateFund => 'FIIs';

  @override
  String get investmentTypeEtf => 'ETFs';

  @override
  String get investmentTypeCrypto => 'Cripto';

  @override
  String get investmentTypeFund => 'Fundos';

  @override
  String get investmentTypePension => 'Previdência';

  @override
  String get investmentTypeOther => 'Outros';

  @override
  String get investmentModeUnits => 'Por cotas';

  @override
  String get investmentModeValue => 'Por valor';

  @override
  String get investmentClosed => 'Posição encerrada';

  @override
  String investmentUnitsAt(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String investmentUnits(String quantity) {
    return '$quantity cotas';
  }

  @override
  String investmentValuedOn(String day) {
    return 'Valor de $day';
  }

  @override
  String get investmentNoValuation => 'Sem avaliação ainda';

  @override
  String get investmentNoQuote => 'Sem cotação ainda';

  @override
  String get investmentNotFoundTitle => 'Investimento não encontrado';

  @override
  String get investmentNotFoundMessage => 'Ele pode ter sido excluído.';

  @override
  String get investmentUpdateQuote => 'Atualizar cotação';

  @override
  String get investmentUpdateValue => 'Atualizar valor';

  @override
  String get investmentEdit => 'Editar';

  @override
  String get investmentInvested => 'Custo da posição';

  @override
  String get investmentQuantity => 'Cotas';

  @override
  String get investmentAveragePrice => 'Preço médio';

  @override
  String get investmentLastQuote => 'Última cotação';

  @override
  String investmentQuoteOn(String price, String day) {
    return '$price em $day';
  }

  @override
  String get investmentLastValuation => 'Última avaliação';

  @override
  String get investmentUnrealizedGain => 'Ganho não realizado';

  @override
  String get investmentRealizedGain => 'Ganho realizado';

  @override
  String get investmentFees => 'Taxas';

  @override
  String get investmentFormEditTitle => 'Editar investimento';

  @override
  String get investmentFormDescription =>
      'Depois de criar, registre as movimentações na página dele.';

  @override
  String get investmentFormName => 'Nome';

  @override
  String get investmentFormNamePlaceholder => 'ex.: Petrobras, CDB Banco X';

  @override
  String get investmentFormType => 'Tipo';

  @override
  String get investmentFormTypePlaceholder => 'Escolha um tipo';

  @override
  String get investmentFormMode => 'Acompanhar';

  @override
  String get investmentFormModeUnitsHint =>
      'Quantidades a um preço unitário, como na nota de corretagem.';

  @override
  String get investmentFormModeValueHint =>
      'Só pelo valor, como no extrato do banco.';

  @override
  String get investmentFormCurrency => 'Moeda';

  @override
  String get investmentFormFixedHint =>
      'O modo de acompanhar e a moeda não mudam depois.';

  @override
  String investmentFormFixed(String mode, String currency) {
    return '$mode · $currency. O modo e a moeda não mudam depois de criado.';
  }

  @override
  String get investmentFormTicker => 'Código (opcional)';

  @override
  String get investmentFormTickerPlaceholder => 'ex.: PETR4';

  @override
  String get investmentFormTickerHint => 'Letras, números, pontos e hífens.';

  @override
  String get investmentTickerInvalid =>
      'Use letras, números, pontos e hífens, começando por letra ou número.';

  @override
  String get investmentFormAccount => 'Conta (opcional)';

  @override
  String get investmentFormAccountHint =>
      'Só para agrupar: as movimentações não mudam o saldo dela.';

  @override
  String get investmentFormNoAccount => 'Nenhuma conta';

  @override
  String get investmentAccountCurrencyMismatch =>
      'Escolha uma conta na moeda do investimento.';

  @override
  String get investmentFormCreate => 'Criar investimento';

  @override
  String get investmentFormSave => 'Salvar';

  @override
  String get investmentFormDelete => 'Excluir investimento';

  @override
  String get investmentDeleteTitle => 'Excluir este investimento?';

  @override
  String get investmentDeleteMessage =>
      'Todas as movimentações vão junto, e os proventos saem das suas receitas.';

  @override
  String get investmentDeleteConfirm => 'Excluir';

  @override
  String get investmentCreatedToast => 'Investimento criado.';

  @override
  String get investmentSavedToast => 'Investimento salvo.';

  @override
  String get investmentDeletedToast => 'Investimento excluído.';

  @override
  String get investmentGone => 'Esse investimento não existe mais.';

  @override
  String get movementsTitle => 'Movimentações';

  @override
  String get movementsNew => 'Nova movimentação';

  @override
  String get movementsFilter => 'Tipo';

  @override
  String get movementsFilterAll => 'Todos os tipos';

  @override
  String get movementsEmpty =>
      'Nenhuma movimentação ainda. Registre uma compra ou uma avaliação para começar.';

  @override
  String get movementsEmptyFiltered => 'Nenhuma movimentação desse tipo.';

  @override
  String get movementsLoadError =>
      'Não foi possível carregar as movimentações.';

  @override
  String get movementsLoadMoreError =>
      'Não foi possível carregar mais movimentações.';

  @override
  String get movementTypeBuy => 'Compra';

  @override
  String get movementTypeSell => 'Venda';

  @override
  String get movementTypeIncome => 'Provento';

  @override
  String get movementTypeFee => 'Taxa';

  @override
  String get movementTypeQuote => 'Cotação';

  @override
  String get movementTypeValuation => 'Avaliação';

  @override
  String get movementTypeUnknown => 'Movimentação';

  @override
  String movementUnitsAt(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String movementFees(String amount) {
    return 'taxas $amount';
  }

  @override
  String get movementHintBuy => 'Dinheiro aplicado. Não sai de nenhuma conta.';

  @override
  String get movementHintSell =>
      'Dinheiro resgatado, com o ganho ou a perda que deu.';

  @override
  String get movementHintIncome =>
      'Dividendos ou juros: entram como receita do mês.';

  @override
  String get movementHintFee =>
      'Uma taxa de custódia ou administração, que reduz a rentabilidade.';

  @override
  String get movementHintQuote =>
      'O preço de uma cota nesse dia: atualiza o valor atual.';

  @override
  String get movementHintValuation =>
      'O valor do extrato nesse dia: atualiza o valor atual.';

  @override
  String movementFormEditTitle(String type) {
    return 'Editar $type';
  }

  @override
  String get movementFormType => 'Tipo';

  @override
  String get movementFormDate => 'Data';

  @override
  String get movementFormDateFuture => 'Escolha hoje ou um dia anterior.';

  @override
  String get movementFormQuantity => 'Quantidade';

  @override
  String movementFormHeld(String quantity) {
    return 'Você tem $quantity.';
  }

  @override
  String movementFormUnitPrice(String currency) {
    return 'Preço unitário ($currency)';
  }

  @override
  String movementFormQuote(String currency) {
    return 'Cotação da unidade ($currency)';
  }

  @override
  String movementFormTotal(String total) {
    return 'Total: $total';
  }

  @override
  String movementFormTotalWithFees(String total, String net) {
    return 'Total: $total · com taxas: $net';
  }

  @override
  String get movementFormTotalPending =>
      'Digite a quantidade e o preço unitário para ver o total.';

  @override
  String get movementFormAmountBuy => 'Valor aplicado';

  @override
  String get movementFormAmountSell => 'Valor resgatado';

  @override
  String get movementFormAmountIncome => 'Valor recebido';

  @override
  String get movementFormAmountFee => 'Valor da taxa';

  @override
  String get movementFormAmountValuation => 'Valor atual';

  @override
  String get movementFormValueHint =>
      'O valor de toda a posição nesse dia, que pode ser zero.';

  @override
  String get movementFormFees => 'Taxas (opcional)';

  @override
  String get movementFormFeesHint =>
      'Corretagem e outros custos desta operação.';

  @override
  String get movementFormCategory => 'Categoria de receita';

  @override
  String get movementFormCategoryHint =>
      'O provento aparece nessa categoria no painel.';

  @override
  String get movementFormCategoryPlaceholder => 'Escolha uma categoria';

  @override
  String get movementFormCreate => 'Registrar';

  @override
  String get movementFormSave => 'Salvar';

  @override
  String get movementFormDelete => 'Excluir movimentação';

  @override
  String movementExceedsPosition(String quantity) {
    return 'Mais do que você tinha nesse dia. Hoje você tem $quantity.';
  }

  @override
  String get movementExceedsPositionUnknown =>
      'Mais do que você tinha nesse dia.';

  @override
  String get movementDeleteUncovers =>
      'Uma venda posterior ficaria maior do que a posição. Altere ou exclua essa venda antes.';

  @override
  String get movementLimitReached =>
      'Este investimento chegou ao limite de 5.000 movimentações.';

  @override
  String get movementDeleteTitle => 'Excluir esta movimentação?';

  @override
  String get movementDeleteMessage => 'A posição é recalculada sem ela.';

  @override
  String get movementDeleteConfirm => 'Excluir';

  @override
  String get movementCreatedToast => 'Movimentação registrada.';

  @override
  String get movementSavedToast => 'Movimentação salva.';

  @override
  String get movementDeletedToast => 'Movimentação excluída.';

  @override
  String get movementGone => 'Essa movimentação não existe mais.';

  @override
  String get assistantsTitle => 'Assistentes';

  @override
  String get assistantsDescription =>
      'Assistentes de IA que leem suas finanças. Trocar a senha desconecta todos.';

  @override
  String get assistantsScopeRead =>
      'Ver suas finanças: contas, transações, orçamentos e investimentos. Não altera nada.';

  @override
  String assistantsScopeUnknown(String scope) {
    return 'Outra permissão: $scope';
  }

  @override
  String get assistantsPaused => 'Pausado';

  @override
  String get assistantsNeverUsed => 'Ainda não leu nada';

  @override
  String assistantsLastUsed(String date) {
    return 'Último uso em $date';
  }

  @override
  String get assistantsPause => 'Pausar';

  @override
  String assistantsPauseLabel(String name) {
    return 'Pausar $name';
  }

  @override
  String get assistantsResume => 'Retomar';

  @override
  String assistantsResumeLabel(String name) {
    return 'Retomar $name';
  }

  @override
  String get assistantsDisconnect => 'Desconectar';

  @override
  String assistantsDisconnectLabel(String name) {
    return 'Desconectar $name';
  }

  @override
  String assistantsDisconnectTitle(String name) {
    return 'Desconectar $name?';
  }

  @override
  String get assistantsDisconnectDescription =>
      'O acesso termina agora. Para voltar a usar, conecte de novo pelo assistente.';

  @override
  String assistantsPausedToast(String name) {
    return '$name está em pausa.';
  }

  @override
  String assistantsResumedToast(String name) {
    return '$name pode ler de novo.';
  }

  @override
  String assistantsDisconnectedToast(String name) {
    return '$name foi desconectado.';
  }

  @override
  String assistantsGone(String name) {
    return '$name já tinha sido desconectado.';
  }

  @override
  String assistantsChangeFailed(String name) {
    return 'Nada mudou em $name';
  }

  @override
  String get assistantsLoadFailed => 'Não foi possível carregar os assistentes';

  @override
  String get assistantsConnectTitle => 'Conectar um assistente';

  @override
  String get assistantsConnectHelp =>
      'No Claude ou no ChatGPT, adicione um conector personalizado com este endereço. Você volta para cá para autorizar.';

  @override
  String get assistantsCopyAddress => 'Copiar endereço';

  @override
  String get assistantsAddressCopied => 'Endereço copiado.';

  @override
  String get connectAssistantLoadingTitle => 'Conectar um assistente';

  @override
  String connectAssistantTitle(String name) {
    return 'Conectar $name ao Monthra?';
  }

  @override
  String get connectAssistantSubtitle =>
      'Só continue se foi você quem começou esta conexão.';

  @override
  String connectAssistantHost(String host) {
    return 'Domínio verificado: $host';
  }

  @override
  String connectAssistantAccount(String email) {
    return 'Conta: $email';
  }

  @override
  String connectAssistantSharing(String name) {
    return 'O que $name consultar é enviado à empresa responsável por ele.';
  }

  @override
  String get connectAssistantControl =>
      'Você pode pausar ou desconectar quando quiser, em Configurações.';

  @override
  String get connectAssistantApprove => 'Conectar';

  @override
  String get connectAssistantDeny => 'Não conectar';

  @override
  String connectAssistantDoneTitle(String name) {
    return '$name está conectado';
  }

  @override
  String get connectAssistantDeniedTitle => 'Nada foi conectado';

  @override
  String connectAssistantLeaving(String name) {
    return 'Levando você de volta para $name. Se nada acontecer, use o botão.';
  }

  @override
  String connectAssistantReturn(String name) {
    return 'Voltar para $name';
  }

  @override
  String get connectAssistantGoneTitle => 'Este pedido não vale mais';

  @override
  String get connectAssistantGone =>
      'Ele expirou, já foi respondido ou foi aberto em outra conta. Comece de novo pelo assistente.';

  @override
  String get connectAssistantRefusedTitle => 'Não foi possível conectar';

  @override
  String get connectAssistantUnavailable =>
      'O assistente não respondeu à verificação. Tente de novo em alguns minutos.';

  @override
  String get connectAssistantUnknownClient =>
      'O Monthra não reconhece este assistente. Hoje funcionam o Claude e o ChatGPT.';

  @override
  String get connectAssistantInvalid =>
      'O pedido do assistente chegou incompleto. Comece de novo por ele.';

  @override
  String get connectAssistantFullTitle => 'Limite de assistentes atingido';

  @override
  String get connectAssistantFull =>
      'Desconecte um em Configurações e comece de novo pelo assistente.';

  @override
  String get connectAssistantHome => 'Ir para o painel';
}
