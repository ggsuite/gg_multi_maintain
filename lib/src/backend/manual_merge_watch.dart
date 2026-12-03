// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:gg_console_colors/gg_console_colors.dart';
import 'package:gg_log/gg_log.dart';
import 'package:gg_merge/gg_merge.dart' show ManualMerge;

// #############################################################################
/// Reports the pull requests of one repo that wait for a manual merge.
///
/// The merge of gg_merge hands each such pull request to [call] as soon as
/// it is open. The watch reports it in its own line through [ggLog] —
/// outside the gray lane of the repo, where it would be buried — and appends
/// it to [file], one `<repo> <url>` per line.
class ManualMergeWatch {
  /// Constructor
  ///
  /// [reported] holds the `<repo> <url>` lines reported already, e.g. by an
  /// earlier run of the same ticket; they are not reported again.
  ManualMergeWatch({
    required this.repo,
    required this.ggLog,
    this.file,
    Set<String>? reported,
  }) : _reported = reported ?? {};

  /// A watch that keeps its lines in [lines].
  factory ManualMergeWatch.example({String? repo, List<String>? lines}) =>
      ManualMergeWatch(
        repo: repo ?? 'ggsuite/gg_json',
        ggLog: (lines ?? []).add,
      );

  // ...........................................................................
  /// The repo whose pull requests are reported, e.g. `ggsuite/gg_json`.
  final String repo;

  /// Receives the line that asks for the merge.
  final GgLog ggLog;

  /// Receives `<repo> <url>` for every pull request with a url, if given.
  final File? file;

  // ...........................................................................
  /// The `<repo> <url>` lines [file] holds, to pass on as `reported`.
  static Set<String> reportedIn(File file) => file.existsSync()
      ? file.readAsLinesSync().where((l) => l.trim().isNotEmpty).toSet()
      : {};

  // ...........................................................................
  /// Reports [merge], once per pull request.
  ///
  /// A pull request without url is named by its repo and the reason only:
  /// nobody can open it from [file], so it is not written there.
  void call(ManualMerge merge) {
    final url = merge.url;
    if (url == null) {
      if (_reported.add('$repo ${merge.reason}')) {
        ggLog(
          yellow('Merge manually: the pull request of $repo (${merge.reason})'),
        );
      }
      return;
    }
    if (!_reported.add('$repo $url')) return;
    ggLog(yellow('Merge manually: $url ($repo)'));
    file?.writeAsStringSync('$repo $url\n', mode: FileMode.append);
  }

  // ...........................................................................
  final Set<String> _reported;
}
