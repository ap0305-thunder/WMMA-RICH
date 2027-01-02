(* Project loader for WolframMMAProjectRICH-Git. *)
ClearAll[
  $RICHProjectRoot, $RICHProjectStyleDefinitions, $RICHProjectComponents,
  RICHNotebookStyleDefinitions,
  richDockedCellCases,
  $RICHPathSettings, $RICHPathConfigFile,
  RICHProjectPath, RICHDefaultPathSettings, RICHNormalizePathSettings,
  RICHLoadPathSettings, RICHSavePathSettings, RICHSetPathSettings,
  RICHPathSetting, RICHEnsureDirectory, RICHPathUnder,
  RICHOutputPath, RICHBackupPath, RICHTemporaryPath,
  RICHFrontEndAvailableQ, RICHPathSettingsPanel, configureRICHPaths,
  $RICHNotebookDefaultSettings,
  RICHBootstrap, RICHNotebookBootstrap,
  RICHComponentContexts, RICHResetComponentContexts, RICHComponentChangedQ,
  LoadRICHFiles, LoadRICHCase, LoadRICHProject
];
$RICHProjectRoot = ParentDirectory[DirectoryName[$InputFileName]];
RICHProjectPath[parts__String] := FileNameJoin[{$RICHProjectRoot, parts}];
$RICHProjectStyleDefinitions = With[
  {localStyleSheet = RICHProjectPath["myStyle.nb"]},
  If[FileExistsQ[localStyleSheet], localStyleSheet, "myStyle.nb"]
];

(* FIX 2026-11-12: stylesheet reference to store in project notebooks.
   FrontEnd`FileName[{ParentDirectory}, "myStyle.nb"] is resolved by the Front
   End relative to the notebook's own folder (notebooks/../myStyle.nb), so it
   stays valid when the project is copied, cloned or distributed and does not
   change when another user saves the notebook. Notebooks saved elsewhere
   fall back to $RICHProjectStyleDefinitions (absolute path or name only). *)
RICHNotebookStyleDefinitions[] := RICHNotebookStyleDefinitions[EvaluationNotebook[]];
(* FIX 2026-11-28: the pattern variable was nb_; this file is read in Global`, so it created Global`nb,
   which shadowed myNotebookInit`nb (message nb::shdw when myNotebookInit.wl is loaded). *)
RICHNotebookStyleDefinitions[notebookObject_NotebookObject] := Module[{dir},
  dir = Quiet @ Check[NotebookDirectory[notebookObject], $Failed];
  If[
    StringQ[dir] && FileExistsQ[FileNameJoin[{Quiet @ ParentDirectory[dir], "myStyle.nb"}]],
    FrontEnd`FileName[{ParentDirectory}, "myStyle.nb"],
    $RICHProjectStyleDefinitions
  ]
];
RICHNotebookStyleDefinitions[_] := $RICHProjectStyleDefinitions;

$RICHPathConfigFile = FileNameJoin[{
  $UserBaseDirectory, "ApplicationData", "WolframMMAProjectRICH", "paths.json"
}];

RICHDefaultPathSettings[] := <|
  "OutputDirectory" -> RICHProjectPath["output"],
  "BackupDirectory" -> RICHProjectPath["backups"],
  "TemporaryDirectory" ->
    FileNameJoin[{$TemporaryDirectory, "WolframMMAProjectRICH"}]
|>;

RICHNormalizePathSettings[settings_] := Module[{defaults, supplied},
  defaults = RICHDefaultPathSettings[];
  supplied = If[AssociationQ[settings], KeyTake[settings, Keys[defaults]], <||>];
  supplied = Association @ KeyValueMap[
    If[StringQ[#2] && StringLength[StringTrim[#2]] > 0,
      #1 -> ExpandFileName[#2],
      Nothing
    ] &,
    supplied
  ];
  Join[defaults, supplied]
];

RICHLoadPathSettings[] := Module[{stored},
  stored = If[FileExistsQ[$RICHPathConfigFile],
    Quiet @ Check[Import[$RICHPathConfigFile, "RawJSON"], <||>],
    <||>
  ];
  $RICHPathSettings = RICHNormalizePathSettings[stored]
];

RICHSavePathSettings[] := Module[{configDirectory, result},
  configDirectory = DirectoryName[$RICHPathConfigFile];
  If[! DirectoryQ[configDirectory],
    Quiet @ Check[
      CreateDirectory[configDirectory, CreateIntermediateDirectories -> True],
      Return[$Failed]
    ]
  ];
  result = Quiet @ Check[
    Export[$RICHPathConfigFile, $RICHPathSettings, "RawJSON"],
    $Failed
  ];
  If[result === $Failed, $Failed, $RICHPathConfigFile]
];

RICHSetPathSettings[settings_Association, persist_: True] := Module[{saveResult},
  $RICHPathSettings = RICHNormalizePathSettings[settings];
  Scan[RICHEnsureDirectory, Keys[$RICHPathSettings]];
  saveResult = If[TrueQ[persist], RICHSavePathSettings[], None];
  If[TrueQ[persist] && saveResult === $Failed, Return[$Failed]];
  $RICHPathSettings
];

RICHPathSetting[key_String] := Lookup[
  $RICHPathSettings,
  key,
  Missing["UnknownRICHPathSetting", key]
];

RICHEnsureDirectory::mkdir = "Could not create the configured `1` directory: `2`.";
RICHEnsureDirectory[key_String] := Module[{directory},
  directory = RICHPathSetting[key];
  If[! StringQ[directory], Return[$Failed]];
  If[! DirectoryQ[directory],
    Quiet @ Check[
      CreateDirectory[directory, CreateIntermediateDirectories -> True],
      Message[RICHEnsureDirectory::mkdir, key, directory];
      Return[$Failed]
    ]
  ];
  directory
];

RICHPathUnder[key_String, parts_List] := Module[{root, path, parent},
  root = RICHEnsureDirectory[key];
  If[! StringQ[root], Return[$Failed]];
  path = FileNameJoin[Join[{root}, parts]];
  parent = DirectoryName[path];
  If[! DirectoryQ[parent],
    Quiet @ Check[
      CreateDirectory[parent, CreateIntermediateDirectories -> True],
      Return[$Failed]
    ]
  ];
  path
];

RICHOutputPath[parts__String] :=
  RICHPathUnder["OutputDirectory", {parts}];
RICHBackupPath[parts__String] :=
  RICHPathUnder["BackupDirectory", {parts}];
RICHTemporaryPath[parts__String] :=
  RICHPathUnder["TemporaryDirectory", {parts}];

RICHFrontEndAvailableQ[] := TrueQ[$Notebooks] && MatchQ[
  Quiet @ Check[EvaluationNotebook[], $Failed],
  _NotebookObject
];

RICHPathSettingsPanel[] := Panel @ Column[{
  Style["RICH project paths", Bold],
  Grid[{
    {"Output:", Dynamic @ RICHPathSetting["OutputDirectory"]},
    {"Backups:", Dynamic @ RICHPathSetting["BackupDirectory"]},
    {"Temporary:", Dynamic @ RICHPathSetting["TemporaryDirectory"]}
  }, Alignment -> Left],
  Row[{
    Button["Configure paths...", configureRICHPaths[], Method -> "Queued"],
    Spacer[8],
    Button[
      "Open output",
      With[{directory = RICHEnsureDirectory["OutputDirectory"]},
        If[StringQ[directory], SystemOpen[directory]]
      ],
      Method -> "Queued"
    ]
  }]
}];

configureRICHPaths[] := Module[{},
  If[! RICHFrontEndAvailableQ[],
    Print["configureRICHPaths[] requires the Wolfram Front End."];
    Return[$Failed]
  ];
  CreatePalette[
    DynamicModule[{settings = Association[$RICHPathSettings], status = ""},
      Column[{
        Style["RICH project path settings", 16, Bold],
        Grid[{
          {
            "Output", InputField[Dynamic[settings["OutputDirectory"]], String, FieldSize -> 48],
            Button["Choose...",
              With[{chosen = SystemDialogInput["Directory", settings["OutputDirectory"]]},
                If[StringQ[chosen], settings["OutputDirectory"] = chosen]
              ], Method -> "Queued"]
          },
          {
            "Backups", InputField[Dynamic[settings["BackupDirectory"]], String, FieldSize -> 48],
            Button["Choose...",
              With[{chosen = SystemDialogInput["Directory", settings["BackupDirectory"]]},
                If[StringQ[chosen], settings["BackupDirectory"] = chosen]
              ], Method -> "Queued"]
          },
          {
            "Temporary", InputField[Dynamic[settings["TemporaryDirectory"]], String, FieldSize -> 48],
            Button["Choose...",
              With[{chosen = SystemDialogInput["Directory", settings["TemporaryDirectory"]]},
                If[StringQ[chosen], settings["TemporaryDirectory"] = chosen]
              ], Method -> "Queued"]
          }
        }, Alignment -> Left],
        Row[{
          Button["Project defaults",
            settings = RICHDefaultPathSettings[];
            status = "Project defaults selected."],
          Spacer[8],
          Button["Use Wolfram temporary output",
            settings["OutputDirectory"] =
              FileNameJoin[{$TemporaryDirectory, "WolframMMAProjectRICH", "output"}];
            status = "Temporary output selected."],
          Spacer[8],
          Button["Save",
            If[AssociationQ[RICHSetPathSettings[settings, True]],
              status = "Saved to " <> $RICHPathConfigFile,
              status = "Could not save path settings."
            ], Method -> "Queued"]
        }],
        Dynamic @ Style[status, Darker[Green]],
        Style[
          "Choices are stored per user; the project defaults remain portable.",
          Smaller, Gray
        ]
      }, Spacings -> 1.2]
    ],
    WindowTitle -> "RICH paths",
    Saveable -> False
  ]
];

RICHLoadPathSettings[];
Scan[RICHEnsureDirectory, Keys[$RICHPathSettings]];

Unprotect[$dirBackup, $dirSWRoot, $dirSW, $dirSave, $dirOut];
ClearAll[$dirBackup, $dirSWRoot, $dirSW, $dirSave, $dirOut];
$dirBackup := RICHPathSetting["BackupDirectory"];
$dirSWRoot := $RICHProjectRoot;
$dirSW := RICHProjectPath["src"];
$dirSave := RICHPathSetting["BackupDirectory"];
$dirOut := RICHPathSetting["OutputDirectory"];
Protect[$dirBackup, $dirSWRoot, $dirSW, $dirSave, $dirOut];

If[RICHFrontEndAvailableQ[], Print[RICHPathSettingsPanel[]]];

$RICHProjectComponents = <|
  "base" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl", "base.wl"
  },
  "physicsGeneral" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl", "base.wl",
    "physicsGeneral.wl"
  },
  "statDataAnal" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl", "base.wl",
    "statDataAnal.wl"
  },
  "inputDataForRICH" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl", "base.wl",
    "inputDataForRICH.wl"
  },
  "RICH" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl",
    "base.wl", "statDataAnal.wl", "physicsGeneral.wl",
    "inputDataForRICH.wl", "RICH.wl"
  },
  "calculator" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl",
    "base.wl", "statDataAnal.wl", "physicsGeneral.wl",
    "inputDataForRICH.wl", "RICH.wl",
    (* 2026-11-28: control panel (RICHCalculatorControlPanel, RICHCalculatorOption);
       calculator.wl stays last (validation/CheckUniversalBootstrap.wls) *)
    "calculatorPanel.wl", "calculator.wl"
  },
  "optics" -> {
    "cellStyleDataRules.wl",
    "base.wl", "statDataAnal.wl", "physicsGeneral.wl",
    "inputDataForRICH.wl", "RICH.wl", "optics.wl",
    (* 2026-11-13: detector list and run control panel *)
    "detectors.wl", "runControlPanel.wl",
    (* 2026-12-20: quartic back-tracing (docs/optics/optics.pdf, section 8): the package (no Optica), then its optics.nb
       side (Global`, after optics.wl: it reads the rays of the run with Optica) *)
    "quarticBackTrace.wl", "quarticBackTraceOptics.wl",
    (* 2026-12-23: paraxial (ABCD) matrix of a run (docs/optics/optics.pdf, section 5); after quarticBackTraceOptics.wl: it uses
       its functions that read the run *)
    "paraxialMatrixOptics.wl",
    (* 2026-12-29: useful radiator path of the tracks, and particle + photon path (timing); after quarticBackTraceOptics.wl *)
    "pathLengthsOptics.wl",
    (* 2026-12-30: thetaPhiFromHit, thetaC and phiC from a hit, the easy way; last: it uses the functions of the files above *)
    "thetaPhiFromHit.wl"
  },
  "geometricalOptics" -> {
    "cellStyleDataRules.wl",
    "base.wl", "statDataAnal.wl", "physicsGeneral.wl",
    "inputDataForRICH.wl", "RICH.wl", "geometricalOptics.wl"
  },
  "cellStyleDataRules" -> {
    "cellStyleDataRules.wl"
  },
  (* 2026-11-13: ARC barrel geometry (pure Mathematica, no Optica), loaded by arc.nb
     with LoadRICHCase["arc"]. The Optica adapter ARCBarrelOptica.wl is loaded on demand
     (arc.nb, and src/optics-def-ARCv0-barrel.wl for optics.nb). *)
  "arc" -> {
    "ARCBarrel.wl"
  },
  (* 2027-01-02: results.nb, which reads the results saved by the three main notebooks *)
  "results" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl", "base.wl", "readResults.wl"
  },
  (* 2026-12-16: RICH simulation packages (docs/SIMULATION_PLAN.md), after the RICH chain *)
  (* 2026-12-17: core, experiment registry, the empty packages of the later phases and the event loop
     (docs/SIMULATION_DESIGN.md); each one after the packages its BeginPackage needs *)
  "sim" -> {
    "myNotebookInit.wl", "cellStyleDataRules.wl",
    "base.wl", "statDataAnal.wl", "physicsGeneral.wl",
    "inputDataForRICH.wl", "RICH.wl",
    "RICHSimCore.wl", "RICHSimMedia.wl", "RICHSimYield.wl", "RICHSimExperiments.wl",
    "RICHSimTrack.wl", "RICHSimEmission.wl", "RICHSimOptics.wl", "RICHSimSensor.wl",
    "RICHSimEvent.wl", "RICHSimAnalysis.wl"
  }
|>;

richDockedCellCases = {
  "calculator", "optics", "geometricalOptics", "results"
};

$RICHNotebookDefaultSettings = {
  "visual", "window", "title", "privateNotebookOptions",
  "showCellLabelOff", "autoGeneratedPackageNone",
  "autoMultiplicationSymbol", "initializationCellHandling",
  "outputSizeLimit", "dynamicUpdatingNotebook"
};

(* 2026-12-01: SETUP again in a kernel that already has the project loaded, without Quit Kernel.
   Notebook cells write into the package contexts: a short name that a package already uses
   resolves to the package symbol, because the package contexts come before Global` on
   $ContextPath (for example "aaa = {...}" in the CALCULATOR BODY wrote inputDataForRICH`aaa,
   which inputDataForRICH.wl then used as an unknown of Solve, and the second SETUP failed).
   Before a component is read again, the symbols of its package contexts (the BeginPackage
   context and its subcontexts, e.g. rich` and rich`Private`) are unprotected and cleared, so
   the component is read as in a new kernel. Global` is never cleared; myNotebookInit` only when
   myNotebookInit.wl is read again because it changed (see LoadRICHFiles); the first SETUP of a
   kernel clears nothing. *)
RICHComponentContexts[path_String] := Module[{text},
  text = Quiet @ Check[ReadString[path], $Failed];
  If[! StringQ[text], Return[{}]];
  DeleteCases[
    DeleteDuplicates @ StringCases[text,
      RegularExpression["(?m)^[ \\t]*BeginPackage\\[\\s*\"([A-Za-z][A-Za-z0-9]*`)\""] -> "$1"],
    "Global`"
  ]
];
(* 2026-12-01: True unless the file has the checksum recorded when it was last read in this kernel *)
RICHComponentChangedQ[path_String] := ! (
  AssociationQ[Global`$RICHComponentFileHashes] &&
  Lookup[Global`$RICHComponentFileHashes, path, None] === Quiet[FileHash[path, "MD5"]]
);
RICHResetComponentContexts[path_String] := Module[{packages, contexts},
  (* 2026-12-17: only the packages already loaded in this kernel (in $Packages). Reading this file
     creates a few empty myNotebookInit` symbols (myNotebookInit`recordExternalLoad, ...), so that
     context existed before myNotebookInit.wl was read: the first SETUP of every kernel cleared it
     and printed "SETUP again in this kernel: the package contexts myNotebookInit` ...". *)
  packages = Select[RICHComponentContexts[path], MemberQ[$Packages, #] &];
  contexts = Select[Contexts[], Function[c, AnyTrue[packages, StringStartsQ[c, #] &]]];
  (* Unprotect and ClearAll hold their arguments: the string pattern is inserted with With *)
  Scan[Function[c, With[{pattern = c <> "*"}, Quiet[Unprotect[pattern]; ClearAll[pattern]]]], contexts];
  contexts
];

LoadRICHFiles::load = "Project component failed while loading: `1`.";
LoadRICHFiles[files_List] := Module[
  {oldDirectory = Directory[], src, requested, missing, loadResult,
   frontEndAvailable, componentPath, trackerReady, componentResult, clearedContexts = {}},
  src = RICHProjectPath["src"];
  frontEndAvailable = RICHFrontEndAvailableQ[];
  (* RICHBootstrap loads myNotebookInit first. Avoid evaluating that package a
     second time when a case also lists it as a direct dependency: reloading it
     resets its explicit load log and other session bookkeeping.
     2026-12-01: unless myNotebookInit.wl changed since this kernel read it (file checksum):
     then it is read again, so that its fixes reach a kernel that is already running. *)
  requested = If[
    MemberQ[$Packages, "myNotebookInit`"] &&
      ! RICHComponentChangedQ[FileNameJoin[{src, "myNotebookInit.wl"}]],
    DeleteCases[files, "myNotebookInit.wl"],
    files
  ];
  (* Cell-style rules are a Front End concern and fail in standalone kernels
     even on installations where $Notebooks is True. Docked cells are now an
     optional myNotebookInit API installed by RICHNotebookBootstrap. *)
  If[! frontEndAvailable,
    requested = DeleteCases[requested, "cellStyleDataRules.wl"]
  ];
  missing = Select[FileNameJoin[{src, #}] & /@ requested, Not@*FileExistsQ];
  If[missing =!= {}, Print["Project load aborted. Missing files:", Column[missing]]; Return[$Failed]];
  Internal`WithLocalSettings[
    SetDirectory[src]; If[! MemberQ[$Path, src], AppendTo[$Path, src]],
    (* Some legacy-derived components change Directory[] while loading.
       Re-anchor each component at src so later dependency lookups stay local. *)
    Block[{
      Global`$RICHProjectManagedLoad = True,
      $Notebooks = frontEndAvailable
    },
      loadResult = Catch[
        Scan[
          Function[file,
            SetDirectory[src];
            componentPath = FileNameJoin[{src, file}];
            (* 2026-12-01: already loaded in this kernel: start from clean package contexts *)
            clearedContexts = Join[clearedContexts, RICHResetComponentContexts[componentPath]];
            trackerReady = NameQ["myNotebookInit`recordExternalLoad"];
            If[trackerReady,
              myNotebookInit`recordExternalLoad["Get", componentPath]
            ];
            (* Ordinary messages from legacy components remain visible but do
               not imply load failure. Only the actual Get result or an abort
               determines whether this component failed. *)
            componentResult = CheckAbort[
              Get[componentPath],
              $Aborted
            ];
            If[
              MemberQ[{$Failed, $Aborted}, componentResult],
              Message[LoadRICHFiles::load, file];
              Throw[$Failed]
            ];
            (* 2026-12-01: checksum of the file read, for RICHComponentChangedQ *)
            If[! AssociationQ[Global`$RICHComponentFileHashes], Global`$RICHComponentFileHashes = <||>];
            Global`$RICHComponentFileHashes[componentPath] = Quiet[FileHash[componentPath, "MD5"]]
          ],
          requested
        ];
        True
      ]
    ],
    SetDirectory[oldDirectory]
  ];
  If[clearedContexts =!= {},
    Print[Style["SETUP again in this kernel: the package contexts " <>
      StringRiffle[DeleteDuplicates[Select[clearedContexts, StringCount[#, "`"] == 1 &]], ", "] <>
      " (and their private contexts) were cleared and read again.", Gray]]
  ];
  loadResult
];

RICHBootstrap[] := Module[{loaded},
  loaded = LoadRICHFiles[{"myNotebookInit.wl"}];
  If[loaded =!= True, Return[$Failed]];
  If[RICHFrontEndAvailableQ[],
    $HistoryLength = 100;
    myNotebookInit`applySettings[$RICHNotebookDefaultSettings];
    SetOptions[EvaluationNotebook[], StyleDefinitions -> RICHNotebookStyleDefinitions[]]
  ];
  True
];

RICHNotebookBootstrap::badcase =
  "The notebook project case `1` is not a non-empty string.";
RICHNotebookBootstrap[case_] /; ! (StringQ[case] && StringLength[StringTrim[case]] > 0) := (
  Message[RICHNotebookBootstrap::badcase, HoldForm[case]];
  $Failed
);

RICHNotebookBootstrap[case_String] := Module[{loaded},
  Global`$RICHProjectCase = case;

  (* 2026-12-01: plain Graphics back to the built-in values. Until 2026-11-30 RICH.wl also set
     its house style (axes, grid lines, the framed "N/A" Epilog, ...) on Graphics; a kernel that
     loaded that version kept it until it quit, and every legend (made of small Graphics) was
     garbled. Plot, ListPlot, LogPlot and Histogram get the house style again from RICH.wl;
     Ticks and AxesOrigin of Graphics are set again below. *)
  SetOptions[Graphics,
    AspectRatio -> Automatic, Axes -> False, AxesLabel -> None, AxesOrigin -> Automatic,
    AxesStyle -> {}, Background -> None, Epilog -> {}, GridLines -> None,
    ImageSize -> Automatic, LabelStyle -> {}, PlotRange -> All, Ticks -> Automatic
  ];

  loaded = RICHBootstrap[];
  If[loaded =!= True, Return[$Failed]];

  loaded = LoadRICHCase[case];
  If[loaded =!= True, Return[$Failed]];

  (* FIX 2026-11-12: some components set StyleDefinitions to the absolute
     project stylesheet path while loading; restore the portable relative
     reference so that it is what gets saved with the notebook. *)
  If[RICHFrontEndAvailableQ[],
    SetOptions[EvaluationNotebook[], StyleDefinitions -> RICHNotebookStyleDefinitions[]]
  ];

  If[
    RICHFrontEndAvailableQ[] && MemberQ[richDockedCellCases, case],
    If[myNotebookInit`installDockedCells[] === $Failed, Return[$Failed]]
  ];

  (* These defaults were common to the legacy optics and calculator setup
     blocks. Apply them only for interactive notebooks, after dependencies
     have loaded, so component-local defaults cannot silently replace them. *)
  If[RICHFrontEndAvailableQ[],
    SetOptions[
      {LogPlot, Plot, Graphics, ListPlot, Histogram},
      Ticks -> {Automatic, Automatic},
      AxesOrigin -> {0, 0}
    ];
    SetOptions[
      {LogPlot, Plot, ListPlot, Histogram},
      Frame -> True,
      FrameStyle -> Directive[Black, 12],
      ImageSize -> Scaled[0.8]
    ];
    SetOptions[{Plot, ListPlot}, PlotRange -> All];
  ];

  (* Backward-compatible run tags used by both notebooks' export cells. *)
  Global`theTimeStamp = myNotebookInit`timeStamp;
  Global`t0 = AbsoluteTime[];
  Global`thisTimeStamp :=
    Global`theTimeStamp <> "--" <>
      ToString[Round[1000000 (1000000 + (AbsoluteTime[] - Global`t0))]];

  If[RICHFrontEndAvailableQ[],
    myNotebookInit`timeBanner["RICH notebook ready: " <> case];
    (* 2026-11-30: quiet loading. While LoadRICHFiles loads the packages
       (Global`$RICHProjectManagedLoad = True), myNotebookInit`showContextInfo[] and
       myNotebookInit`endEvalPrintOut[] print nothing unless Global`$RICHVerboseLoad is True. *)
    If[! TrueQ[Global`$RICHVerboseLoad],
      Print[Style[
        "Load diagnostics not printed: showContextInfo[] and summarizeLoads[] print them now; " <>
        "evaluate $RICHVerboseLoad = True before SETUP to print them while loading.", Gray]]
    ]
  ];

  (* 2026-11-29: calculator.nb opens its control panel in a floating window after
     SETUP (src/calculatorPanel.wl); the cell under the Title CONTROL PANEL then
     stops Evaluate Notebook there. *)
  If[
    RICHFrontEndAvailableQ[] && case === "calculator" &&
      NameQ["RICHCalculatorPanel`RICHCalculatorOpenPanel"],
    Quiet @ Check[
      Symbol["RICHCalculatorPanel`RICHCalculatorOpenPanel"][EvaluationNotebook[], True],
      Null
    ]
  ];
  (* 2026-12-17: optics.nb opens its run control panel in a floating window after SETUP
     (src/runControlPanel.wl); the cell under the Title RUN CONTROL PANEL then stops
     Evaluate Notebook there. *)
  If[
    RICHFrontEndAvailableQ[] && case === "optics" &&
      NameQ["RICHRunPanel`RICHRunOpenPanel"],
    Quiet @ Check[
      Symbol["RICHRunPanel`RICHRunOpenPanel"][EvaluationNotebook[], True],
      Null
    ]
  ];
  True
];

LoadRICHCase[case_String] := Module[{files},
  files = Lookup[$RICHProjectComponents, case, Missing["UnknownCase", case]];
  If[MissingQ[files],
    Print[
      "Unknown RICH project case: ", case,
      ". Available cases: ", Keys[$RICHProjectComponents]
    ];
    Return[$Failed]
  ];
  LoadRICHFiles[files]
];

LoadRICHProject[] := LoadRICHCase["RICH"];

If[! TrueQ[Global`$RICHProjectSkipAutoLoad],
  RICHNotebookBootstrap[
    SelectFirst[
      ToExpression /@ Names["*`$RICHProjectCase"],
      StringQ,
      "RICH"
    ]
  ]
];
