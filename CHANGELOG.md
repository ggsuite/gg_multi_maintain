# Changelog

## Unreleased

### Changed

- Take manual merges from gg_merge instead of the log

ManualMergeWatch gets each pull request through the onManualMerge callback of DoPublish
No log text of gg is parsed any more; Azure DevOps pull requests without auto-complete are reported too
RepoHost compares remotes as gg_multi_core reads them, without its own backslash workaround
ManualMergeWatch.call and MergeStep take the ManualMerge of gg_merge; nothing outside this package uses them, so a patch

## 0.3.1 - 2026-12-02

### Changed

- Take gg_lang 0.9

## 0.3.0 - 2026-12-02

### Added

- Name the repos whose pull requests need a manual merge before a run, and
report each such pull request in its own line and in
`.gg/maintain_logs/manual_merges.txt` as soon as it is open

### Changed

- Upgrade the SDK and the DNA and run migrate_doc_structure.dart

### Fixed

- Find the checkouts of repos with a local Windows path as remote

## 0.2.3 - 2026-11-27

### Added

- Add --run to run a script in every repo

### Changed

- Run the script once per repo, document it

## 0.2.2 - 2026-11-23

### Changed

- Blog about the maintenance ticket, German README

### Removed

- Maintain the repos in a normal ticket, add --continue

## 0.2.1 - 2026-11-20

### Added

- Add the blog post on npm install without audit

### Changed

- Install npm dependencies without audit and fund

## 0.2.0 - 2026-11-15

### Added

- Add the blog post on merging into main

### Changed

- Describe the merge in the library docs

### Removed

- Merge maintained repos into main instead of publishing

## 0.1.1 - 2026-11-15

### Added

- Add the blog post on gg dna upgrade

### Changed

- Regenerate the DNA with gg dna upgrade

## 0.1.0 - 2026-11-15

### Added

- Add --nightly and a report of a failed run
- Add the blog post about the nightly build
- Add the German blog post about the nightly build

## 0.0.2 - 2026-10-28

### Added

- Add the initial version
- Add gg do maintain: run SDK, DNA and dependency upgrades in all ocean repos in parallel and publish every changed repo
