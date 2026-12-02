<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Die Pull Requests nennen, die von Hand gemergt werden müssen

## Motivation

- `gg do maintain` mergt jedes geänderte Repo über einen Pull Request mit
  Auto-Merge. Ein GitHub-Repo ohne Auto-Merge lässt seinen Pull Request
  offen, und gg wartet ohne Zeitlimit darauf
- Der einzige Hinweis war eine Zeile in der grauen Spur des Repos, zwischen
  den Zeilen aller anderen Repos, die gleichzeitig laufen. Der Lauf sah aus,
  als hinge er
- 21 der 111 GitHub-Repos im Ocean können nicht von selbst mergen: Die
  meisten DNA-Layer haben keine Branch-Regeln auf main

## Strategie

- Diese Repos vor dem Lauf nennen, mit dem Grund
- Jeden solchen Pull Request in einer eigenen Zeile melden, sobald er offen
  ist, und ihn in einer Datei festhalten, die Mensch oder Skill lesen kann
- Nie in gg mergen: Der Merge bleibt eine menschliche Entscheidung

## Vor dem Lauf

- `AutoMergeCheck` liest die Repo-Einstellungen und die Regeln des
  main-Branchs über `gh api`: Auto-Merge erlaubt, Squash-Merges erlaubt,
  eine Regel, auf die ein Pull Request wartet — ein Pflicht-Check oder ein
  Pflicht-Review — oder ein Branch-Schutz
- Den Schutz liest es am Branch, das braucht nur Leserechte; was sich nicht
  lesen lässt, wird nicht behauptet
- Es liest acht Repos gleichzeitig, damit GitHub die Anfragen nicht abweist
- Azure DevOps schließt einen Pull Request selbst ab und wird nicht
  geprüft; ein Probelauf mergt nichts und prüft nichts

## Während des Laufs

- `ManualMergeWatch` liest das Log jedes Repos. Sobald gg sagt, dass
  Auto-Merge nicht verfügbar ist, oder um den Merge bittet, gibt es gelb
  `Merge manually: <url> (<org>/<repo>)` aus, außerhalb der Spur
- Es hängt die Zeile an `<ticket>/.gg/maintain_logs/manual_merges.txt` an;
  `--continue` liest die Datei und meldet nichts doppelt
- Es zählen nur Links auf Pull Requests, auf GitHub und auf Azure DevOps

## Unter Windows

- Die Checkouts von Repos, deren Remote ein lokaler Windows-Pfad ist,
  wurden nicht gefunden, deshalb scheiterten die Tests unter Windows.
  `.git/config` verdoppelt die Backslashes eines solchen Pfads; eine Folge
  von Backslashes zählt jetzt als einer

## Offene Punkte

- `RepoFolderResolver.remoteUrl` in gg_multi_core liest `.git/config`, ohne
  seine Escapes aufzulösen; das ist die eigentliche Ursache unter Windows
- Der Watch liest die Log-Texte von gg; ein Rückruf aus gg_merge wäre
  robuster
