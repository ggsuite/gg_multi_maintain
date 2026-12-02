// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:gg_multi_maintain/gg_multi_maintain.dart';
import 'package:test/test.dart';

// #############################################################################
/// Answers `gh api <path>` from [answers]; a missing path fails like gh.
class _FakeGh implements Shell {
  _FakeGh(this.answers);

  final Map<String, String> answers;
  final calls = <String>[];

  @override
  Future<String> run(
    String executable,
    List<String> args, {
    required Directory directory,
  }) async {
    final apiPath = args.last;
    calls.add('$executable ${args.join(' ')}');
    final answer = answers[apiPath];
    if (answer == null) throw Exception('»gh api $apiPath« failed: 404');
    return answer;
  }
}

void main() {
  group('AutoMergeCheck', () {
    const repoPath = 'repos/ggdna/dna_plan';
    const settings = '{"allow_auto_merge": true, "default_branch": "main"}';
    final repo = OceanRepo.example(
      org: 'ggdna',
      name: 'dna_plan',
      url: 'git@github.com:ggdna/dna_plan.git',
    );

    Future<(String?, List<String>)> check(Map<String, String> answers) async {
      final gh = _FakeGh(answers);
      final reason = await AutoMergeCheck(shell: gh).reasonFor(repo);
      return (reason, gh.calls);
    }

    test('passes a repo whose rules make a pull request wait', () async {
      for (final type in AutoMergeCheck.waitingRules) {
        final (reason, calls) = await check({
          repoPath: settings,
          '$repoPath/rules/branches/main': '[{"type": "$type"}]',
        });
        expect(reason, isNull, reason: type);
        expect(calls, [
          'gh api $repoPath',
          'gh api $repoPath/rules/branches/main',
        ]);
      }
    });

    test('passes a repo with a classic branch protection', () async {
      final (reason, calls) = await check({
        repoPath: '{"allow_auto_merge": true, "default_branch": "master"}',
        '$repoPath/rules/branches/master': '[]',
        '$repoPath/branches/master': '{"name": "master", "protected": true}',
      });
      expect(reason, isNull);
      expect(calls.last, 'gh api $repoPath/branches/master');
    });

    test('names a repo whose rules make nothing wait', () async {
      final (reason, _) = await check({
        repoPath: settings,
        '$repoPath/rules/branches/main': '[{"type": "deletion"}]',
        '$repoPath/branches/main': '{"protected": false}',
      });
      expect(reason, 'no branch rules on main');
    });

    test('names a repo without branch rules', () async {
      final (reason, _) = await check({repoPath: '{"allow_auto_merge": true}'});
      expect(reason, 'no branch rules on main');
    });

    test('names a repo with auto-merge switched off', () async {
      final (reason, calls) = await check({
        repoPath: '{"allow_auto_merge": false, "default_branch": "main"}',
      });
      expect(reason, 'auto-merge is off in the repo settings');
      expect(calls, hasLength(1));
    });

    test('names a repo without squash merges', () async {
      final (reason, _) = await check({
        repoPath: '{"allow_auto_merge": true, "allow_squash_merge": false}',
      });
      expect(reason, 'squash merges are off in the repo settings');
    });

    test('claims nothing when GitHub cannot be read', () async {
      expect((await check({})).$1, isNull);
      expect((await check({repoPath: 'no json'})).$1, isNull);
      expect((await check({repoPath: '[]'})).$1, isNull);
    });

    test('checks GitHub repos only', () async {
      final gh = _FakeGh({});
      final azure = OceanRepo.example(
        url: 'https://dev.azure.com/org/project/_git/repo',
      );
      expect(await AutoMergeCheck(shell: gh).reasonFor(azure), isNull);
      expect(gh.calls, isEmpty);
    });

    test('reads the repo from every kind of GitHub remote', () {
      for (final url in [
        'https://github.com/ggdna/dna_plan.git',
        'https://github.com/ggdna/dna_plan',
        'https://github.com/ggdna/dna_plan/',
        'https://GitHub.com/ggdna/dna_plan',
        'git@github.com:ggdna/dna_plan.git',
        'ssh://git@github.com/ggdna/dna_plan.git',
        'ssh://git@github.com:22/ggdna/dna_plan.git',
      ]) {
        expect(AutoMergeCheck.gitHubSlug(url), 'ggdna/dna_plan', reason: url);
      }
      expect(AutoMergeCheck.gitHubSlug('/local/path/repo'), isNull);
    });

    test('example reads GitHub through gh', () {
      expect(AutoMergeCheck.example(), isA<AutoMergeCheck>());
      expect(AutoMergeCheck.example(shell: _FakeGh({})), isA<AutoMergeCheck>());
    });
  });
}
