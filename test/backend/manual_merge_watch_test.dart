// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:gg_console_colors/gg_console_colors.dart';
import 'package:gg_multi_maintain/gg_multi_maintain.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';

void main() {
  group('ManualMergeWatch', () {
    const url = 'https://github.com/ggdna/dna_plan/pull/25';
    late List<String> lines;
    setUp(() => lines = []);

    String asked(String repo) => yellow('Merge manually: $url ($repo)');

    test('reports the pull request once auto-merge is not available', () {
      final watch = ManualMergeWatch.example(lines: lines);
      watch('✓ Reusing existing pull request: ${blue(url)}');
      expect(lines, isEmpty);
      watch(
        'Auto-merge is not available: GraphQL: Protected branch rules not '
        'configured for this branch\n'
        'Merge the pull request manually once its checks pass.',
      );
      watch('Pull request: $url');
      expect(lines, [asked('ggsuite/gg_json')]);
    });

    test('reports a pull request gg asks to merge', () {
      final watch = ManualMergeWatch.example(repo: 'org/repo', lines: lines);
      watch('Please open and merge $url');
      expect(lines, [asked('org/repo')]);
    });

    test('stays quiet while auto-merge works', () {
      final watch = ManualMergeWatch.example(lines: lines);
      watch('Created pull request: $url\nPull request: $url\n✓ merged.');
      expect(lines, isEmpty);
    });

    test('waits for the link when gg names it later', () {
      final watch = ManualMergeWatch.example(lines: lines);
      watch('Auto-merge is not available: no rules');
      expect(lines, isEmpty);
      watch('Pull request: $url');
      expect(lines, [asked('ggsuite/gg_json')]);
    });

    test('appends every pull request to the file', () {
      final dir = Directory.systemTemp.createTempSync('manual_merge_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(path.join(dir.path, 'manual_merges.txt'));
      final a = ManualMergeWatch(repo: 'org/a', ggLog: lines.add, file: file);
      final b = ManualMergeWatch(repo: 'org/b', ggLog: lines.add, file: file);
      a('Please open and merge $url');
      b('Please open and merge ${url}0');
      expect(file.readAsStringSync(), 'org/a $url\norg/b ${url}0\n');
      expect(a.file, file);
    });

    test('example logs nowhere without lines', () {
      expect(
        () => ManualMergeWatch.example()('Please open and merge $url'),
        returnsNormally,
      );
    });
  });
}
