<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Name the pull requests that need a manual merge

## Motivation

- `gg do maintain` merges every changed repo through a pull request with
  auto-merge. A GitHub repo without auto-merge leaves its pull request
  open, and gg waits for it without a time limit
- The only hint was one line in the gray lane of the repo, among the lines
  of every other repo running at the same time. The run looked as if it
  hung
- 21 of the 111 GitHub repos of the ocean cannot merge on their own: most
  DNA layers have no branch rules on main

## Strategy

- Name these repos before the run, with the reason
- Report each such pull request in its own line as soon as it is open, and
  keep it in a file a person or a skill can read
- Never merge it in gg: the merge stays a human decision

## Before the run

- `AutoMergeCheck` reads the repo settings and the rules of the main branch
  through `gh api`: auto-merge allowed, squash merges allowed, a rule a pull
  request waits for — a required check or review — or a branch protection
- The protection is read from the branch, which needs read rights only;
  what cannot be read is not claimed
- Eight repos are read at a time, so GitHub does not reject the requests
- Azure DevOps completes a pull request on its own and is not checked; a dry
  run merges nothing and checks nothing

## During the run

- `ManualMergeWatch` reads the log of each repo. Once gg says that
  auto-merge is not available, or asks to merge, it prints
  `Merge manually: <url> (<org>/<repo>)` in yellow, outside the lane
- It appends the line to `<ticket>/.gg/maintain_logs/manual_merges.txt`;
  `--continue` reads the file and reports nothing twice
- Only links of pull requests count, on GitHub and on Azure DevOps

## On Windows

- The checkouts of repos whose remote is a local Windows path were not
  found, so the tests failed on Windows. `.git/config` doubles the
  backslashes of such a path; a run of backslashes now counts as one

## Open Points

- `RepoFolderResolver.remoteUrl` in gg_multi_core reads `.git/config`
  without resolving its escapes; that is the actual cause on Windows
- The watch reads gg's log texts; a callback from gg_merge would be sturdier
