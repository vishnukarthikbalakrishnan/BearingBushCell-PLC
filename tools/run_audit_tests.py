from __future__ import print_function
import os,json,time,traceback
from scriptengine import *
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
label=os.environ.get('BEARING_CELL_AUDIT_LABEL','audit_reproduction')
RES=os.path.join(ROOT,'tests','results')
if not os.path.isdir(RES): os.makedirs(RES)
f=open(os.path.join(RES,label+'.log'),'w')
def log(x):
    f.write(str(x)+'\n');f.flush()
try:
    p=projects.open(os.environ.get('BEARING_CELL_PROJECT',os.path.join(ROOT,'codesys','BearingBushCell.project')))
    assert p.find('EducationalSimulation',True)[0].get_simulation_mode()
    app=p.find('Application',True)[0]
    with online.create_online_application(app) as oa:
        oa.login(OnlineChangeOption.Never,False);oa.start()
        oa.set_prepared_value('PLC_PRG.RunAudit','TRUE');oa.write_prepared_values()
        deadline=time.time()+120
        while time.time()<deadline:
            if oa.read_value('PLC_PRG.Audit.Done').lower()=='true': break
            system.delay(500)
        assert oa.read_value('PLC_PRG.Audit.Done').lower()=='true','Audit timed out'
        cases=json.load(open(os.path.join(ROOT,'tests',os.environ.get('BEARING_CELL_CASES','exit_reproduction_cases.json'))))
        values=list(oa.read_values(tuple(x for case in cases for x in ('PLC_PRG.Audit.Result[%d]'%case['id'],'PLC_PRG.Audit.Actual[%d]'%case['id']))))
        results=[]
        for offset,case in enumerate(cases):
            result=dict(case,observed=values[2*offset+1],status='PASS' if values[2*offset].lower()=='true' else 'FAIL',execution='Actual CODESYS simulation, deterministic 10ms model scans')
            results.append(result);log(result)
        count=int(oa.read_value('PLC_PRG.Audit.TraceCount').split('#')[-1])
        traces=list(oa.read_values(tuple('PLC_PRG.Audit.Trace[%d]'%i for i in range(1,count+1)))) if count else []
        details=dict(results=results,traces=traces)
        if os.environ.get('BEARING_CELL_CASES')=='audit_cases.json':
            details['scan_checks']=int(oa.read_value('PLC_PRG.Audit.ScanChecks').split('#')[-1])
            details['invariant_failure_masks']=list(oa.read_values(tuple('PLC_PRG.Audit.InvariantFailures[%d]'%case['id'] for case in cases)))
        with open(os.path.join(RES,label+'.json'),'w') as out:json.dump(details,out,indent=2)
        oa.stop();oa.logout()
    p.close();log('Simulation stopped and logged out')
except:log(traceback.format_exc())
finally:f.close()
