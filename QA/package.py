from pathlib import Path
import json,zipfile,hashlib,re,shutil
p=Path(__file__).resolve().parents[1]
(p/'Delivery').mkdir(exist_ok=True)
files=[]
for base in ['Sources','Widgets','Resources','Tests','PetalWorks.xcodeproj']:
 files.extend(q for q in (p/base).rglob('*') if q.is_file() and 'xcuserdata' not in q.parts and q.name != '.DS_Store')
files += [p/'README.md',p/'STORE-METADATA.json']
if (p/'REPORT.md').exists():files.append(p/'REPORT.md')
files += [p/'QA'/f for f in ['APPLE-SERVICES.md','ICON.md','foreground.sh','compose.py','locales.py','package.py','ledger.sh']]
with zipfile.ZipFile(p/'Delivery/SweetFactory-source.zip','w',zipfile.ZIP_DEFLATED) as z:
 for q in files:z.write(q,'SweetFactory/'+str(q.relative_to(p)))
for name,folder in [('SweetFactory-iOS-unsigned.zip','Build/DeviceDerived/Build/Products/Glaze-iphoneos/PetalWorks.app'),('SweetFactory-Simulator.zip','Build/SimRelease/Build/Products/Glaze-iphonesimulator/PetalWorks.app')]:
 app=p/folder
 if app.exists():
  with zipfile.ZipFile(p/'Delivery'/name,'w',zipfile.ZIP_DEFLATED) as z:
   for q in app.rglob('*'):
    if q.is_file() and q.name != '.DS_Store':z.write(q,'PetalWorks.app/'+str(q.relative_to(app)))
for manifest in (p/'QA').glob('*-attachments/manifest.json'):
 data=json.loads(manifest.read_text())
 # xcresulttool schema varies by Xcode; retain its authoritative manifest.
out={'spec_sha256':'fdf4a7d78c1e90dbb595f07a9c1d08280bbb96c70f7251ee598455fb9fecf460','readme_sha256':'f0134d4bc1eab47d1b8d3e37be06fc510be0744a7dc17b95e258885e08ef7e93','artifacts':{q.name:hashlib.sha256(q.read_bytes()).hexdigest() for q in (p/'Delivery').glob('*.zip')}}
(p/'Delivery/checksums.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps({q.name:q.stat().st_size for q in (p/'Delivery').glob('*.zip')}))
