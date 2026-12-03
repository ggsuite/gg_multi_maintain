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
/// `gg do maintain` merges every changed repo through a pull request that
/// squashes with auto-merge. GitHub only offers auto-merge when the repo
/// allows it and squash merges, and when its main branch has a rule a pull
/// request waits for — a required check or review, or a branch protection.
/// Without that gg leaves the pull request open and waits until someone
/// merges it by hand. Azure DevOps completes a pull request on its own
/// unless a policy rejects the auto-complete, which the run reports as it
/// happens, so only GitHub repos are checked. What cannot be read is not
/// claimed.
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

    final info = await _json(['api', 'repos/$slug']);
    if (info is! Map<String, dynamic>) return null;
    if (info['allow_auto_merge'] == false) {
      return 'auto-merge is off in the repo settings';
    }
    if (info['allow_squash_merge'] == false) {
      return 'squash merges are off in the repo settings';
    }

    final branch = info['default_branch'] as String? ?? 'main';
    if (await _hasRules(slug, branch)) return null;
    return 'no branch rules on $branch';
  }

  // ...........................................................................
  /// Returns `org/repo` of a GitHub remote [url], else null.
  static String? gitHubSlug(String url) {
    final match = RegExp(
      r'github\.com(:\d+)?[:/]+([^/]+)/([^/]+?)(\.git)?/?$',
      caseSensitive: false,
    ).firstMatch(url.trim());
    if (match == null) return null;
    return '${match.group(2)}/${match.group(3)}';
  }

  /// The rule types that make a pull request wait, so auto-merge can wait
  /// with it.
  static const waitingRules = {
    'pull_request',
    'required_status_checks',
    'required_deployments',
    'merge_queue',
    'workflows',
    'code_scanning',
  };

  // ...........................................................................
  final Shell _shell;

  /// A ruleset a pull request waits for, or a classic branch protection.
  ///
  /// The protection is read from the branch, not from its protection
  /// endpoint: that one needs admin rights, the branch only read rights.
  Future<bool> _hasRules(String slug, String branch) async {
    final rules = await _json(['api', 'repos/$slug/rules/branches/$branch']);
    if (rules is List &&
        rules.any(
          (rule) => rule is Map && waitingRules.contains(rule['type']),
        )) {
      return true;
    }
    final info = await _json(['api', 'repos/$slug/branches/$branch']);
    return info is Map && info['protected'] == true;
  }

  /// The JSON gh returns, or null when gh fails.
  Future<Object?> _json(List<String> args) async {
    try {
      return jsonDecode(
        await _shell.run('gh', args, directory: Directory.systemTemp),
      );
    } catch (_) {
      return null;
    }
  }
}
