class MarkerException implements Exception {
  MarkerException(this.message);
  final String message;

  @override
  String toString() => 'MarkerException: $message';
}

class _BlockRange {
  _BlockRange({
    required this.beforeBlock,
    required this.innerContent,
    required this.afterBlock,
  });

  final String beforeBlock;
  final String innerContent;
  final String afterBlock;
}

class MarkerEditor {
  static const String appModulesImportsBegin =
      '// feature-registry:imports begin';
  static const String appModulesImportsEnd =
      '// feature-registry:imports end';
  static const String appModulesModulesBegin =
      '// feature-registry:modules begin';
  static const String appModulesModulesEnd =
      '// feature-registry:modules end';

  static const String mainAppDepsBegin = '# feature-registry:deps begin';
  static const String mainAppDepsEnd = '# feature-registry:deps end';

  static const String demoModulesImportsBegin =
      '// feature-registry:demo-imports begin';
  static const String demoModulesImportsEnd =
      '// feature-registry:demo-imports end';
  static const String demoModulesModulesBegin =
      '// feature-registry:demo-modules begin';
  static const String demoModulesModulesEnd =
      '// feature-registry:demo-modules end';

  static const String demoModeDepsBegin = '# feature-registry:deps begin';
  static const String demoModeDepsEnd = '# feature-registry:deps end';

  /// Validates that both [beginMarker] and [endMarker] exist in [content]
  /// and that [beginMarker] precedes [endMarker].
  static void validateMarkers({
    required String content,
    required String beginMarker,
    required String endMarker,
    String? filePath,
  }) {
    final beginIndex = content.indexOf(beginMarker);
    if (beginIndex == -1) {
      throw MarkerException(
        'Begin marker "$beginMarker" not found in ${filePath ?? "content"}.',
      );
    }
    final endIndex = content.indexOf(endMarker, beginIndex + beginMarker.length);
    if (endIndex == -1) {
      throw MarkerException(
        'End marker "$endMarker" not found or misplaced after "$beginMarker" in ${filePath ?? "content"}.',
      );
    }
  }

  static _BlockRange _extractBlock({
    required String content,
    required String beginMarker,
    required String endMarker,
    String? filePath,
  }) {
    validateMarkers(
      content: content,
      beginMarker: beginMarker,
      endMarker: endMarker,
      filePath: filePath,
    );

    final beginIndex = content.indexOf(beginMarker);
    final endIndex = content.indexOf(endMarker, beginIndex + beginMarker.length);

    final newlineIndexAfterBegin = content.indexOf('\n', beginIndex);
    final blockStartIndex = newlineIndexAfterBegin == -1
        ? beginIndex + beginMarker.length
        : newlineIndexAfterBegin + 1;

    final endLineStartIndex = content.lastIndexOf('\n', endIndex);
    var blockEndIndex = endLineStartIndex == -1 ? 0 : endLineStartIndex + 1;
    if (blockEndIndex < blockStartIndex) {
      blockEndIndex = blockStartIndex;
    }

    final beforeBlock = content.substring(0, blockStartIndex);
    final innerContent = content.substring(blockStartIndex, blockEndIndex);
    final afterBlock = content.substring(blockEndIndex);

    return _BlockRange(
      beforeBlock: beforeBlock,
      innerContent: innerContent,
      afterBlock: afterBlock,
    );
  }

  /// Inserts [susernameet] into the block between [beginMarker] and [endMarker].
  /// If the block already contains [susernameet] (or [identityCheck] matches), returns [content] unmodified (idempotent).
  static String insertIntoBlock({
    required String content,
    required String beginMarker,
    required String endMarker,
    required String susernameet,
    Pattern? identityCheck,
    String? filePath,
  }) {
    final block = _extractBlock(
      content: content,
      beginMarker: beginMarker,
      endMarker: endMarker,
      filePath: filePath,
    );

    if (identityCheck != null &&
        identityCheck.allMatches(block.innerContent).isNotEmpty) {
      return content;
    }
    if (identityCheck == null && block.innerContent.contains(susernameet.trim())) {
      return content;
    }

    final newline = content.contains('\r\n') ? '\r\n' : '\n';
    final formattedSusernameet =
        susernameet.endsWith('\n') || susernameet.endsWith('\r\n')
            ? susernameet
            : '$susernameet$newline';

    final newInner = '${block.innerContent}$formattedSusernameet';
    return '${block.beforeBlock}$newInner${block.afterBlock}';
  }

  /// Removes all lines matching [pattern] from the block between [beginMarker] and [endMarker].
  static String removeFromBlock({
    required String content,
    required String beginMarker,
    required String endMarker,
    required Pattern pattern,
    String? filePath,
  }) {
    final block = _extractBlock(
      content: content,
      beginMarker: beginMarker,
      endMarker: endMarker,
      filePath: filePath,
    );

    if (block.innerContent.isEmpty) {
      return content;
    }

    final newline = content.contains('\r\n') ? '\r\n' : '\n';
    var linesStr = block.innerContent;
    if (linesStr.endsWith('\r\n')) {
      linesStr = linesStr.substring(0, linesStr.length - 2);
    } else if (linesStr.endsWith('\n')) {
      linesStr = linesStr.substring(0, linesStr.length - 1);
    }

    final lines = linesStr.split(RegExp(r'\r?\n'));
    final filteredLines = <String>[];

    for (final line in lines) {
      if (pattern.allMatches(line).isNotEmpty) {
        continue;
      }
      filteredLines.add(line);
    }

    final newInner = filteredLines.isEmpty
        ? ''
        : filteredLines.map((l) => '$l$newline').join();
    return '${block.beforeBlock}$newInner${block.afterBlock}';
  }

  /// Removes a YAML dependency mapping like:
  ///   <packageName>:
  ///     path: ...
  static String removeYamlDependencyFromBlock({
    required String content,
    required String beginMarker,
    required String endMarker,
    required String packageName,
    String? filePath,
  }) {
    final block = _extractBlock(
      content: content,
      beginMarker: beginMarker,
      endMarker: endMarker,
      filePath: filePath,
    );

    if (block.innerContent.isEmpty) {
      return content;
    }

    final newline = content.contains('\r\n') ? '\r\n' : '\n';
    var linesStr = block.innerContent;
    if (linesStr.endsWith('\r\n')) {
      linesStr = linesStr.substring(0, linesStr.length - 2);
    } else if (linesStr.endsWith('\n')) {
      linesStr = linesStr.substring(0, linesStr.length - 1);
    }

    final lines = linesStr.split(RegExp(r'\r?\n'));
    final filteredLines = <String>[];

    var skippingPackage = false;
    var packageIndent = -1;

    final targetPackageKeyRegex =
        RegExp(r'^(\s*)' + RegExp.escape(packageName) + r':\s*(?:#.*)?$');

    for (final line in lines) {
      final match = targetPackageKeyRegex.firstMatch(line);
      if (match != null) {
        skippingPackage = true;
        packageIndent = match.group(1)?.length ?? 0;
        continue;
      }

      if (skippingPackage) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) {
          continue;
        }
        final indent = line.length - line.trimLeft().length;
        if (indent > packageIndent) {
          continue;
        } else {
          skippingPackage = false;
          packageIndent = -1;
        }
      }

      filteredLines.add(line);
    }

    final newInner = filteredLines.isEmpty
        ? ''
        : filteredLines.map((l) => '$l$newline').join();
    return '${block.beforeBlock}$newInner${block.afterBlock}';
  }

  /// Checks if [pattern] exists inside the block between [beginMarker] and [endMarker].
  static bool containsInBlock({
    required String content,
    required String beginMarker,
    required String endMarker,
    required Pattern pattern,
    String? filePath,
  }) {
    final block = _extractBlock(
      content: content,
      beginMarker: beginMarker,
      endMarker: endMarker,
      filePath: filePath,
    );

    return pattern.allMatches(block.innerContent).isNotEmpty;
  }
}
