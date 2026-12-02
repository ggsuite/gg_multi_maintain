// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:gg_console_colors/gg_console_colors.dart';
import 'package:gg_log/gg_log.dart';

// #############################################################################
/// Spots the pull request of one repo that waits for a manual merge.
///
/// It reads the log of the repo as it comes. Once gg says that auto-merge is
/// not available, or asks to merge, it reports the pull request in its own
/// line through [ggLog] — outside the gray lane of the repo, where it would
/// be buried — and appends it to [file], one `<repo> <url>` per line.
///
/// It reads gg's log texts, so a change of their wording in gg_merge has to
/// be followed here; the tests name the texts it relies on.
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
  /// The repo whose log is read, e.g. `ggsuite/gg_json`.
  final String repo;

  /// Receives the line that asks for the merge.
  final GgLog ggLog;

  /// Receives `<repo> <url>` for every pull request, if given.
  final File? file;

  // ...........................................................................
  /// The `<repo> <url>` lines [file] holds, to pass on as `reported`.
  static Set<String> reportedIn(File file) => file.existsSync()
      ? file.readAsLinesSync().where((l) => l.trim().isNotEmpty).toSet()
      : {};

  // ...........................................................................
  /// Reads [message], line by line.
  void call(String message) {
    for (final raw in message.split('\n')) {
      final line = raw.replaceAll(_escape, '');
      _url = _pullRequest.firstMatch(line)?.group(0) ?? _url;
      if (_asks.hasMatch(line)) _manual = true;
      final url = _url;
      if (_manual && url != null && _reported.add('$repo $url')) {
        ggLog(yellow('Merge manually: $url ($repo)'));
        file?.writeAsStringSync('$repo $url\n', mode: FileMode.append);
      }
    }
  }

  // ...........................................................................
  String? _url;
  bool _manual = false;
  final Set<String> _reported;

  static final _escape = RegExp(r'\x1B\[[0-9;]*[A-Za-z]');

  /// The web page of a pull request on GitHub or Azure DevOps.
  static final _pullRequest = RegExp(
    r'https?://\S+/(pull/\d+|pullrequest/\d+)',
    caseSensitive: false,
  );

  static final _asks = RegExp(
    r'Auto-merge is not available|Please open and merge',
  );
}
