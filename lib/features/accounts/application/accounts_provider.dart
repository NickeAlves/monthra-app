import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/accounts/data/accounts_api.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/data/models/invoice.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/scheduled_moves.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'accounts_provider.g.dart';

/// Every account of the signed-in person, archived ones included, oldest
/// first, with balances up to the device's today. Reset when the
/// signed-in person changes, read again after a write
/// ([dataRevisionProvider]); empty signed out.
@Riverpod(retry: noProviderRetry)
Future<List<Account>> accounts(Ref ref) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider);
  if (userId == null) return Future.value(const []);
  final today = ref.read(clockProvider)();
  return ref
      .watch(accountsApiProvider)
      .list(includeArchived: true, today: today);
}

/// The invoices of card [accountId] from [from] to [to], their statuses
/// as of the device's today. Reset with the signed-in person, read again
/// after a write; empty signed out.
@Riverpod(retry: noProviderRetry)
Future<List<Invoice>> invoices(
  Ref ref,
  String accountId,
  YearMonth from,
  YearMonth to,
) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider);
  if (userId == null) return Future.value(const []);
  final today = ref.read(clockProvider)();
  return ref
      .watch(accountsApiProvider)
      .invoices(accountId, from: from, to: to, today: today);
}

/// Account [accountId]'s balance at the end of the month before [month]
/// (`opening`) and at the end of [month] (`closing`): the edges of its
/// statement. Each is the server's balance on that day (what is recorded,
/// future days included) plus what the recurrences will still move there
/// by then ([scheduledMoves], as far as the projected rows reach: today +
/// [RecurrenceLimits.maxUpcomingDays]), so the statement adds up with its
/// projected rows. Reset with the signed-in person, read again after a
/// write.
@Riverpod(retry: noProviderRetry)
Future<({int opening, int closing})> statementBalances(
  Ref ref,
  String accountId,
  YearMonth month,
) async {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider);
  if (userId == null) return (opening: 0, closing: 0);
  final api = ref.watch(accountsApiProvider);
  final now = ref.read(clockProvider)();
  final today = DateTime(now.year, now.month, now.day);
  final before = month.addMonths(-1);
  final openingDay = before.day(before.length);
  final closingDay = month.day(month.length);
  // A month that ended before today has nothing still to come.
  final recurrences = closingDay.isAfter(today)
      ? ref.watch(recurrencesProvider.future)
      : Future.value(const <Recurrence>[]);
  final (opening, closing, projected) = await (
    api.balanceOn(accountId, openingDay),
    api.balanceOn(accountId, closingDay),
    recurrences,
  ).wait;
  final horizon = DateTime(
    today.year,
    today.month,
    today.day + RecurrenceLimits.maxUpcomingDays,
  );
  int moves(DateTime day) => scheduledMoves(
    projected,
    accountId,
    after: today,
    through: day.isAfter(horizon) ? horizon : day,
  );
  return (
    opening: opening + moves(openingDay),
    closing: closing + moves(closingDay),
  );
}

/// The account writes of the screens. Each one tells the readers of sums
/// ([dataRevisionProvider]) once the server answered, so the lists, the
/// invoices and the dashboard read again.
@Riverpod(keepAlive: true)
AccountWrites accountWrites(Ref ref) => AccountWrites(
  api: ref.watch(accountsApiProvider),
  clock: ref.watch(clockProvider),
  written: () => ref.read(dataRevisionProvider.notifier).bump(),
);

final class AccountWrites {
  const new({required this._api, required this._clock, required this._written});

  final AccountsApi _api;
  final DateTime Function() _clock;
  final void Function() _written;

  Future<Account> create(AccountDraft draft) async {
    final account = await _api.create(draft, today: _clock());
    _written();
    return account;
  }

  Future<Account> update(String id, AccountChanges changes) async {
    final account = await _api.update(id, changes, today: _clock());
    _written();
    return account;
  }

  Future<Account> archive(String id, {required bool archived}) =>
      update(id, AccountChanges(archived: archived));

  Future<void> delete(String id) async {
    await _api.delete(id);
    _written();
  }
}
