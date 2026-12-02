// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:convert';
import 'dart:io';

import 'ocean_repo.dart';
import 'shell.dart';

// #############################################################################
/// Tells which repos cannot merge their pull requests on their own.
///
/// `gg do maintain` merges every changed repo through a pull request with
/// auto-merge. GitHub only offers auto-merge when the repo allows it and the
/// main branch has rules a pull request waits for — branch rules or a branch
/// protection. Without them gg leaves the pull request open and waits until
/// someone merges it by hand. Azure DevOps completes a pull request on its
/// own, so only GitHub repos are checked.
class AutoMergeCheck {
  /// Constructor
  const AutoMergeCheck({this._shell = const Shell()});

  /// A check reading GitHub through [shell].
  factory AutoMergeCheck.example({Shell? shell}) =>
      AutoMergeCheck(shell: shell ?? const Shell());

  // ...........................................................................
  /// Returns why [repo] needs a manual merge, or null when its pull requests
  /// merge on their own — or when that cannot be read.
  Future<String?> reasonFor(OceanRepo repo) async {
    final slug = gitHubSlug(repo.url);
    if (slug == null) return null;

    final Map<String, dynamic> info;
    try {
      info =
          jsonDecode(await _gh(['api', 'repos/$slug'])) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
    if (info['allow_auto_merge'] == false) {
      return 'auto-merge is off in the repo settings';
    }

    final branch = info['default_branch'] as String? ?? 'main';
    if (await _hasRules(slug, branch)) return null;
    return 'no branch rules on $branch';
  }

  // ...........................................................................
  /// Returns `org/repo` of a GitHub remote [url], else null.
  static String? gitHubSlug(String url) {
    final match = RegExp(r'github\.com[:/]+([^/]+)/([^/]+?)(\.git)?/?$')
        .firstMatch(url.trim());
    if (match == null) return null;
    return '${match.group(1)}/${match.group(2)}';
  }

  // ...........................................................................
  final Shell _shell;

  /// Rulesets or a classic branch protection on [branch].
  Future<bool> _hasRules(String slug, String branch) async {
    try {
      final rules = jsonDecode(
        await _gh(['api', 'repos/$slug/rules/branches/$branch']),
      );
      if (rules is List && rules.isNotEmpty) return true;
    } catch (_) {
      // Private repos on a free plan have no rulesets; look at the protection.
    }
    try {
      await _gh(['api', 'repos/$slug/branches/$branch/protection']);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> _gh(List<String> args) =>
      _shell.run('gh', args, directory: Directory.systemTemp);
}
