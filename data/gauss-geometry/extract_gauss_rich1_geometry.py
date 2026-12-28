#!/usr/bin/env python3
# 2026-12-27: extract the RICH1 optics and photodetector geometry that Gauss simulates, from the DD4hep
# description of the LHCb Detector project, in a form comparable with the Optica optics-def files of
# WolframMMAProjectRICH. Written in a Claude chat for Rich_Run5_v4; meant to be re-run for Rich_Run5_v3/v5 and trunk.
#
# Method (no DD4hep needed):
#   - the <constant> values of Rich1/GeomParam/Rich1GeometryParameters.xml and its includes, in include order,
#     comments removed, units mm and rad (DD4hep's evaluator conventions);
#   - the placements of Rich1/PhysVol/*.xml composed as dd4hep::xml::createTransformation does
#     (each position-rotation pair is P*R, the pairs multiply on the left; rotation = RotationZYX(z, y, x) = Rx*Ry*Rz);
#   - the volume tree of Detector/Rich1/src/src_geo/Rich1_geo_RUN3_RUN5.cpp:
#     LHCb -> Rich1Master (Rich1MasterX/Y/Z) -> Rich1SubMaster -> Mirror1Master -> quadrant modules Q0..Q3;
#     SubMaster -> Mirror2Master Top/Bot -> Mirror2 quadrant masters -> 16 segments;
#     SubMaster -> MagSh H0/H1 -> PhDetSupFrame H0/H1 (PMT array) and gas quartz windows H0/H1;
#   - the PMT array as RichPmtGeoAux::CreateRich1Pmt{Module,ECR,Master}Transforms and get_Rich1EcrRange.
#   Not cross-checked against a dump of the built DD4hep geometry.
#
# Use (Python 3 with numpy):
#   python extract_gauss_rich1_geometry.py --detector C:\Users\Ale\Dropbox\Gauss\Detector-git ^
#       --ref origin/Rich-Run3-Run5-StackGlue-August29-2026 --version Rich_Run5_v4 --out <folder>
#   or, on an unpacked tree that holds compact/components/Rich/<version>/Rich1:
#   python extract_gauss_rich1_geometry.py --tree <folder> --version Rich_Run5_v4 --out <folder>
#   Rich_Run5_v3 needs also: --pipe proto-run5-v00.00 (the Pipe version named in compact/run5/Rich/v3/trunk/versions.xml)
# Output: gauss-<version>-rich1-geometry_<date>.wl (Get returns an Association), gauss-<version>-rich1-pmts_<date>.csv,
#         gauss-<version>-rich1-template-params_<date>.txt (the values for an optics-def file, top half).

import argparse, datetime, io, math, pathlib, re, subprocess, sys, tarfile, tempfile
import xml.etree.ElementTree as ET
import numpy as np

UNITS = dict(mm=1.0, millimeter=1.0, cm=10.0, m=1000.0, meter=1000.0, um=1e-3, micrometer=1e-3, nm=1e-6, km=1e6,
             rad=1.0, radian=1.0, mrad=1e-3, deg=math.pi/180, degree=math.pi/180, pi=math.pi, twopi=2*math.pi,
             eV=1e-6, keV=1e-3, MeV=1.0, GeV=1e3, ns=1.0, s=1e9, g=1.0, kg=1e3, mg=1e-3, kelvin=1.0, bar=1.0, atmosphere=1.0)
FUNCS = dict(sin=math.sin, cos=math.cos, tan=math.tan, asin=math.asin, acos=math.acos, atan=math.atan, atan2=math.atan2,
             sqrt=math.sqrt, abs=abs, pow=pow, exp=math.exp, log=math.log, min=min, max=max, fabs=abs)
CRLF = "\r\n"

def strip_comments(s):
    # non-greedy, as an XML parser ends a comment at the first "-->"
    return re.sub(r'<!--.*?-->', '', s, flags=re.S)

# ---------------------------------------------------------------- constants
class Constants:
    def __init__(self, rich1_dir, extra_xml=()):
        gp = strip_comments((rich1_dir/"GeomParam/Rich1GeometryParameters.xml").read_text())
        self.includes = re.findall(r'<include\s+ref="([^"]+)"', gp)
        self.raw, self.types, self.files = {}, {}, {}
        # 2026-12-27: the --pipe and --extra-xml files are read first. Rich_Run5_v3 needs the beam-pipe parameters: its flat
        # mirror starts at the edge of the beam-pipe hole, whose radius comes from UX851Cyl04Radius, UX851Cyl04Thick and UX851Cone05BRadiusZmax
        for p in [pathlib.Path(x) for x in extra_xml] + [rich1_dir/"GeomParam"/inc for inc in self.includes]:
            inc = p.name
            if not p.exists():
                print("missing include:", inc, file=sys.stderr); continue
            for m in re.finditer(r'<constant\s+([^>]*?)/?>', strip_comments(p.read_text()), flags=re.S):
                a = dict(re.findall(r'(\w+)\s*=\s*"([^"]*)"', m.group(1)))
                if 'name' not in a: continue
                a['name'] = a['name'].strip()   # 2026-12-27: v3 has name=" Rh1Mirror2BeamPipeHoleTolerence"; the DD4hep evaluator trims names
                if a['name'] in self.raw: print("redefined:", a['name'], file=sys.stderr)
                self.raw[a['name']] = ' '.join(a.get('value', '').split())
                self.types[a['name']] = a.get('type', ''); self.files[a['name']] = inc
        self.cache = {}

    def get(self, name, default):
        # a constant that older descriptions do not have (e.g. RhPMTPhCathodeActiveLengthSize, not in trunk)
        return self(name) if name in self.raw else default

    def __call__(self, name):
        if name in self.cache: return self.cache[name]
        if name in UNITS: return UNITS[name]
        if name not in self.raw: raise KeyError(name)
        v = self.expr(self.raw[name]); self.cache[name] = v; return v

    def expr(self, x):
        if x is None: return 0.0
        x = ' '.join(x.split()).replace('^', '**')
        ids = set(re.findall(r'[A-Za-z_][A-Za-z0-9_:]*', x)) - set(FUNCS)
        env = dict(FUNCS)
        for i in ids:
            if re.fullmatch(r'[eE]\d*', i): continue
            env[i] = self(i)
        return eval(x, {"__builtins__": {}}, env)

# ---------------------------------------------------------------- transforms
def Rx(a): c, s = math.cos(a), math.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def Ry(a): c, s = math.cos(a), math.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def Rz(a): c, s = math.cos(a), math.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def rot_zyx(z, y, x):
    # ROOT::Math::RotationZYX(z, y, x), i.e. dd4hep::RotationZYX: about the fixed axes, first Z, then Y, then X, so Rx*Ry*Rz
    # 2026-12-27: this was Rz*Ry*Rx, wrong when more than one angle is not zero (ROOT math/genvector/src/3DConversions.cxx)
    return Rx(x) @ Ry(y) @ Rz(z)
def T(R=np.eye(3), t=(0,0,0)):
    M = np.eye(4); M[:3,:3] = R; M[:3,3] = t; return M
def ap(M, v): return (M @ np.r_[v, 1.0])[:3]

def create_transformation(el, C):
    # dd4hep::xml::createTransformation (DDCore/src/XML/Utilities.cpp)
    flag = 0; P = np.eye(4); R = np.eye(4); res = np.eye(4)
    for c in el:
        a = c.attrib
        if c.tag == 'position':
            if flag == 1: res = P @ res
            elif flag == 2: res = (P @ R) @ res
            P = T(t=(C.expr(a.get('x')), C.expr(a.get('y')), C.expr(a.get('z')))); R = np.eye(4); flag = 1
        elif c.tag == 'rotation':
            R = T(rot_zyx(C.expr(a.get('z')), C.expr(a.get('y')), C.expr(a.get('x')))); flag = 2
        elif c.tag == 'transformation':
            if flag == 1: res = P @ res
            elif flag == 2: res = (P @ R) @ res
            res = create_transformation(c, C) @ res; P = np.eye(4); R = np.eye(4); flag = 0
    if flag == 1: res = P @ res
    elif flag == 2: res = (P @ R) @ res
    return res

def load_transforms(rich1_dir, C):
    TR = {}
    for f in sorted((rich1_dir/"PhysVol").glob("*.xml")):
        root = ET.fromstring(strip_comments(f.read_text()))
        for it in root.iter('item'):
            if 'TransformName' in it.get('name', ''):
                try: TR[it.get('value')] = create_transformation(it.find('transformation'), C)
                except Exception: pass   # beam-pipe pieces need constants of the Pipe component
    return TR

# ---------------------------------------------------------------- geometry
def bisect(f, a, b, tol=1e-10):
    fa = f(a)
    for _ in range(200):
        m = 0.5*(a+b); fm = f(m)
        if (fm > 0) == (fa > 0): a, fa = m, fm
        else: b = m
        if b - a < tol: break
    return 0.5*(a+b)

def extract(C, TR):
    ev = C
    M_SM = T(t=(ev('Rich1MasterX'), ev('Rich1MasterY'), ev('Rich1MasterZ'))) @ TR['pvRich1SubMasterTransform']
    M_M1 = M_SM @ TR['pvRich1Mirror1MasterTransform']
    hy, hz = ev('Rh1Mirror1SizeAlongYAxis')/2, ev('Rh1Mirror1SizeAlongXAxis')/2
    # spherical mirror: the segment is the sphere around the local +x axis, cut at local |y| < hy, |z| < hz
    sph = {}
    for q in range(4):
        M = M_M1 @ TR[f'pvRich1Mirror1QuadrantModuleQ{q}Transform']; R = ev(f'Rh1Mirror1InnerRQ{q}')
        corners = [ap(M, (math.sqrt(R*R-y*y-z*z), y, z)) for y in (-hy, hy) for z in (-hz, hz)]
        sph[q] = dict(M=M, R=R, coc=ap(M, (0,0,0)), pole=ap(M, (R,0,0)), corners=np.array(corners))
    def patch(q, yl, zl):
        R = sph[q]['R']; return ap(sph[q]['M'], (math.sqrt(R*R-yl*yl-zl*zl), yl, zl))
    def section(q, yl, X):
        zl = bisect(lambda z: patch(q, yl, z)[0]-X, -hz-200, hz+200); return patch(q, yl, zl)
    lo, hi = section(0, -hy, 0.0), section(0, hy, 0.0)
    C2 = np.array([sph[0]['coc'][2], sph[0]['coc'][1]]); Rp = sph[0]['R']
    P1 = np.array([lo[2], lo[1]]); P2 = np.array([hi[2], hi[1]])
    size2 = float(np.linalg.norm(P2-P1)); mid = (P1+P2)/2; cd = (P2-P1)/size2
    tilt_deg = math.degrees(math.atan(-1/((P2[1]-P1[1])/(P2[0]-P1[0])))) % 180   # optics.wl: -1/AngCoeff == Tan[tilt]
    thetaMin = math.atan2(P1[1], P1[0])
    axd = np.array([cd[1], -cd[0]]); axd = axd*np.sign(axd @ (mid-C2))
    vrtx = mid + Rp*(1-math.cos(math.asin(size2/2/Rp)))*axd
    # flat mirror: 16 spherical segments; quadrant of each segment as build_Rich1Mirror2 places them
    quadOfSeg = {**{s: 0 for s in range(0,4)}, **{s: 1 for s in range(4,8)}, **{s: 3 for s in range(8,12)}, **{s: 2 for s in range(12,16)}}
    nTop = np.array([0, ev('Rh1Mirror2TopCosY'), ev('Rh1Mirror2TopCosZ')]); dTop = ev('Rh1Mirror2DistFromNominalOriginTop')
    flat = {}
    for s in range(16):
        Mh = M_SM @ TR['pvRich1Mirror2MasterTopTransform' if s < 8 else 'pvRich1Mirror2MasterBotTransform']
        M = Mh @ TR[f'pvRich1Mirror2Q{quadOfSeg[s]}MasterTransform'] @ TR[f'pvRich1Mirror2Seg{s:02d}Transform']
        rin, rout = ev(f'Rh1Mirror2InnerR{s:02d}'), ev(f'Rh1Mirror2OuterR{s:02d}')
        th0, dth = ev(f'Rh1Mirror2SingleThetaSegmentStart{s:02d}'), ev(f'Rh1Mirror2SingleDeltaTheta{s:02d}')
        ph0, dph = ev(f'Rh1Mirror2SinglePhiSegmentStart{s:02d}'), ev(f'Rh1Mirror2SingleDeltaPhi{s:02d}')
        d = lambda th, ph: np.array([math.sin(th)*math.cos(ph), math.sin(th)*math.sin(ph), math.cos(th)])
        coc = ap(M, (0,0,0))
        cen_in, cen_out = ap(M, rin*d(th0+dth/2, ph0+dph/2)), ap(M, rout*d(th0+dth/2, ph0+dph/2))
        cor_in = np.array([ap(M, rin*d(th, ph)) for th in (th0, th0+dth) for ph in (ph0, ph0+dph)])
        nrm = (cen_in-coc)/np.linalg.norm(cen_in-coc)
        nn = nTop*np.array([1, 1 if s < 8 else -1, 1])
        flat[s] = dict(q=quadOfSeg[s], rin=rin, rout=rout, coc=coc, cen_in=cen_in, cen_out=cen_out, cor_in=cor_in, n=nrm,
                       dplane=float(nn @ cen_in) - dTop)
    allc = np.vstack([flat[s]['cor_in'] for s in range(8)])
    t_in = np.array([0, nTop[2], -nTop[1]]); sc = allc @ t_in
    end_lo, end_hi = allc[sc.argmin()], allc[sc.argmax()]; fcen = (end_lo+end_hi)/2
    # photodetector planes, quartz windows, PMTs
    nPD = np.array([0, ev('Rh1PhDetTopPlaneDirCosY'), ev('Rh1PhDetTopPlaneDirCosZ')]); tPD = np.array([0, nPD[2], -nPD[1]])
    zDet = ev('Rh1PMTDetPlaneZLocationInPhDetSupFrame')
    planes, windows, frames = [], [], []
    for side in (0, 1):
        sg = 1 if side == 0 else -1
        Mms = M_SM @ TR[f'pvRich1MagShH{side}Transform']
        Mf = Mms @ TR[f'pvRich1PhDetSupFrameH{side}Transform']; Mq = Mms @ TR[f'pvRich1GQuartzWH{side}Transform']
        n_ = np.array([0, sg*nPD[1], nPD[2]]); frames.append(Mf)
        c_ = ap(Mf, (0,0,zDet))
        planes.append({"Half": "top" if side == 0 else "bottom", "PhotocathodePlaneCentre": c_, "Normal": n_,
                       "UAxis": Mf[:3,0], "VAxis": Mf[:3,1], "FrameCentre": ap(Mf, (0,0,0)),
                       "FrameSize": [ev('Rh1PhDetSupXSize'), ev('Rh1PhDetSupYSize'), ev('Rh1PhDetSupZSize')],
                       "PlaneConstant": float(n_ @ c_)})
        windows.append({"Half": "top" if side == 0 else "bottom", "EntryFaceCentre": ap(Mq, (0,0,-ev('Rh1QuartzWindowZSize')/2)),
                        "Centre": ap(Mq, (0,0,0)), "Normal": n_, "Thickness": ev('Rh1QuartzWindowZSize'),
                        "Size": [ev('Rh1QuartzWindowXSize'), ev('Rh1QuartzWindowYSize')]})
    nMx, nMy = int(ev('Rh1NumPMTModulesInRow')), int(ev('Rh1NumPMTModulesInColumn'))
    newArr = int(ev('Rh1NumECRInOuterCornerModuleRow')) == 0
    def ecr_range(icol, irow):
        t = 0
        if icol == 0: t = 3 if irow == 0 else 1
        elif icol == nMx-1: t = 4 if irow == 0 else 2
        rng = {0: (0,4), 1: (1,4), 2: (0,3), 3: (0,0) if newArr else (2,4), 4: (0,0) if newArr else (0,2)}[t]
        return rng, t
    ecrT = [T(Rz(ev('RhStdECRRotZ')), (ev('RhStdECRXLocationInModuleBegin')+ic*ev('RhStdECRXDelta'),
             ev('RhStdECRYLocationInModule'), ev('RhStdECRZLocationInModule'))) for ic in range(int(ev('Rh1NumECRInStdModule')))]
    pmtT = [T(Rz(ev(f'RhPMTRotationZInECRP{ip}')), (ev(f'RhPMTMasterXLocationInECRP{ip}'), ev(f'RhPMTMasterYLocationInECRP{ip}'),
             ev('RhPMTMasterZLocationInECR'))) @ T(Ry(ev('RhPMTRotY'))) for ip in range(int(ev('RhNumPMTInECR')))]
    zPC = ev('RhPMTPhCathodeZPos') + 0.5*ev('RhPMTPhCathodeZThickness')     # front of the photocathode = inner face of the window
    rotZm = ev('RhPMTModuleRotZ'); pmts = []
    for side in (0, 1):
        for irow in range(nMy):
            for icol in range(nMx):
                if side == 0:
                    pos = (ev('Rh1PMTModuleXLocationStartTop')+icol*ev('Rh1PMTModuleTopShiftX'),
                           ev('Rh1PMTModuleYLocationStartTop')+irow*ev('Rh1PMTModuleTopShiftY'), ev('Rh1PMTModuleMasterZ'))
                    Mm = T(t=pos) if newArr else T(Rz(rotZm), pos)
                else:
                    pos = (ev('Rh1PMTModuleXLocationStartBot')+icol*ev('Rh1PMTModuleBotShiftX'),
                           ev('Rh1PMTModuleYLocationStartBot')+irow*ev('Rh1PMTModuleBotShiftY'), ev('Rh1PMTModuleMasterZ'))
                    Mm = T(Rz(rotZm), pos) if newArr else T(t=pos)
                (b, e), mt = ecr_range(icol, irow)
                for iec in range(b, e):
                    for ip in range(len(pmtT)):
                        Ml = Mm @ ecrT[iec] @ pmtT[ip]; cf = ap(Ml, (0,0,zPC)); c = ap(frames[side] @ Ml, (0,0,zPC))
                        pmts.append([side, irow, icol, mt, iec, ip, round(float(cf[0]),4), round(float(cf[1]),4),
                                     round(float(c[0]),4), round(float(c[1]),4), round(float(c[2]),4)])
    PDc, QWe = planes[0]['PhotocathodePlaneCentre'], windows[0]['EntryFaceCentre']
    ha = ev.get('RhPMTPhCathodeActiveLengthSize', ev('RhPMTNumPixelsInRow')*ev('RhPMTPixelXSize'))/2
    uT = [p[6] for p in pmts if p[0] == 0]; vT = [p[7] for p in pmts if p[0] == 0]
    tmpl = dict(sizeTrnsvrsPriMir=size2, sizeThrdDimPriMir=sph[0]['corners'][:,0].max()-sph[1]['corners'][:,0].min(),
                tiltPriMirChordDegree=tilt_deg, thetaMinPriMir=thetaMin, p2z=P2[0], radiusPriMir=Rp,
                sizeTrnsvrsSecMir=sc.max()-sc.min(), sizeThrdDimSecMir=allc[:,0].max()-allc[:,0].min(),
                tiltSecMirRad=ev('Rh1Mirror2VertTilt'), zSecMir=fcen[2], xSecMir=fcen[1], p4z=end_hi[2],
                zScreen=PDc[2], xScreen=PDc[1], tiltScreenFromVertRad=math.acos(nPD[1]),
                screenActiveHalfV=max(vT)+ha, screenActiveHalfU=max(uT)+ha,
                distanceQuartzPlateFromPD=float((QWe-PDc) @ nPD), quartzPlateOffsetAlongPlane=float((QWe-PDc) @ tPD),
                quartzPlateThick=ev('Rh1QuartzWindowZSize'), primaryCoCz=C2[0], primaryCoCx=C2[1],
                flatPlaneConstant=dTop, flatRadiusMinM=min(f['rin'] for f in flat.values())/1e3,
                flatRadiusMaxM=max(f['rin'] for f in flat.values())/1e3)
    return dict(sph=sph, hy=hy, hz=hz, P1=P1, P2=P2, C2=C2, Rp=Rp, size2=size2, tilt_deg=tilt_deg, thetaMin=thetaMin, vrtx=vrtx,
                flat=flat, nTop=nTop, dTop=dTop, end_lo=end_lo, end_hi=end_hi, fcen=fcen, fl=sc.max()-sc.min(),
                planes=planes, windows=windows, pmts=pmts, tmpl=tmpl)

# ---------------------------------------------------------------- Wolfram output
def wn(x, d=4):
    s = f"{float(x):.{d}f}"
    if '.' in s: s = s.rstrip('0').rstrip('.') if not s.endswith('.0') else s
    return s if s != '-0' else '0'
def wstr(s): return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'
def wassoc(d, ind=1):
    pad = "  "*ind
    return "<|" + CRLF + ("," + CRLF).join(pad + wstr(k) + " -> " + wval(v, ind+1) for k, v in d.items()) + CRLF + "  "*(ind-1) + "|>"
def wval(v, ind):
    if isinstance(v, dict): return wassoc(v, ind)
    if isinstance(v, str): return wstr(v)
    if isinstance(v, (bool, np.bool_)): return "True" if v else "False"
    if isinstance(v, (int, np.integer)): return str(int(v))
    if isinstance(v, (float, np.floating)): return wn(v, 6)
    if isinstance(v, np.ndarray): v = v.tolist()
    if isinstance(v, (list, tuple)):
        if all(isinstance(x, (int, float, np.integer, np.floating)) for x in v):
            return "{" + ",".join(str(int(x)) if isinstance(x, (int, np.integer)) else wn(x, 6) for x in v) + "}"
        return "{" + ("," + CRLF + "  "*ind).join(wval(x, ind+1) for x in v) + "}"
    raise TypeError(type(v))

def build_assoc(C, G, version, source):
    ev = C; sph = G['sph']; hy, hz = G['hy'], G['hz']
    quads = [{"Name": f"Q{q}", "Half": "top" if q < 2 else "bottom", "Radius": sph[q]['R'], "CentreOfCurvature": sph[q]['coc'],
              "SegmentCentre": sph[q]['pole'], "Axis": (sph[q]['pole']-sph[q]['coc'])/sph[q]['R'], "Corners": sph[q]['corners'],
              "LocalSize": [2*hz, 2*hy],
              "Rotations": {"XRot": ev(f'Rh1Mirror1QuadrantXRotQ{q}'), "ZRot": ev(f'Rh1Mirror1QuadrantZRotQ{q}'), "YRot": ev(f'Rh1Mirror1QuadrantYRotQ{q}')},
              "Transform": sph[q]['M'][:3,:].round(9)} for q in range(4)]
    flats = [{"Segment": s, "Quadrant": f"Q{f['q']}", "Half": "top" if s < 8 else "bottom", "Radius": f['rin'], "Thickness": f['rout']-f['rin'],
              "ReflectingFaceCentre": f['cen_in'], "BackFaceCentre": f['cen_out'], "NormalTowardsCentreOfCurvature": -f['n'],
              "CentreOfCurvature": f['coc'], "ReflectingFaceCorners": f['cor_in'], "DistanceFromNominalPlane": f['dplane']}
             for s, f in G['flat'].items()]
    pmt_cols = ["half","irow","icol","moduleType","ec","pmtInEC","u","v","X","Y","Z"]
    return {
        "Version": version,
        "Source": source,
        "Frame": "LHCb global frame: x horizontal, y up, z along the beam; mm. The optics-def template of RICH1 uses (z, x_template) = (z, y) of the top half.",
        "SphericalMirror": {"Radius": G['Rp'], "Quadrants": quads, "BeamHoleRadius": ev('Rh1Mirror1NominalBeamHoleRadialSize'),
                            "Section2D": {"Note": "section x = 0 of the top sphere, as the optics-def template wants it", "LowerEnd": G['P1'], "UpperEnd": G['P2'],
                                          "CentreOfCurvature": G['C2'], "ChordLength": G['size2'], "ChordTiltDegree": G['tilt_deg'], "ThetaMin": G['thetaMin'], "Vertex": G['vrtx']}},
        "FlatMirror": {"NominalPlaneTop": {"Normal": G['nTop'], "Constant": G['dTop'], "Note": "n.r = constant; the bottom half has normal {0,-ny,nz}"},
                       "Tilt": ev('Rh1Mirror2VertTilt'), "SegmentSize": [ev('Rh1Mirror2SingleXSize'), ev('Rh1Mirror2SingleYSize'), ev('Rh1Mirror2ZSize')],
                       "Gaps": [ev('Rh1Mirror2XNetGap'), ev('Rh1Mirror2YNetGap')], "Segments": flats,
                       "Section2D": {"Note": "reflecting face of the top half, (z, y)", "UpperEnd": [G['end_hi'][2], G['end_hi'][1]],
                                     "LowerEnd": [G['end_lo'][2], G['end_lo'][1]], "Centre": [G['fcen'][2], G['fcen'][1]], "Length": G['fl']}},
        "QuartzWindow": G['windows'],
        "PhotodetectorPlane": G['planes'],
        "PMT": {"Count": len(G['pmts']), "PerHalf": sum(1 for p in G['pmts'] if p[0] == 0),
                "Modules": "6 x 11 per half, pitch 224 (u) x 56.5 (v); corner modules of the outer row empty, edge columns with 3 of 4 ECs",
                "Pitch": "28 mm inside an EC, 56 mm between ECs (u); 28 mm inside a module, 28.5 mm between modules (v)",
                "PixelSize": ev('RhPMTPixelXSize'), "PixelsPerSide": int(ev('RhPMTNumPixelsInRow')), "ActiveSize": ev.get('RhPMTPhCathodeActiveLengthSize', ev('RhPMTNumPixelsInRow')*ev('RhPMTPixelXSize')),
                "WindowThickness": ev('RhPMTQuartzThickness'), "PhotocathodeAt": "inner face of the window; the outer face is 0.8 mm towards the mirrors",
                "Columns": pmt_cols, "Note": "u, v: photocathode centre in the plane frame (u = x_LHCb for the top half, v along the plane); X, Y, Z: LHCb",
                "Table": G['pmts']}
    }

# ---------------------------------------------------------------- main
def get_tree(args):
    if args.tree: return pathlib.Path(args.tree), None
    tmp = tempfile.TemporaryDirectory()
    paths = [f"compact/components/Rich/{args.version}/Rich1"] + ([f"compact/components/Pipe/{args.pipe}"] if args.pipe else [])
    out = subprocess.run(["git", "-C", args.detector, "archive", args.ref] + paths, capture_output=True, check=True).stdout
    with tarfile.open(fileobj=io.BytesIO(out)) as t:
        t.extractall(tmp.name, filter="data")
    return pathlib.Path(tmp.name), tmp

def main():
    ap_ = argparse.ArgumentParser(description=__doc__)
    ap_.add_argument("--detector", help="Detector git clone"); ap_.add_argument("--ref", help="git ref, e.g. origin/Rich-Run3-Run5-StackGlue-August29-2026")
    ap_.add_argument("--tree", help="instead of --detector/--ref: a folder holding compact/components/Rich/<version>/Rich1")
    ap_.add_argument("--version", required=True, help="Rich_Run5_v3, Rich_Run5_v4, Rich_Run5_v5, trunk, ...")
    ap_.add_argument("--out", required=True); ap_.add_argument("--date", default=datetime.date.today().isoformat())
    ap_.add_argument("--extra-xml", nargs="*", default=[], help="more XML files with <constant>s, read first (e.g. the Pipe parameters)")
    # 2026-12-27: the two parameter files that Pipe/<version>/PipeCommon.xml includes, as the full detector description does
    ap_.add_argument("--pipe", default="", help="Pipe version for the beam-pipe constants, e.g. proto-run5-v00.00 (needed by Rich_Run5_v3)")
    ap_.add_argument("--branch", default=""); ap_.add_argument("--commit", default=""); ap_.add_argument("--same-as", default="")
    args = ap_.parse_args()
    if not args.tree and not (args.detector and args.ref): ap_.error("give --tree, or --detector and --ref")
    tree, tmp = get_tree(args)
    if args.detector and not args.commit:
        args.commit = subprocess.run(["git", "-C", args.detector, "rev-parse", args.ref], capture_output=True, text=True).stdout.strip()
    rich1 = tree/f"compact/components/Rich/{args.version}/Rich1"
    pipe = [tree/f"compact/components/Pipe/{args.pipe}"/n for n in ("PipeGeomParams.xml", "PipeBeforeMagGeomParams.xml")] if args.pipe else []
    C = Constants(rich1, pipe + list(args.extra_xml)); TR = load_transforms(rich1, C); G = extract(C, TR)
    source = {"Repository": "https://gitlab.cern.ch/lhcb/Detector", "Branch": args.branch or (args.ref or ""), "Commit": args.commit,
              "Path": f"compact/components/Rich/{args.version}/Rich1",
              "Builder": "Detector/Rich1/src/src_geo/Rich1_geo_RUN3_RUN5.cpp, Detector/Rich1/src/RichDescUtilSrc/RichPmtGeoAux.cpp"}
    if args.pipe: source["PipeParameters"] = f"compact/components/Pipe/{args.pipe}: PipeGeomParams.xml, PipeBeforeMagGeomParams.xml"
    if args.same_as: source["SameRICH1As"] = args.same_as
    source["ExtractedOn"] = args.date
    source["Method"] = ("constants evaluated from the XML in include order (comments removed; units mm, rad); placements composed as "
                        "dd4hep::xml::createTransformation (pairs position-rotation, rotation RotationZYX(z,y,x)); PMT array as "
                        "RichPmtGeoAux::CreateRich1Pmt*Transforms; not cross-checked against a DD4hep dump")
    out = pathlib.Path(args.out); out.mkdir(parents=True, exist_ok=True)
    stem = f"gauss-{args.version}-rich1"
    hdr = (f"(* ::Package:: *){CRLF}(* {args.date}: Gauss RICH1 geometry, {args.version}, 3D, from the DD4hep description of the LHCb simulation (Detector project).{CRLF}"
           f"   Data only: Get[file] returns an Association; nothing is defined. See README.md in this folder. *){CRLF}")
    (out/f"{stem}-geometry_{args.date}.wl").write_bytes((hdr + wassoc(build_assoc(C, G, args.version, source)) + CRLF).encode())
    lines = ["half,irow,icol,moduleType,ec,pmtInEC,u,v,X,Y,Z"] + [",".join(str(x) for x in p) for p in G['pmts']]
    (out/f"{stem}-pmts_{args.date}.csv").write_bytes((CRLF.join(lines) + CRLF).encode())
    (out/f"{stem}-template-params_{args.date}.txt").write_bytes(
        (CRLF.join(f"{k}={wn(v, 7)};" for k, v in G['tmpl'].items()) + CRLF).encode())
    print(f"{args.version}: {len(G['pmts'])} PMTs; written to {out}")
    for k, v in G['tmpl'].items(): print(f"  {k} = {wn(v, 4)}")
    if tmp: tmp.cleanup()

if __name__ == "__main__":
    main()
