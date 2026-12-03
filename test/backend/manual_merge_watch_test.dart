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
    const reason = 'auto-merge is not available: no rules';
    late List<String> lines;
    setUp(() => lines = []);

    String asked(String repo) => yellow('Merge manually: $url ($repo)');

    test('reports a pull request in its own line', () {
      final watch = ManualMergeWatch.example(repo: 'org/repo', lines: lines);
      watch((url: url, reason: reason));
      expect(lines, [asked('org/repo')]);
    });

    test('reports each pull request once', () {
      final watch = ManualMergeWatch.example(lines: lines);
      watch((url: url, reason: reason));
      watch((url: url, reason: 'the pull request has no auto-merge'));
      expect(lines, [asked('ggsuite/gg_json')]);
    });

    test('names the repo and the reason when the url is unknown', () {
      final watch = ManualMergeWatch.example(lines: lines);
      watch((url: null, reason: reason));
      watch((url: null, reason: reason));
      expect(lines, [
        yellow('Merge manually: the pull request of ggsuite/gg_json ($reason)'),
      ]);
    });

    test('appends every pull request with url to the file', () {
      final dir = Directory.systemTemp.createTempSync('manual_merge_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(path.join(dir.path, 'manual_merges.txt'));
      final a = ManualMergeWatch(repo: 'org/a', ggLog: lines.add, file: file);
      final b = ManualMergeWatch(repo: 'org/b', ggLog: lines.add, file: file);
      a((url: url, reason: reason));
      b((url: '${url}0', reason: reason));
      b((url: null, reason: reason));
      expect(file.readAsStringSync(), 'org/a $url\norg/b ${url}0\n');
      expect(a.file, file);
    });

    test('does not report again what was reported before', () {
      final watch = ManualMergeWatch(
        repo: 'org/a',
        ggLog: lines.add,
        reported: {'org/a $url'},
      );
      watch((url: url, reason: reason));
      expect(lines, isEmpty);
    });

    test('reads what a file reported before', () {
      final dir = Directory.systemTemp.createTempSync('manual_merge_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(path.join(dir.path, 'manual_merges.txt'));
      expect(ManualMergeWatch.reportedIn(file), isEmpty);
      file.writeAsStringSync('org/a $url\n\norg/b $url\n');
      expect(ManualMergeWatch.reportedIn(file), {'org/a $url', 'org/b $url'});
    });

    test('example logs nowhere without lines', () {
      expect(
        () => ManualMergeWatch.example()((url: url, reason: reason)),
        returnsNormally,
      );
    });
  });
}
