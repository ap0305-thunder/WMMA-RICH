projectRoot = ParentDirectory[DirectoryName[$InputFileName]];
(* 2026-12-15: Quiet without Check. In a kernel without front end RICH.wl and inputDataForRICH.wl send
   notebook options to EvaluationNotebook[] while loading; the messages made Check return $Failed
   although the load succeeded. The loader returns True (bootstrap done), Null (auto-load skipped)
   or $Failed. *)
loadResult = Quiet @ Get[FileNameJoin[{projectRoot, "src", "LoadProject.wl"}]];
VerificationTest[MemberQ[{True, Null}, loadResult], True, TestID -> "project-loader-completes"]
VerificationTest[MemberQ[$Packages, "myNotebookInit`"], True, TestID -> "myNotebookInit-loaded"]
VerificationTest[MemberQ[$Packages, "base`"], True, TestID -> "base-loaded"]
