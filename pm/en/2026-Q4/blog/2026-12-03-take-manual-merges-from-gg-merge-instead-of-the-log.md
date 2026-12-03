<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Take manual merges from gg_merge instead of the log

## Motivation

- Since yesterday `gg do maintain` names every pull request that waits for
  a manual merge, in its own yellow line and in
  `.gg/maintain_logs/manual_merges.txt`
- `ManualMergeWatch` found these pull requests by reading the log of each
  repo, with patterns for »Auto-merge is not available« and »Please open
  and merge«. A new wording in gg would have ended the report silently
- An Azure DevOps pull request whose auto-complete a policy rejects was not
  reported at all: gg did not log it
- `RepoHost` worked around the doubled backslashes that `.git/config`
  writes for a Windows path
- Both were open points of yesterday's post

## Strategy

- Take the pull requests from where they arise: gg_merge hands each one to
  a callback
- Pass the callback down through the `DoPublish` of the merge step
- Keep what a person sees: the same line, the same file, each pull request
  once
- Drop the workaround now that gg_multi_core reads the config right

## The callback replaces the log

- `RepoMaintainer` passes `onManualMerge` to
  `gg.DoPublish(onManualMerge:)` in the merge step; `maintain` takes it as
  an optional parameter
- `Maintainer` creates one `ManualMergeWatch` per lane and hands over its
  `call`. The lane log goes to the lane alone again
- The watch has no patterns, no color code stripping and no state between
  log lines any more. Url and reason come typed from gg_merge

## What the watch reports

- A pull request with url: `Merge manually: <url> (<org>/<repo>)` in
  yellow, and `<org>/<repo> <url>` appended to `manual_merges.txt`
- A pull request without url: `Merge manually: the pull request of
  <org>/<repo> (<reason>)`. It is not written to the file, because nobody
  could open it from there
- Each pull request once; `--continue` reads the file and reports nothing
  twice
- New: Azure DevOps pull requests whose auto-complete a policy rejects are
  reported too. Before the run, `AutoMergeCheck` still checks GitHub repos
  only

## Windows paths

- `RepoHost` compares a url that gg cannot attribute, like a local path,
  as it is. It no longer counts a run of backslashes as one
- gg_multi_core now returns a Windows-path remote without doubled
  backslashes, so the workaround is not needed

## A patch release

- `ManualMergeWatch.call` takes a `ManualMerge` instead of a log message;
  the typedef `MergeStep` gets a required `onManualMerge`
- Nobody outside this package uses them, so the release is a patch
- Tests: the watch reports in its own line, each pull request once, names
  repo and reason without url and writes only pull requests with url to
  the file; `RepoMaintainer` hands the callback to the merge step, or one
  that does nothing when none is given

## Dependency updates

- gg_merge 3.11: new types `ManualMerge` (`url` or null, `reason`) and
  `OnManualMerge`; a rejected auto-complete on Azure DevOps is now logged
  and reported. gg_merge is a direct dependency now
- gg_one_do_publish 2.16: `DoPublish(onManualMerge:)` hands the callback to
  the merge; also a direct dependency now
- gg_multi_core 4.22: `RepoFolderResolver.configValue` reads a config
  value the way git writes it, so `remoteUrl` returns a Windows path as it
  was given

## Open Points

- A skill that reads `manual_merges.txt` does not see a pull request
  without url; it shows only in the console
