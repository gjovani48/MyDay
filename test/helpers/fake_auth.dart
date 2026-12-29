import 'dart:async';

import 'package:myday/features/account/data/auth_service.dart';

const jov = Account(uid: 'uid-jov', provider: 'google.com', displayName: 'Jov Garcia');

/// Google sign-in without Google.
class FakeAuth implements AuthService {
  FakeAuth({this.current});

  Account? current;

  /// Who signs in next; null acts like backing out of Google's sheet.
  Account? next = jov;
  Object? error;

  /// How Google's "confirm it's you" check goes.
  IdentityCheck identity = IdentityCheck.confirmed;
  final deletedAccounts = <String>[];

  /// Called during [deleteAccount], to act while it's on its way.
  Future<void> Function()? whileDeleting;
  final _changes = StreamController<Account?>.broadcast();

  @override
  Stream<Account?> watch() async* {
    yield current;
    yield* _changes.stream;
  }

  @override
  Future<Account?> signInWithGoogle() async {
    if (error case final e?) throw e;
    if (next == null) return null;
    current = next;
    _changes.add(current);
    return current;
  }

  @override
  Future<void> signOut() async {
    current = null;
    _changes.add(null);
  }

  @override
  Future<IdentityCheck> confirmIdentity() async {
    if (current == null) throw StateError('Not signed in');
    return identity;
  }

  @override
  Future<void> deleteAccount() async {
    await whileDeleting?.call();
    deletedAccounts.add(current!.uid);
    current = null;
    _changes.add(null);
  }
}
