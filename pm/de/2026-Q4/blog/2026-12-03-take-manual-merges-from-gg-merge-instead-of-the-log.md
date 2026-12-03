<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Manuelle Merges von gg_merge übernehmen statt aus dem Log

## Motivation

- Seit gestern nennt `gg do maintain` jeden Pull Request, der auf einen
  Merge von Hand wartet, in einer eigenen gelben Zeile und in
  `.gg/maintain_logs/manual_merges.txt`
- `ManualMergeWatch` fand diese Pull Requests, indem es das Log jedes Repos
  las, mit Mustern für »Auto-merge is not available« und »Please open and
  merge«. Eine neue Formulierung in gg hätte die Meldung still beendet
- Ein Azure-DevOps-Pull-Request, dessen Auto-Complete eine Policy ablehnt,
  wurde gar nicht gemeldet: gg schrieb ihn nicht ins Log
- `RepoHost` umging die doppelten Backslashes, die `.git/config` für einen
  Windows-Pfad schreibt
- Beides waren offene Punkte des gestrigen Beitrags

## Strategie

- Die Pull Requests dort abholen, wo sie entstehen: gg_merge gibt jeden an
  einen Rückruf
- Den Rückruf über das `DoPublish` des Merge-Schritts durchreichen
- Behalten, was ein Mensch sieht: dieselbe Zeile, dieselbe Datei, jeden
  Pull Request einmal
- Die Umgehung streichen, seit gg_multi_core die Config richtig liest

## Der Rückruf ersetzt das Log

- `RepoMaintainer` gibt `onManualMerge` im Merge-Schritt an
  `gg.DoPublish(onManualMerge:)`; `maintain` nimmt ihn als optionalen
  Parameter
- `Maintainer` legt pro Spur einen `ManualMergeWatch` an und übergibt
  dessen `call`. Das Log der Spur geht wieder nur an die Spur
- Der Watch hat keine Muster mehr, entfernt keine Farbcodes und merkt sich
  nichts zwischen Log-Zeilen. URL und Grund kommen typisiert aus gg_merge

## Was der Watch meldet

- Ein Pull Request mit URL: gelb `Merge manually: <url> (<org>/<repo>)`,
  und `<org>/<repo> <url>` wird an `manual_merges.txt` angehängt
- Ein Pull Request ohne URL: `Merge manually: the pull request of
  <org>/<repo> (<reason>)`. Er kommt nicht in die Datei, weil ihn von dort
  niemand öffnen könnte
- Jeder Pull Request einmal; `--continue` liest die Datei und meldet nichts
  doppelt
- Neu: Auch Azure-DevOps-Pull-Requests, deren Auto-Complete eine Policy
  ablehnt, werden gemeldet. Vor dem Lauf prüft `AutoMergeCheck` weiterhin
  nur GitHub-Repos

## Windows-Pfade

- `RepoHost` vergleicht eine URL, die gg keinem Host zuordnen kann, etwa
  einen lokalen Pfad, so wie sie ist. Eine Folge von Backslashes zählt
  nicht mehr als einer
- gg_multi_core liefert ein Remote mit Windows-Pfad jetzt ohne doppelte
  Backslashes, die Umgehung wird nicht mehr gebraucht

## Ein Patch-Release

- `ManualMergeWatch.call` nimmt einen `ManualMerge` statt einer
  Log-Nachricht; der Typedef `MergeStep` bekommt den Pflichtparameter
  `onManualMerge`
- Außerhalb dieses Pakets nutzt sie niemand, deshalb ist das Release ein
  Patch
- Tests: Der Watch meldet in einer eigenen Zeile, jeden Pull Request
  einmal, nennt ohne URL Repo und Grund und schreibt nur Pull Requests mit
  URL in die Datei; `RepoMaintainer` gibt den Rückruf an den
  Merge-Schritt, und ohne Rückruf einen, der nichts tut

## Aktualisierte Abhängigkeiten

- gg_merge 3.11: neue Typen `ManualMerge` (`url` oder null, `reason`) und
  `OnManualMerge`; ein abgelehntes Auto-Complete unter Azure DevOps wird
  jetzt geloggt und gemeldet. gg_merge ist jetzt eine direkte Abhängigkeit
- gg_one_do_publish 2.16: `DoPublish(onManualMerge:)` gibt den Rückruf an
  den Merge; ebenfalls jetzt eine direkte Abhängigkeit
- gg_multi_core 4.22: `RepoFolderResolver.configValue` liest einen
  Config-Wert so, wie git ihn schreibt, also liefert `remoteUrl` einen
  Windows-Pfad so, wie er angegeben wurde

## Offene Punkte

- Ein Skill, der `manual_merges.txt` liest, sieht keinen Pull Request ohne
  URL; der erscheint nur in der Konsole
