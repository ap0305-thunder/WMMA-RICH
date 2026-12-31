#!/usr/bin/env wolframscript
(* SyncTestEnvironment.wls -- keep the owner's test-environment copy aligned with this project. Created 2026-12-17.

   The test environment is a second copy of the project (by default the folder WolframMMAProjectRICH-test-environment
   next to the project folder) where the owner runs the notebooks in the front end, as an independent cross-check.
   This project folder is the master: files go one way only, project -> test environment.

   What is aligned: myStyle.nb, src\ and notebooks\ (with their subfolders), which is all the code needs to run.
   Never copied: the _save folders, the *-save.* copies and the files of ignoredFiles (below). Never touched: output\, backups\ and any other folder of the
   test environment.

   For each file of the project:
     - missing in the test environment -> copied;
     - identical -> nothing to do;
     - different -> the project version is copied over it. Before that, if the test-environment file is not exactly what
       the last sync copied there (it was edited there, or a notebook was saved there after a run), it is first moved
       to the _save folder next to it as <name>--yyyy-mm-dd--HHMM-save.<ext> (".bak" appended except for notebooks),
       so nothing done in the test environment is lost.
   A file of the test environment that the project no longer has is moved to _save in the same way (never deleted).
   What the last sync copied is recorded, file by file, as a SHA-256 checksum (a fingerprint of the file content) in
   sync-manifest.json at the top of the test environment.

   2026-12-20 (owner's request: check the test environment first, and ask which direction to sync): before copying
   anything, the script looks for changes made in the test environment since the last sync: a file that differs from
   the project and is not what the last sync copied there, or a file the project does not have. If there is one, it
   lists them and stops, changing nothing (exit code 2), so that the owner decides the direction:
     - project -> test environment: run again with -to-test; the test-environment versions are kept in _save as above;
     - test environment -> project: copy the files to keep into the project by hand (the project versions kept in
       src\_save or notebooks\_save), check them, then run the sync again.

   Usage (from the project folder):
     wolframscript -file tools\SyncTestEnvironment.wls            align the test environment; stop if it has changes
     wolframscript -file tools\SyncTestEnvironment.wls -to-test   align, also over changes made in the test environment
     wolframscript -file tools\SyncTestEnvironment.wls -check     only report the differences; change nothing
   An optional last argument gives another test-environment folder.
   Close the test-environment notebooks in the front end before aligning: a notebook left open and saved again
   afterwards would replace the aligned copy (the next sync would keep it in _save and restore the project version). *)

(*=========================================================================*)
(* SETTINGS                                                                *)
(*=========================================================================*)
(* $ScriptCommandLine is {wolframscript.exe, "-file", this script, arguments...} when run with -file, and
   {this script, arguments...} when run directly: keep what comes after the name of this script *)
arguments = $ScriptCommandLine;
While[Length[arguments] > 0 && ! StringEndsQ[First[arguments], "SyncTestEnvironment.wls"], arguments = Rest[arguments]];
If[Length[arguments] > 0, arguments = Rest[arguments]];
checkOnly = MemberQ[arguments, "-check"];
toTest = MemberQ[arguments, "-to-test"];   (* 2026-12-20: align also over changes made in the test environment *)
(* the optional folder argument; on Windows wolframscript also appends "wolframscript" (from the #! first line):
   ignore it *)
otherArguments = Select[arguments, ! StringStartsQ[#, "-"] && # =!= "wolframscript" &];

projectRoot = ParentDirectory[DirectoryName[$InputFileName]];
If[Length[otherArguments] > 0,
  testRoot = ExpandFileName[otherArguments[[1]]],
  testRoot = FileNameJoin[{ParentDirectory[projectRoot], FileNameTake[projectRoot] <> "-test-environment"}]
];
manifestFile = FileNameJoin[{testRoot, "sync-manifest.json"}];
mirroredFolders = {"src", "notebooks"};

(* safety checks: the test environment must exist and be a separate folder, neither inside the project nor containing
   it (the project is inside OneDrive: never copy the folder into itself) *)
insideQ[inner_, outer_] := StringStartsQ[ToLowerCase[inner] <> "\\", ToLowerCase[outer] <> "\\"];
If[! DirectoryQ[testRoot],
  Print["No test-environment folder: ", testRoot]; Exit[1]];
If[insideQ[testRoot, projectRoot] || insideQ[projectRoot, testRoot],
  Print["The test environment must be a separate folder, neither inside the project nor containing it: ", testRoot];
  Exit[1]];

(*=========================================================================*)
(* HELPERS                                                                 *)
(*=========================================================================*)
(* skippedQ[relativePath]: True for the files that are never copied: anything inside a _save folder, the
   *-save.* copies, and the ignored files *)
(* 2026-12-30 (owner's request): files to ignore, neither copied nor moved nor reported. tests.nb: a temporary work notebook of the
   owner in the test environment, to be deleted later *)
ignoredFiles = {"notebooks\\tests.nb"};
skippedQ[relativePath_] := MemberQ[ignoredFiles, relativePath] || MemberQ[FileNameSplit[relativePath], "_save"] ||
  StringMatchQ[FileNameTake[relativePath], "*-save.*"];

(* mirroredFiles[root]: the files to align under root, as paths relative to root, e.g. "src\\RICH.wl" *)
mirroredFiles[root_] := Module[{files, all, file, relativePath, folder, i, j},
  files = {};
  If[FileExistsQ[FileNameJoin[{root, "myStyle.nb"}]], AppendTo[files, "myStyle.nb"]];
  Do[
    folder = FileNameJoin[{root, mirroredFolders[[j]]}];
    If[DirectoryQ[folder],
      all = FileNames["*", folder, Infinity];
      Do[
        file = all[[i]];
        If[! DirectoryQ[file],
          relativePath = StringDrop[file, StringLength[root] + 1];
          If[! skippedQ[relativePath], AppendTo[files, relativePath]]],
        {i, 1, Length[all]}]],
    {j, 1, Length[mirroredFolders]}];
  Sort[files]
];

(* checksum[file]: the SHA-256 checksum of the file content, as 64 hexadecimal digits *)
checksum[file_] := IntegerString[FileHash[file, "SHA256"], 16, 64];

(* manifestKey[relativePath]: the key of a file in sync-manifest.json (forward slashes) *)
manifestKey[relativePath_] := StringReplace[relativePath, "\\" -> "/"];

(* saveName[file]: the name under which a test-environment file is kept, in the _save folder next to it:
   <name>--yyyy-mm-dd--HHMM-save.<ext>, ".bak" appended except for notebooks (CLAUDE.md) *)
saveName[file_] := Module[{folder, name, extension, stamp, target},
  folder = FileNameJoin[{DirectoryName[file], "_save"}];
  name = FileBaseName[file];
  extension = FileExtension[file];
  stamp = DateString[{"Year", "-", "Month", "-", "Day", "--", "Hour", "Minute"}];
  target = FileNameJoin[{folder, name <> "--" <> stamp <> "-save." <> extension <> If[extension === "nb", "", ".bak"]}];
  (* a second save of the same file in the same minute: add the seconds *)
  If[FileExistsQ[target],
    stamp = DateString[{"Year", "-", "Month", "-", "Day", "--", "Hour", "Minute", "Second"}];
    target = FileNameJoin[{folder, name <> "--" <> stamp <> "-save." <> extension <> If[extension === "nb", "", ".bak"]}]];
  target
];

(* keep[file]: move a test-environment file to its _save folder; gives the new name *)
keep[file_] := Module[{target},
  target = saveName[file];
  If[! DirectoryQ[DirectoryName[target]], CreateDirectory[DirectoryName[target], CreateIntermediateDirectories -> True]];
  RenameFile[file, target];
  target
];

(* copyOver[source, target]: copy a project file to the test environment, replacing the old copy *)
copyOver[source_, target_] := (
  If[! DirectoryQ[DirectoryName[target]], CreateDirectory[DirectoryName[target], CreateIntermediateDirectories -> True]];
  CopyFile[source, target, OverwriteTarget -> True]
);

(*=========================================================================*)
(* COMPARE AND ALIGN                                                       *)
(*=========================================================================*)
If[FileExistsQ[manifestFile], manifest = Import[manifestFile, "RawJSON"], manifest = <||>];
If[! AssociationQ[manifest], manifest = <||>];

projectFiles = mirroredFiles[projectRoot];
testFiles = mirroredFiles[testRoot];
newManifest = <||>;
report = {};        (* one line per file that is or would be changed *)
notebooksReplaced = {};

(* 2026-12-20: changes made in the test environment since the last sync; with any of them, stop before copying
   anything, unless -to-test was given (the owner decides the direction).
   changedInTestQ[relativePath]: the test-environment file exists, differs from the project file and is not what the
   last sync copied there (with no sync-manifest.json, every different file counts as changed) *)
changedInTestQ[relativePath_] := Module[{target, targetSum},
  target = FileNameJoin[{testRoot, relativePath}];
  If[! FileExistsQ[target],
    False,
    targetSum = checksum[target];
    targetSum =!= checksum[FileNameJoin[{projectRoot, relativePath}]] &&
      Lookup[manifest, manifestKey[relativePath], None] =!= targetSum]
];
changedInTest = Select[projectFiles, changedInTestQ];
extraInTest = Complement[testFiles, projectFiles];
If[! checkOnly && ! toTest && (changedInTest =!= {} || extraInTest =!= {}),
  Print["project:          ", projectRoot];
  Print["test environment: ", testRoot];
  Print["STOPPED, nothing copied: changes made in the test environment since the last sync"];
  Do[Print["  changed    ", changedInTest[[i]]], {i, 1, Length[changedInTest]}];
  Do[Print["  extra      ", extraInTest[[i]], "   (not in the project)"], {i, 1, Length[extraInTest]}];
  Print["Decide the direction:"];
  Print["  project -> test environment: run again with -to-test (the test-environment versions are kept in _save)"];
  Print["  test environment -> project: copy the files to keep into the project by hand (the project versions kept in",
    " _save), then run the sync again"];
  Exit[2]];

Do[
  relativePath = projectFiles[[i]];
  source = FileNameJoin[{projectRoot, relativePath}];
  target = FileNameJoin[{testRoot, relativePath}];
  sourceSum = checksum[source];
  Which[
    (* 1. missing in the test environment *)
    ! FileExistsQ[target],
      AppendTo[report, "new        " <> relativePath];
      If[! checkOnly, copyOver[source, target]],
    (* 2. identical *)
    checksum[target] === sourceSum,
      Null,
    (* 3. different, and exactly what the last sync copied there: an old copy, replaced *)
    Lookup[manifest, manifestKey[relativePath], None] === checksum[target],
      AppendTo[report, "updated    " <> relativePath];
      If[FileExtension[relativePath] === "nb", AppendTo[notebooksReplaced, relativePath]];
      If[! checkOnly, copyOver[source, target]],
    (* 4. different, and changed in the test environment: kept in _save, then replaced *)
    True,
      If[checkOnly,
        AppendTo[report, "updated    " <> relativePath <> "   (changed in the test environment: would be kept in _save)"],
        AppendTo[report, "updated    " <> relativePath <> "   (changed in the test environment: kept as " <>
          FileNameTake[keep[target]] <> ")"];
        copyOver[source, target]];
      If[FileExtension[relativePath] === "nb", AppendTo[notebooksReplaced, relativePath]]
  ];
  newManifest[manifestKey[relativePath]] = sourceSum,
  {i, 1, Length[projectFiles]}];

(* files of the test environment that the project does not have *)
Do[
  relativePath = testFiles[[i]];
  If[! MemberQ[projectFiles, relativePath],
    If[checkOnly,
      AppendTo[report, "extra      " <> relativePath <> "   (not in the project: would be moved to _save)"],
      AppendTo[report, "extra      " <> relativePath <> "   (not in the project: moved to " <>
        FileNameTake[keep[FileNameJoin[{testRoot, relativePath}]]] <> ")"]]],
  {i, 1, Length[testFiles]}];

If[! checkOnly, Export[manifestFile, newManifest, "RawJSON"]];

(*=========================================================================*)
(* REPORT                                                                  *)
(*=========================================================================*)
Print["project:          ", projectRoot];
Print["test environment: ", testRoot];
Print[Length[projectFiles], " files compared (myStyle.nb, src, notebooks)",
  If[checkOnly, "; -check: nothing changed", ""]];
If[report === {},
  Print["aligned: no differences"],
  Do[Print["  ", report[[i]]], {i, 1, Length[report]}];
  Print[If[checkOnly, "not aligned: ", "aligned: "], Length[report], " file(s)",
    If[checkOnly, " differ", " updated in the test environment"]]];
(* 2026-12-20: what a sync without -to-test would do *)
If[checkOnly && (changedInTest =!= {} || extraInTest =!= {}),
  Print["A sync would stop: ", Length[changedInTest] + Length[extraInTest], " file(s) changed in the test environment",
    " since the last sync; decide the direction first (-to-test, or by hand into the project)"]];
If[! checkOnly && notebooksReplaced =!= {},
  Print["If one of these notebooks is open in the front end, close it without saving and open it again: ",
    StringRiffle[notebooksReplaced, ", "]]];
Exit[0]
