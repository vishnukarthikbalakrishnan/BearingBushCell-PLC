from __future__ import print_function
import os, traceback
from scriptengine import *
# Rebuilds the native project in CODESYS and logs compiler messages.
# Run through tools/Run-Codesys.ps1 -Action compile_check (CODESYS IronPython host, not desktop Python).
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES=os.path.join(ROOT,'tests','results')
if not os.path.isdir(RES): os.makedirs(RES)
f=open(os.path.join(RES,'compile_check.txt'),'w')
def log(s):
    f.write(str(s)+'\n'); f.flush()
try:
    p=projects.open(os.path.join(ROOT,'codesys','BearingBushCell.project'))
    app=p.find('Application',True)[0]
    log('SIMULATION '+str(p.find('EducationalSimulation',True)[0].get_simulation_mode()))
    app.rebuild()
    for cat in system.get_message_categories():
        for msg in system.get_messages(cat): log(msg)
    log('REBUILD DONE')
    p.close()  # not saved
except: log(traceback.format_exc())
f.close()
