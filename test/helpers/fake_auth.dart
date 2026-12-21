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
}
