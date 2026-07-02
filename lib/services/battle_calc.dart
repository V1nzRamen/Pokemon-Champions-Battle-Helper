import 'dart:math';
import '../data/type_chart.dart';
import '../models/pokemon.dart';

double singleTypeMultiplier(String attackType, List<String> defenderTypes) {
  double mult = 1.0;
  for (final dt in defenderTypes) {
    mult *= kTypeChart[attackType]?[dt] ?? 1.0;
  }
  return mult;
}

double typeMultiplier(List<String> attackerTypes, List<String> defenderTypes) {
  double best = 0;
  for (final atkT in attackerTypes) {
    final mult = singleTypeMultiplier(atkT, defenderTypes);
    if (mult > best) best = mult;
  }
  return best;
}

double defensiveMultiplier(List<String> myTypes, List<String> oppTypes) {
  double worst = 0;
  for (final oppT in oppTypes) {
    final mult = singleTypeMultiplier(oppT, myTypes);
    if (mult > worst) worst = mult;
  }
  return worst;
}

Map<String, double> defensiveTypeProfile(List<String> defenderTypes) {
  return {for (final t in kAllTypes) t: singleTypeMultiplier(t, defenderTypes)};
}

String fmtMult(double x) {
  if (x == x.roundToDouble()) return "x${x.toInt()}";
  return "x$x";
}

/// Heuristic win-chance estimate (5%-95%), same curve as the Python version.
double estimateWinPct(double atk, double dfn) {
  final safeDfn = dfn > 0 ? dfn : 0.25;
  final ratio = atk / safeDfn;
  final logRatio = log(max(ratio, 1e-4)) / log(2);
  final pct = 50 + logRatio * 14;
  return pct.clamp(5.0, 95.0);
}

class ScoredPick {
  final double score, atk, dfn;
  final String name;
  ScoredPick(this.score, this.atk, this.dfn, this.name);
}

double? teamWinPct(List<ScoredPick> scoredEntries) {
  if (scoredEntries.isEmpty) return null;
  final top = scoredEntries.first;
  return estimateWinPct(top.atk, top.dfn);
}

// ---------------------------------------------------------------------
// TEAM PREVIEW SYNERGY ANALYZER
// ---------------------------------------------------------------------

class SharedWeakness {
  final String type;
  final int count;
  final List<String> members;
  SharedWeakness(this.type, this.count, this.members);
}

List<SharedWeakness> sharedWeaknessCheck(
    List<String> enemyTeam, Map<String, Pokemon> pokedex,
    {double threshold = 2.0, int minShared = 2}) {
  final weakMembers = {for (final t in kAllTypes) t: <String>[]};
  for (final name in enemyTeam) {
    final profile = defensiveTypeProfile(pokedex[name]!.types);
    profile.forEach((t, mult) {
      if (mult >= threshold) weakMembers[t]!.add(name);
    });
  }
  final results = weakMembers.entries
      .where((e) => e.value.length >= minShared)
      .map((e) => SharedWeakness(e.key, e.value.length, e.value))
      .toList();
  results.sort((a, b) => b.count.compareTo(a.count));
  return results;
}

class ThreatEntry {
  final String moveType;
  final double weight;
  ThreatEntry(this.moveType, this.weight);
}

List<ThreatEntry> threatMatrixCheck(
    List<String> myTeam, List<String> enemyTeam, Map<String, Pokemon> pokedex,
    {double usageFloor = 5.0}) {
  final typeWeight = <String, double>{};
  for (final name in enemyTeam) {
    for (final move in pokedex[name]!.metaMoves) {
      final mtype = move.type;
      final usage = move.usagePct;
      if (mtype != null && usage >= usageFloor) {
        typeWeight[mtype] = (typeWeight[mtype] ?? 0) + usage;
      }
    }
  }
  final unanswered = <ThreatEntry>[];
  typeWeight.forEach((mtype, weight) {
    final covered = myTeam.any(
        (m) => singleTypeMultiplier(mtype, pokedex[m]!.types) < 1.0);
    if (!covered) unanswered.add(ThreatEntry(mtype, weight));
  });
  unanswered.sort((a, b) => b.weight.compareTo(a.weight));
  return unanswered;
}

class LeadDetail {
  final String name;
  final double score;
  final int offenseHits, defenseHits;
  final double moveRisk;
  LeadDetail(this.name, this.score, this.offenseHits, this.defenseHits, this.moveRisk);
}

List<LeadDetail> rankBestLeads(
    List<String> myTeam, List<String> enemyTeam, Map<String, Pokemon> pokedex,
    {int topN = 3}) {
  final enemyMoveWeight = <String, double>{};
  for (final ename in enemyTeam) {
    for (final move in pokedex[ename]!.metaMoves) {
      final mtype = move.type;
      if (mtype != null) {
        enemyMoveWeight[mtype] = (enemyMoveWeight[mtype] ?? 0) + move.usagePct;
      }
    }
  }

  final scored = <LeadDetail>[];
  for (final myName in myTeam) {
    final myTypes = pokedex[myName]!.types;
    int offenseHits = 0, defenseHits = 0;
    for (final ename in enemyTeam) {
      final eTypes = pokedex[ename]!.types;
      if (typeMultiplier(myTypes, eTypes) >= 2.0) offenseHits++;
      if (typeMultiplier(eTypes, myTypes) >= 2.0) defenseHits++;
    }
    double moveRisk = 0;
    enemyMoveWeight.forEach((mtype, weight) {
      if (singleTypeMultiplier(mtype, myTypes) >= 2.0) moveRisk += weight;
    });
    final score = (offenseHits * 2) - (defenseHits * 2) - (moveRisk / 50.0);
    scored.add(LeadDetail(myName, score, offenseHits, defenseHits,
        double.parse(moveRisk.toStringAsFixed(1))));
  }
  scored.sort((a, b) => b.score.compareTo(a.score));
  return scored.take(topN).toList();
}

// ---------------------------------------------------------------------
// GACHA CORE DRAFT WHEEL
// ---------------------------------------------------------------------

Map<String, int> teamWeaknessCounter(List<String> team, Map<String, Pokemon> pokedex,
    {double threshold = 2.0}) {
  final counter = <String, int>{};
  for (final name in team) {
    final profile = defensiveTypeProfile(pokedex[name]!.types);
    profile.forEach((t, mult) {
      if (mult >= threshold) counter[t] = (counter[t] ?? 0) + 1;
    });
  }
  return counter;
}

class ScoreReason {
  final double score;
  final String reason;
  ScoreReason(this.score, this.reason);
}

ScoreReason typeSynergyScore(
    String candidateName, List<String> currentTeam, Map<String, Pokemon> pokedex) {
  if (currentTeam.isEmpty) {
    return ScoreReason(0.0, "no teammates yet to synergize with");
  }
  final weaknesses = teamWeaknessCounter(currentTeam, pokedex);
  if (weaknesses.isEmpty) {
    return ScoreReason(0.0, "current team has no shared weaknesses to patch");
  }
  final candTypes = pokedex[candidateName]!.types;
  double score = 0.0;
  MapEntry<String, int>? bestCover;
  for (final entry in weaknesses.entries) {
    final t = entry.key, count = entry.value;
    final mult = singleTypeMultiplier(t, candTypes);
    if (mult <= 0.5) {
      final contribution = count * (mult == 0 ? 1.0 : 0.6);
      score += contribution;
      if (bestCover == null || count > bestCover.value) {
        bestCover = MapEntry(t, count);
      }
    }
  }
  String reason;
  if (bestCover != null) {
    reason = "resists/blocks ${bestCover.key}, which ${bestCover.value} of your current teammates are weak to";
  } else {
    reason = "doesn't patch any of your team's current shared weaknesses";
  }
  return ScoreReason(score, reason);
}

ScoreReason statSynergyScore(String candidateName, Map<String, Pokemon> pokedex) {
  final stats = pokedex[candidateName]!.baseStats;
  final speedScore = min(stats.speed / 150.0, 1.0);
  final atk = stats.attack, spa = stats.spAtk;
  double balanceScore = 0.0;
  if (atk + spa > 0) {
    balanceScore = 1.0 - ((atk - spa).abs() / (atk + spa));
  }
  final total = speedScore + balanceScore;
  final reason = speedScore >= balanceScore
      ? "strong Speed stat (${stats.speed.toStringAsFixed(0)})"
      : "balanced Atk/SpA split (${stats.attack.toStringAsFixed(0)}/${stats.spAtk.toStringAsFixed(0)})";
  return ScoreReason(total, reason);
}

ScoreReason scoreCandidate(
    String candidateName, List<String> currentTeam, Map<String, Pokemon> pokedex,
    {double typeWeight = 1.5, double statWeight = 1.0}) {
  final t = typeSynergyScore(candidateName, currentTeam, pokedex);
  final s = statSynergyScore(candidateName, pokedex);
  final weightedT = t.score * typeWeight;
  final weightedS = s.score * statWeight;
  final total = weightedT + weightedS;
  final reason = weightedT >= weightedS ? t.reason : s.reason;
  return ScoreReason(total, reason);
}
