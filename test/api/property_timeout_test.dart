import 'package:grit/grit.dart';
import 'package:test/test.dart';
import 'package:test_api/backend.dart' show Declarer, GroupEntry;

// A file of its own, so the property tests beside it still compile where
// `property` takes no `timeout`.
void main() {
  test('property takes test\'s own timeout', () {
    final Declarer declarer = .new(
      metadata: .new(timeout: const .new(.new(minutes: 2))),
    );
    declarer.declare(
      () => property(
        'declared',
        (Draw draw) {},
        timeout: const .new(.new(minutes: 10)),
      ),
    );
    final GroupEntry declared = declarer.build().entries.single;
    expect(declared.metadata.timeout, const Timeout(.new(minutes: 10)));
  });
}
