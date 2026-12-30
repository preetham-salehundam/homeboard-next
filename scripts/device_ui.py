#!/usr/bin/env python3
"""ADB-only semantic taps for the HomeBoard Next acceptance checks."""
import re
import subprocess
import sys
import unicodedata
import xml.etree.ElementTree as ET
ADB=['adb','-s','192.168.4.68:5555']
subprocess.run(ADB+['shell','uiautomator','dump','/data/local/tmp/homeboard-next-ui.xml'],check=True,stdout=subprocess.DEVNULL)
xml=subprocess.check_output(ADB+['exec-out','cat','/data/local/tmp/homeboard-next-ui.xml'])
label=sys.argv[1]
def clean(value):return ''.join(c for c in value if unicodedata.category(c)!='Cf')
nodes=[n for n in ET.fromstring(xml).iter('node') if label in (clean(n.get('text','')+'\n'+n.get('content-desc','')).splitlines())]
if not nodes:raise SystemExit('Requested control not found: '+label)
for n in nodes:
 b=list(map(int,re.findall(r'\d+',n.get('bounds',''))))
 if len(b)==4 and b[2]>b[0] and b[3]>b[1]:
  subprocess.run(ADB+['shell','input','tap',str((b[0]+b[2])//2),str((b[1]+b[3])//2)],check=True)
  print('Tapped:',label)
  break
else:raise SystemExit('Control has no visible bounds')
