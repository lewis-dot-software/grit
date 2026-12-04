import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:path/path.dart' as path;

/// `package:grit/grit.dart` as the analyzer reads it from the package's
/// `lib/`.
Future<LibraryElement> gritLibrary() async {
  final String library = path.normalize(path.absolute('lib/grit.dart'));
  final AnalysisContextCollection collection = .new(includedPaths: [library]);
  final SomeLibraryElementResult result = await collection
      .contextFor(library)
      .currentSession
      .getLibraryByUri('package:grit/grit.dart');
  if (result is! LibraryElementResult) {
    throw StateError('The analyzer read no library: $result');
  }
  return result.element;
}
