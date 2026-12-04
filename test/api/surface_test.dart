import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:test/test.dart';

import '../support/grit_library.dart';

/// A value a library exports without a call:
///
/// - `name`: its name, a static member's under its declaration's.
/// - `type`: its static type, which every value it can hold is a subtype of.
typedef _Value = ({String name, DartType type});

/// The public names [element] declares itself, its constructors among them.
Set<String> _declared(InterfaceElement element) => {
  for (final Element member in [
    ...element.fields,
    ...element.getters,
    ...element.setters,
    ...element.methods,
    ...element.constructors,
  ])
    if (member.isPublic) ?member.name,
};

/// Every value [exported] holds without a call, by name: each top-level
/// variable and getter, and each static field and getter of every type.
///
/// An entry of a kind this reading does not know throws, so a new kind of
/// export is read before the surface is held to it.
Iterable<_Value> _values(Map<String, Element> exported) sync* {
  for (final MapEntry(key: String name, value: Element element)
      in exported.entries) {
    switch (element) {
      case TopLevelVariableElement(:final DartType type):
        yield (name: name, type: type);
      case GetterElement(:final DartType returnType):
        yield (name: name, type: returnType);
      case InstanceElement():
        for (final GetterElement getter in element.getters) {
          if (getter.isStatic && getter.isPublic) {
            yield (name: '$name.${getter.name}', type: getter.returnType);
          }
        }
      case TypeAliasElement() || TopLevelFunctionElement():
        break;
      default:
        throw StateError('An export of an unread kind: $element');
    }
  }
}

void main() {
  group('the public library', () {
    late final LibraryElement grit;
    late final Map<String, Element> exported;

    setUpAll(() async {
      grit = await gritLibrary();
      exported = grit.exportNamespace.definedNames2;
    });

    test('lets a consumer call a draw, assume and note, and nothing else of '
        'a draw', () {
      expect(_declared(exported['Draw']! as ClassElement), {
        'call',
        'assume',
        'note',
      });
    });

    test('exports no class that makes a draw', () {
      final ClassElement draw = exported['Draw']! as ClassElement;
      // Draw is exported, so a reading of no class fails.
      expect(exported.values, contains(draw));
      expect([
        for (final Element element in exported.values)
          if (element is InterfaceElement &&
              element != draw &&
              element.allSupertypes.any(
                (InterfaceType supertype) => supertype.element == draw,
              ))
            element.name,
      ], isEmpty);
    });

    test('exports no value that can hold a choice sequence, so no empty '
        'one', () {
      final InterfaceType sequence =
          (exported['ChoiceSequence']! as ClassElement).thisType;
      final List<_Value> values = [..._values(exported)];
      // Alphabet.digits is exported, so a reading of no value fails.
      expect([
        for (final _Value value in values) value.name,
      ], contains('Alphabet.digits'));
      expect([
        for (final (:String name, :DartType type) in values)
          if (grit.typeSystem.isSubtypeOf(sequence, type)) name,
      ], isEmpty);
    });
  });
}
