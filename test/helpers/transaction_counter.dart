import 'package:drift/drift.dart';

/// Counts database transactions, nested ones included. Wrap a test
/// database with it: `NativeDatabase.memory().interceptWith(counter)`.
class TransactionCounter extends QueryInterceptor {
  int begun = 0;

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    begun++;
    return super.beginTransaction(parent);
  }
}
