(* ::Package:: *)
(* CompareOpticsRuns.wls -- compare two headless optics.nb runs of validation/RunOpticsCheck.wls (2026-12-16).

       wolframscript -file validation\CompareOpticsRuns.wls <reference> <run> [relTol]

   <reference>, <run>: a results.wxf file, or a folder holding one (a run folder of RunOpticsCheck.wls, or a
   reference file tests/reference/optics/<tag>.wxf). relTol: relative tolerance on numbers (default 1e-9; the
   runs are deterministic: gun source, seeded calcRICHYield).
   Compared: configuration and run options, stop message, optics definition file, geometry, yield (calcRICHYield),
   source (track directions, wavelengths), hits on the focal surface (allPhotonHitsOnTheFS2D) and the per-track
   performance table (allResults). 2026-12-20: and the quartic back-tracing (BackTrace: statistics, per-track table,
   geometry checks; its time excluded), when the reference has it. Exit code 0 when everything agrees, 1 otherwise. *)

Begin["CompareOptics`"];
args = Which[
  ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 1, Rest[$ScriptCommandLine],
  True, Module[{pos = Position[$CommandLine, s_String /; StringEndsQ[s, "CompareOpticsRuns.wls"]]},
    If[pos === {}, {}, Drop[$CommandLine, pos[[1, 1]]]]]];
If[Length[args] < 2, Print["usage: wolframscript -file validation\\CompareOpticsRuns.wls <reference> <run> [relTol]"]; Exit[2]];
relTol = If[Length[args] >= 3, ToExpression[args[[3]]], 10.^-9];
resultsFile[p_String] := Which[DirectoryQ[p], FileNameJoin[{p, "results.wxf"}], True, p];
load[p_String] := With[{f = resultsFile[p]}, If[FileExistsQ[f], Import[f, "WXF"], Print["missing: ", f]; Exit[2]]];
ref = load[args[[1]]]; run = load[args[[2]]];

(* numbers: relative difference with an absolute floor (coordinates near 0); everything else: SameQ *)
diff[a_?(NumericQ[#] && Im[#] == 0 &), b_?(NumericQ[#] && Im[#] == 0 &)] := N[Abs[a - b]/Max[1., Abs[a], Abs[b]]];
diff[a_List, b_List] /; Length[a] == Length[b] := Max[0., MapThread[diff, {a, b}]];
diff[a_Association, b_Association] /; Sort[Keys[a]] === Sort[Keys[b]] := Max[0., diff[a[#], b[#]] & /@ Keys[a]];
diff[a_, b_] := If[a === b, 0., Infinity];
(* Module-local symbols left in the results (e.g. deltaThetaC$137378 in allResults, 2026-12-16) are numbered
   differently in every run: compare them without the number *)
noModuleNumbers[e_] := e /. s_Symbol /; StringMatchQ[SymbolName[Unevaluated[s]], __ ~~ "$" ~~ DigitCharacter ..] :>
  StringReplace[SymbolName[Unevaluated[s]], "$" ~~ DigitCharacter .. ~~ EndOfString -> "$"];
ref = noModuleNumbers[ref]; run = noModuleNumbers[run];
(* 2026-12-23: the names changed: opticsVersion -> opticsType, sourceType (the source) -> whichSource, and sourceType is now
   the kind of source. A run written before is given the new names (its source type is the first of that source, the only
   one there was), so that the baselines written before stay valid. tagString contains these names: not compared. *)
newNames[a_Association] := Module[{b = KeyDrop[a, "tagString"]},
  If[KeyExistsQ[b, "opticsVersion"], b["opticsType"] = b["opticsVersion"]; b = KeyDrop[b, "opticsVersion"]];
  If[KeyExistsQ[b, "sourceType"] && ! KeyExistsQ[b, "whichSource"],
    b["whichSource"] = b["sourceType"];
    b["sourceType"] = Lookup[<|"gun" -> "focus", "chr" -> If[Lookup[b, "detectorFamily", "LHCb"] === "ARC", "ARC", "LHCb"]|>, b["whichSource"], "standard"]];
  b];
newNames[x_] := x;
Do[ref[k] = newNames[ref[k]]; run[k] = newNames[run[k]], {k, {"RunOptions", "Geometry"}}];
(* 2026-12-30: the two angles of a track: thetaY -> thetaTrnsvrs, thetaX -> thetaThrdDim, in the tables and in the keys. The tracks of the
   source (theThetas) are now {thetaTrnsvrs, thetaThrdDim}, they were the other way round. A run written before is given the new names
   and the new order, so that the baselines written before stay valid *)
newAngleNames[a_Association] := KeyMap[newAngleNames, Map[newAngleNames, a]];
newAngleNames[l_List] := If[ArrayQ[l, _, NumericQ], l, Map[newAngleNames, l]];
newAngleNames["thetaY"] = "thetaTrnsvrs"; newAngleNames["thetaX"] = "thetaThrdDim"; newAngleNames[x_] := x;
newAngles[r_Association] := Module[{b = r},
  If[FreeQ[Lookup[r, "AllResults", {}], "thetaY"], Return[r]];
  Do[If[KeyExistsQ[b, k], b[k] = newAngleNames[b[k]]], {k, {"AllResults", "BackTrace", "BackTraceEmissionMatrix"}}];
  If[MatchQ[b["Source"], _Association] && MatchQ[b["Source"]["theThetas"], {{_, _} ..}], b["Source"] = Append[b["Source"], "theThetas" -> Map[Reverse, b["Source"]["theThetas"]]]];
  b];
ref = newAngles[ref]; run = newAngles[run];

items = {
  {"Configuration", ref["Configuration"], run["Configuration"]},
  {"Stopped", ref["Stopped"], run["Stopped"]},
  {"RunOptions (tagString excluded)", ref["RunOptions"], run["RunOptions"]},
  {"OpticsDefinition file", Quiet@ref["OpticsDefinition"]["file"], Quiet@run["OpticsDefinition"]["file"]},
  {"Geometry", ref["Geometry"], run["Geometry"]},
  {"Yield (calcRICHYield)", ref["Yield"], run["Yield"]},
  {"Source", ref["Source"], run["Source"]},
  {"SourceRays (Length[mySource])", ref["SourceRays"], run["SourceRays"]},
  {"HitsOnTheFS2D", ref["HitsOnTheFS2D"], run["HitsOnTheFS2D"]},
  {"AllResults", ref["AllResults"], run["AllResults"]},
  {"FocusingErrorAngleRingAll", ref["FocusingErrorAngleRingAll"], run["FocusingErrorAngleRingAll"]},
  {"Ellipse", ref["Ellipse"], run["Ellipse"]},
  (* 2026-12-20: the back-tracing (docs/archive/BACKTRACING.md, step 4). Its residuals with the true emission point are rounding
     noise (1e-13 rad, 1e-12 mm): the absolute floor of diff (numbers below 1 compared to relTol absolute) takes them.
     A reference written before 2026-12-20 has no BackTrace: not compared. *)
  If[KeyExistsQ[ref, "BackTrace"],
    {"BackTrace (time excluded)", If[AssociationQ[ref["BackTrace"]], KeyDrop[ref["BackTrace"], "Seconds"], ref["BackTrace"]],
      If[AssociationQ[run["BackTrace"]], KeyDrop[run["BackTrace"], "Seconds"], Lookup[run, "BackTrace", Missing["KeyAbsent"]]]},
    Nothing],
  (* 2026-12-21: the emission-point matrix of the back-tracing; a reference written before has none: not compared *)
  If[KeyExistsQ[ref, "BackTraceEmissionMatrix"],
    {"BackTraceEmissionMatrix", ref["BackTraceEmissionMatrix"], Lookup[run, "BackTraceEmissionMatrix", Missing["KeyAbsent"]]},
    Nothing]};
(* 2026-12-20: a difference on one line, 3 digits: 3.e-13 (NumberForm of a small number takes two lines) *)
sci[x_] := If[x == 0, "0.", ToString[ScientificForm[N[x], 3, NumberFormat -> (If[#3 === "", #1, #1 <> "e" <> #3] &)]]];
rows = Map[With[{d = diff[#[[2]], #[[3]]]},
    {#[[1]], d <= relTol, d, Which[ListQ[#[[2]]], Length[#[[2]]], AssociationQ[#[[2]]], Length[#[[2]]], True, ""]}] &, items];
Print["reference: ", resultsFile[args[[1]]]];
Print["run:       ", resultsFile[args[[2]]]];
Print["relative tolerance ", relTol];
Scan[Print[StringPadRight[#[[1]], 36], If[#[[2]], "  ok      ", "  DIFFERS "], "max rel. diff ",
    If[#[[3]] === Infinity, "structure/value differs", sci[#[[3]]]],
    If[#[[4]] =!= "", "   (" <> ToString[#[[4]]] <> " entries)", ""]] &, rows];
allOk = AllTrue[rows, #[[2]] &];
Print[If[allOk, "ALL AGREE", "DIFFERENCES FOUND"]];
Exit[If[allOk, 0, 1]];
