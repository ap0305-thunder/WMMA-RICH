projectRoot = ParentDirectory[DirectoryName[$InputFileName]];
(* 2026-12-15: the loader test checks that the default RICH case is loaded (Get of LoadProject.wl returns Null
   whatever happens, its last line ends with a semicolon) and that loading raises no message other than
   FrontEndObject::notavail, which a kernel without front end raises once. A syntax error or a failing
   definition in src/ shows up here. *)
loadData = EvaluationData[Get[FileNameJoin[{projectRoot, "src", "LoadProject.wl"}]]];
VerificationTest[MemberQ[$Packages, "rich`"], True, TestID -> "project-loader-completes"]
VerificationTest[
  Complement[
    Replace[loadData["MessagesExpressions"], Hold[Message[MessageName[s_, t_], ___]] :> SymbolName[Unevaluated[s]] <> "::" <> t, {1}],
    {"FrontEndObject::notavail"}],
  {},
  TestID -> "project-loader-no-unexpected-messages"
]
VerificationTest[MemberQ[$Packages, "myNotebookInit`"], True, TestID -> "myNotebookInit-loaded"]
VerificationTest[MemberQ[$Packages, "base`"], True, TestID -> "base-loaded"]
