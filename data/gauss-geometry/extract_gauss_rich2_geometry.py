#!/usr/bin/env python3
# 2026-12-27: extract the RICH2 optics and photodetector geometry that Gauss simulates, from the DD4hep description of the
# LHCb Detector project. The RICH2 companion of extract_gauss_rich1_geometry.py, which it imports (keep both in one folder).
#
# Method (no DD4hep needed), beyond what the RICH1 script does for the constants and the transformations:
#   - the volume tree of Detector/Rich2/src/src_geo/Rich2_geo_RUN3_RUN5.cpp:
#     LHCb -> Rich2Master (detector.xml: position and three small survey rotations) -> gas enclosure ->
#     SphMirrorMaster 0/1 -> 28 spherical segments each, SecMirrorMaster 0/1 -> 20 secondary segments each;
#     Rich2Master -> gas quartz windows 0/1, PhDetGasEncl 0/1 -> PhDetPanel 0/1 -> PMT modules;
#   - the mirror segments as Rich2MirrorGeoAux::BuildRich2{Sph,Sec}Mirror{Shapes,Transforms};
#   - the PMT array as RichPmtGeoAux::CreateRich2Pmt{Module,ECRH,Master}Transforms (rows 2, 3: 1-inch MaPMTs, the others 2-inch).
#   Side 0 is x_LHCb > 0. Not cross-checked against a dump of the built DD4hep geometry.
#
# Use (Python 3 with numpy):
#   python extract_gauss_rich2_geometry.py --detector C:\Users\Ale\Dropbox\Gauss\Detector-git ^
#       --ref origin/Rich-Run3-Run5-StackGlue-August29-2026 --version Rich_Run5_v4 --out <folder>
#   or, on an unpacked tree that holds compact/components/Rich/<version>/{Rich1,Rich2}: --tree <folder>
# Output: gauss-<version>-rich2-geometry_<date>.wl, -rich2-pmts_<date>.csv, -rich2-template-params_<date>.txt.

import argparse, datetime, io, math, pathlib, re, subprocess, tarfile, tempfile
import numpy as np
from extract_gauss_rich1_geometry import Constants, T, Ry, Rz, rot_zyx, ap, load_transforms, strip_comments, wassoc, wn, CRLF

def rich2_xml(rich2_dir):
    # the files that Rich2GeometryParameters.xml includes; Constants reads them before the RICH1 ones (every constant is evaluated on demand)
    gp = rich2_dir/"GeomParam"
    return [gp/i for i in re.findall(r'<include\s+ref="([^"]+)"', strip_comments((gp/"Rich2GeometryParameters.xml").read_text()))]

def active_sizes(ev):
    # active side of the 1-inch and 2-inch photocathodes; trunk has no ...ActiveLengthSize constants: there the anode size
    return ev.get('RhPMTPhCathodeActiveLengthSize', ev('RhPMTAnodeXSize')), ev.get('RhGrandPMTPhCathodeActiveLengthSize', ev('RhGrandPMTAnodeXSize'))

def sph_segments(ev, M_gas):
    # Rich2MirrorGeoAux::BuildRich2SphMirrorTransforms; the segment is the sphere around its local +x axis, cut to a hexagon
    R0 = ev('Rh2SphMirrorNomInnerROC'); out = {}
    diag = ev('Rh2SPhMirrorSegHexDiagSize'); flat = diag*math.sin(math.pi/3)
    for i in range(int(ev('Rh2NumSphMirrorSegments'))):
        side = 0 if i <= ev('Rh2SphMirrPositiveMaxCopyNum') else 1
        n = f'{i:02d}'; R = ev(f'Rh2SphMirror{n}InnerROC')
        coc0 = np.array([ev('Rh2SphMirrorCoCXPositiveInGasEncl' if side == 0 else 'Rh2SphMirrorCoCXNegativeInGasEncl'),
                         ev('Rh2SphMirrorCoCYinGasEncl'), ev('Rh2SphMirrorCoCZinGasEncl')])
        cx = ev(f'Rh2SphMirrorCentreSeg{n}PosX') - ev('Rh2MainGasEnclosurePosX'); cy = ev(f'Rh2SphMirrorCentreSeg{n}PosY') - ev('Rh2MainGasEnclosurePosY')
        cz = math.sqrt(R*R - (coc0[0]-cx)**2 - (coc0[1]-cy)**2) + coc0[2]
        cen = np.array([cx, cy, cz]); coc = cen + (R/R0)*(coc0-cen)
        rz = math.asin((cen[1]-coc[1])/R); ry = -math.pi/2 - math.asin((coc[0]-cen[0])/(R*math.cos(rz)))
        # the transforms of the code are in the SphMirrorMaster frame, which is a pure translation of the gas enclosure: composed here directly
        M = M_gas @ T(rot_zyx(rz, ry, 0), coc) @ T(rot_zyx(0, 0, ev(f'Rh2SphMirrorSeg{n}RotX')))
        yz = [(diag/2, 0), (diag/4, flat/2), (-diag/4, flat/2), (-diag/2, 0), (-diag/4, -flat/2), (diag/4, -flat/2)]
        half = i in (0, 8, 16, 24, 31, 39, 47, 55)
        if half:   # half hexagons at x = 0: left (0, 8, 16, 24) keeps local z < 0, right keeps local z > 0
            s = -1 if side == 0 else 1
            yz = [(diag/2, 0), (diag/4, s*flat/2), (-diag/4, s*flat/2), (-diag/2, 0)]
        cor = np.array([ap(M, (math.sqrt(R*R-y*y-z*z), y, z)) for y, z in yz])
        out[i] = dict(side=side, R=R, M=M, coc=ap(M, (0,0,0)), pole=ap(M, (R,0,0)), cor=cor, half=half)
    return out

def sec_segments(ev, M_gas, TR):
    # Rich2MirrorGeoAux::BuildRich2SecMirrorTransforms: every pole on the plane z = 0 of the SecMirrorMaster, all the axes parallel
    out = {}; nr, nc = int(ev('Rh2NumSecMirrorSegRows')), int(ev('Rh2NumSecMirrorSegCols'))
    sx, sy = ev('Rh2SecMirrorSegSizeX'), ev('Rh2SecMirrorSegSizeY')
    for side in range(int(ev('Rh2NumSecMirrorMasters'))):
        Mm = M_gas @ TR[f'pvRich2SecMirrorMaster{side}Transform']
        for iy in range(nr):
            for ix in range(nc):
                i = side*nr*nc + iy*nc + ix; R = ev(f'Rh2SecMirror{i:02d}InnerROC')
                M = Mm @ T(rot_zyx(0, ev('Rh2SecMirrorSegRot'), 0), (ev('Rh2SecMirrorArrayStartX')+ix*ev('Rh2SecMirrorSegStepX'),
                                                                   ev('Rh2SecMirrorArrayStartY')+iy*ev('Rh2SecMirrorSegStepY'), R))
                th, ph = math.asin(0.5*sx/R), math.asin(0.5*sy/R)
                d = lambda a, b: np.array([math.cos(a)*math.cos(b), math.cos(a)*math.sin(b), math.sin(a)])
                out[i] = dict(side=side, R=R, coc=ap(M, (0,0,0)), pole=ap(M, (R,0,0)),
                              cor=np.array([ap(M, R*d(a, b)) for a in (-th, th) for b in (-ph, ph)]))
    return out

def extract(C, TR):
    ev = C
    # detector.xml: <position Rich2MasterX/Y/Z> <rotation x="Rich2MasterTilt" y="Rich2MasterRotY" z="Rich2MasterRotZ">; the parent region is not displaced in x, y
    M0 = T(rot_zyx(ev('Rich2MasterRotZ'), ev('Rich2MasterRotY'), ev('Rich2MasterTilt')), (ev('Rich2MasterX'), ev('Rich2MasterY'), ev('Rich2MasterZ')))
    M_gas = M0 @ TR['pvRich2GasEnclosureTransform']
    sph, sec = sph_segments(ev, M_gas), sec_segments(ev, M_gas, TR)
    coc0 = [ap(M0, (s*ev('Rh2SphMirrorRich2CoCX'), ev('Rh2SphMirrorRich2CoCY'), ev('Rh2SphMirrorRich2CoCZ'))) for s in (1, -1)]
    planes, windows, frames, secpl = [], [], [], []
    zPC = ev('RhPMTPhCathodeZPos') + 0.5*ev('RhPMTPhCathodeZThickness')     # inner face of the PMT window, in the PMT frame
    zDet = ev('Rh2MixedPMTDetPlaneZLocationInPMTPanel')                      # the same plane in the panel frame
    for side in (0, 1):
        name = "x > 0" if side == 0 else "x < 0"
        Mp = M0 @ TR[f'pvRich2PhDetGasEncl{side}Transform'] @ TR[f'pvRich2PhDetPanel{side}Transform']; frames.append(Mp)
        c_, n_ = ap(Mp, (0,0,zDet)), Mp[:3,2]
        planes.append({"Side": name, "PhotocathodePlaneCentre": c_, "Normal": n_, "UAxis": Mp[:3,0], "VAxis": Mp[:3,1],
                       "PanelSize": [ev('Rh2PDPanelSizeX'), ev('Rh2PDPanelSizeY'), ev('Rh2PDPanelSizeZ')], "PlaneConstant": float(n_ @ c_)})
        Mq = M0 @ TR[f'pvRich2QuartzWindow{side}Transform']; t = ev('Rh2QuartzWindowSizeZ')
        windows.append({"Side": name, "EntryFaceCentre": ap(Mq, (0,0,-t/2)), "Centre": ap(Mq, (0,0,0)), "Normal": Mq[:3,2], "Thickness": t,
                        "Size": [ev('Rh2QuartzWindowSizeX'), ev('Rh2QuartzWindowSizeY')]})
        Ms = M_gas @ TR[f'pvRich2SecMirrorMaster{side}Transform']
        secpl.append({"Side": name, "Centre": ap(Ms, (0,0,0)), "Normal": Ms[:3,2], "XAxis": Ms[:3,0], "YAxis": Ms[:3,1], "PlaneConstant": float(Ms[:3,2] @ ap(Ms, (0,0,0)))})
    # photomultipliers
    ecr = [T(Rz(ev('RhStdECRRotZ')), (ev('RhStdECRXLocationInModuleBegin')+ic*ev('RhStdECRXDelta'), ev('RhStdECRYLocationInModule'), ev('RhStdECRZLocationInModule'))) for ic in range(4)]
    ech = [T(Rz(ev('RhGrandECHRotZ')), (ev('RhGrandECHXLocationInGrandR2ModuleBegin')+ic*ev('RhGrandECHXDelta'), ev('RhGrandECHYLocationInR2Module'), ev('RhGrandECHZLocationInR2Module')))
           for ic in range(int(ev('Rh2NumECHInGrandModule')))]
    p1 = [T(Rz(ev(f'RhPMTRotationZInECRP{i}')), (ev(f'RhPMTMasterXLocationInECRP{i}'), ev(f'RhPMTMasterYLocationInECRP{i}'), ev('RhPMTMasterZLocationInECR'))) @ T(Ry(ev('RhPMTRotY')))
          for i in range(int(ev('RhNumPMTInECR')))]
    p2 = [T(Rz(ev('RhPMTRotationZInECH')), (ev('RhGrandPMTMasterXLocationInECH'), ev('RhGrandPMTMasterYLocationInECH'), ev('RhGrandPMTMasterZLocationInECH'))) @ T(Ry(ev('RhPMTRotY')))]
    pmts = []; nrow, ncol = int(ev('Rh2MixedPMTNumModulesInCol')), int(ev('Rh2MixedPMTNumModulesInRow'))
    live = range(int(ev('Rh2MixedDefLivePMTModuleStartColNum')), int(ev('Rh2MixedDefLivePMTModuleEndColNum'))+1)
    for side in (0, 1):
        s = 'Left' if side == 0 else 'Right'
        for irow in range(nrow):
            std = irow in (2, 3)
            for icol in live:
                k = 'Std' if std else 'Grand'
                x = ev(f'Rh2Mixed{k}PMTModuleXLocationStart{s}') + icol*ev(f'Rh2Mixed{k}PMTModule{s}XShift'); dy = ev(f'Rh2Mixed{k}PMTModule{s}YShift')
                y = (ev(f'Rh2MixedStdPMTModuleYLocationStart{s}') + (irow-2)*dy if std else
                     ev(f'Rh2MixedGrandPMTModuleYLocationStart{s}AtTop') + irow*dy if irow < 2 else ev(f'Rh2MixedGrandPMTModuleYLocationStart{s}AtBottom') + (irow-4)*dy)
                Mm = T(Rz(ev('Rh2PMTModuleRotZ')), (x, y, ev('Rh2MixedPMTModuleMasterZ')))
                for iec, Me in enumerate(ecr if std else ech):
                    for ip, Mt in enumerate(p1 if std else p2):
                        c = ap(Mm @ Me @ Mt, (0,0,zPC)); assert abs(c[2]-zDet) < 1e-9
                        g = ap(frames[side], c); pmts.append([side, irow, icol, 1 if std else 2, iec, ip] + [round(float(q), 4) for q in (c[0], c[1], g[0], g[1], g[2])])
    # 2D section y = const of the side x > 0, as the optics-def template wants it: (z, x) in the LHCb frame
    A = [s for s in sph.values() if s['side'] == 0]; R0 = ev('Rh2SphMirrorNomInnerROC')
    x2 = max(s['cor'][:,0].max() for s in A); c0 = coc0[0]; zz = lambda x: c0[2] + math.sqrt(R0**2-(x-c0[0])**2)
    P1, P2 = np.array([zz(0.0), 0.0]), np.array([zz(x2), x2]); size = float(np.linalg.norm(P2-P1))
    pl = secpl[0]; B = np.vstack([s['cor'] for s in sec.values() if s['side'] == 0]) - pl['Centre']
    su, sv = B @ pl['XAxis'], B @ pl['YAxis']; PD, QW = planes[0], windows[0]
    a1, a2 = active_sizes(ev); half = {1: a1/2, 2: a2/2}
    lim = lambda k: max(abs(p[k]) + half[p[3]] for p in pmts)
    tmpl = dict(sizeTrnsvrsPriMir=size, sizeThrdDimPriMir=max(s['cor'][:,1].max() for s in A)-min(s['cor'][:,1].min() for s in A),
                tiltPriMirChordDegree=math.degrees(math.atan2(P1[0]-P2[0], P2[1]-P1[1])) % 180, thetaMinPriMir=0.0, p2z=P2[0], radiusPriMir=R0,
                primaryCoCz=c0[2], primaryCoCx=c0[0], primaryCoCy=c0[1], primaryLowerEndz=P1[0], primaryUpperEndx=P2[1],
                sizeTrnsvrsSecMir=su.max()-su.min(), sizeThrdDimSecMir=sv.max()-sv.min(), tiltSecMirRad=math.atan2(pl['Normal'][0], pl['Normal'][2]),
                zSecMir=pl['Centre'][2], xSecMir=pl['Centre'][0], ySecMir=pl['Centre'][1], p4z=pl['Centre'][2]+su.max()*pl['XAxis'][2],
                zScreen=PD['PhotocathodePlaneCentre'][2], xScreen=PD['PhotocathodePlaneCentre'][0], yScreen=PD['PhotocathodePlaneCentre'][1],
                tiltScreenRad=math.atan2(PD['Normal'][0], PD['Normal'][2]), screenActiveHalfU=lim(6), screenActiveHalfV=lim(7),
                distanceQuartzPlateFromPD=float((QW['EntryFaceCentre']-PD['PhotocathodePlaneCentre']) @ PD['Normal']),
                quartzPlateOffsetAlongPlane=float((QW['EntryFaceCentre']-PD['PhotocathodePlaneCentre']) @ PD['UAxis']), quartzPlateThick=QW['Thickness'],
                gasMinz=ev('Rich2MasterZ')+ev('Rh2MainGasEnclosurePosZ')-ev('Rh2MainGasSizeZ')/2, gasMaxz=ev('Rich2MasterZ')+ev('Rh2MainGasEnclosurePosZ')+ev('Rh2MainGasSizeZ')/2)
    return dict(M0=M0, sph=sph, sec=sec, coc0=coc0, secpl=secpl, planes=planes, windows=windows, pmts=pmts, tmpl=tmpl, P1=P1, P2=P2)

def build_assoc(C, G, version, source):
    ev = C; side = lambda s: "x > 0" if s == 0 else "x < 0"; n1 = sum(1 for p in G['pmts'] if p[3] == 1)
    return {
        "Version": version, "Source": source,
        "Frame": "LHCb global frame: x horizontal, y up, z along the beam; mm. The optics-def template of RICH2 uses (z, x_template) = (z, x) of the side x > 0.",
        "Placement": {"Origin": G['M0'][:3,3], "Tilt": ev('Rich2MasterTilt'), "RotY": ev('Rich2MasterRotY'), "RotZ": ev('Rich2MasterRotZ'), "Transform": G['M0'][:3,:].round(9),
                      "Note": "Rich2Master in LHCb, with the survey rotations; everything below is already in the LHCb frame"},
        "SphericalMirror": {"NominalRadius": ev('Rh2SphMirrorNomInnerROC'), "NominalCentresOfCurvature": G['coc0'], "HexagonDiagonal": ev('Rh2SPhMirrorSegHexDiagSize'), "Thickness": ev('Rh2SphMirrorThickness'),
            "Segments": [{"Segment": i, "Side": side(s['side']), "HalfHexagon": s['half'], "Radius": s['R'], "CentreOfCurvature": s['coc'], "SegmentCentre": s['pole'], "Corners": s['cor']} for i, s in G['sph'].items()],
            "Note": "corners of the hexagons before the beam-pipe cuts of segments 8, 12, 16, 39, 43, 47",
            "Section2D": {"Note": "nominal sphere of the side x > 0, (z, x)", "LowerEnd": G['P1'], "UpperEnd": G['P2']}},
        "SecondaryMirror": {"NominalPlanes": G['secpl'], "Tilt": ev('Rh2SecMirrorAngle'), "SegmentSize": [ev('Rh2SecMirrorSegSizeX'), ev('Rh2SecMirrorSegSizeY'), ev('Rh2SecMirrorThickness')],
            "Segments": [{"Segment": i, "Side": side(s['side']), "Radius": s['R'], "ReflectingFaceCentre": s['pole'], "CentreOfCurvature": s['coc'], "Corners": s['cor']} for i, s in G['sec'].items()]},
        "QuartzWindow": G['windows'], "PhotodetectorPlane": G['planes'],
        "PMT": {"Count": len(G['pmts']), "Count1Inch": n1, "Count2Inch": len(G['pmts'])-n1,
                "Modules": "12 active columns x 6 rows per side, pitch 56.5 (u) x 224 (v); rows 2, 3 with 1-inch MaPMTs, rows 0, 1, 4, 5 with 2-inch ones; the 2 outer columns are empty",
                "ActiveSize1Inch": active_sizes(ev)[0], "ActiveSize2Inch": active_sizes(ev)[1],
                "PixelSize1Inch": ev('RhPMTPixelXSize'), "PixelSize2Inch": ev('RhGrandPMTPixelXSize'), "WindowThickness": ev('RhPMTQuartzThickness'),
                "PhotocathodeAt": "inner face of the window", "Columns": ["side","irow","icol","inches","ec","pmtInEC","u","v","X","Y","Z"],
                "Note": "u, v: photocathode centre in the panel frame (v = y); X, Y, Z: LHCb; side 0 is x > 0", "Table": G['pmts']}}

def main():
    a = argparse.ArgumentParser(description="Gauss RICH2 geometry")
    a.add_argument("--detector"); a.add_argument("--ref"); a.add_argument("--tree"); a.add_argument("--version", required=True); a.add_argument("--out", required=True)
    a.add_argument("--date", default=datetime.date.today().isoformat()); a.add_argument("--same-as", default=""); a.add_argument("--branch", default=""); a = a.parse_args()
    if not a.tree and not (a.detector and a.ref): raise SystemExit("give --tree, or --detector and --ref")
    base, commit, tmp = f"compact/components/Rich/{a.version}", "", None
    if a.tree: tree = pathlib.Path(a.tree)
    else:
        tmp = tempfile.TemporaryDirectory(); tree = pathlib.Path(tmp.name)
        out = subprocess.run(["git", "-C", a.detector, "archive", a.ref, base+"/Rich1", base+"/Rich2"], capture_output=True, check=True).stdout
        with tarfile.open(fileobj=io.BytesIO(out)) as t: t.extractall(tree, filter="data")
        commit = subprocess.run(["git", "-C", a.detector, "rev-parse", a.ref], capture_output=True, text=True).stdout.strip()
    C = Constants(tree/base/"Rich1", rich2_xml(tree/base/"Rich2")); G = extract(C, load_transforms(tree/base/"Rich2", C))
    src = {"Repository": "https://gitlab.cern.ch/lhcb/Detector", "Branch": a.branch or a.ref or "", "Commit": commit, "Path": base+"/Rich2 (PMT constants in Rich1)",
           "Builder": "Detector/Rich2/src/src_geo/Rich2_geo_RUN3_RUN5.cpp, Rich2DescUtilSrc/Rich2MirrorGeoAux.cpp, Detector/Rich1/src/RichDescUtilSrc/RichPmtGeoAux.cpp"}
    if a.same_as: src["SameRICH2As"] = a.same_as
    src.update({"ExtractedOn": a.date, "Method": "constants evaluated from the XML; placements and segments composed as the C++ does; not cross-checked against a DD4hep dump"})
    o = pathlib.Path(a.out); o.mkdir(parents=True, exist_ok=True); stem = f"gauss-{a.version}-rich2"
    hdr = (f"(* ::Package:: *){CRLF}(* {a.date}: Gauss RICH2 geometry, {a.version}, 3D, from the DD4hep description of the LHCb simulation (Detector project).{CRLF}"
           f"   Data only: Get[file] returns an Association; nothing is defined. See README.md in this folder. *){CRLF}")
    (o/f"{stem}-geometry_{a.date}.wl").write_bytes((hdr + wassoc(build_assoc(C, G, a.version, src)) + CRLF).encode())
    (o/f"{stem}-pmts_{a.date}.csv").write_bytes((CRLF.join(["side,irow,icol,inches,ec,pmtInEC,u,v,X,Y,Z"] + [",".join(map(str, p)) for p in G['pmts']]) + CRLF).encode())
    (o/f"{stem}-template-params_{a.date}.txt").write_bytes((CRLF.join(f"{k}={wn(v, 7)};" for k, v in G['tmpl'].items()) + CRLF).encode())
    print(f"{a.version}: {len(G['pmts'])} PMTs; written to {o}")
    for k, v in G['tmpl'].items(): print(f"  {k} = {wn(v, 5)}")
    if tmp: tmp.cleanup()
    return G

if __name__ == "__main__": main()
