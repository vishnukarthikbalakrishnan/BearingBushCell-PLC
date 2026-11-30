from __future__ import print_function
import os, sys, json, traceback, time, re
from scriptengine import *
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES=os.path.join(ROOT,'tests','results')
if not os.path.isdir(RES): os.makedirs(RES)
f=open(os.path.join(RES,'simulation.log'),'w')
def log(s):
    f.write(str(s)+'\n'); f.flush()
try:
    log(sys.version)
    target=os.environ.get('BEARING_CELL_PROJECT',os.path.join(ROOT,'codesys','BearingBushCell.project'))
    log('Validation project '+target)
    p=projects.open(target)
    dev=p.find('EducationalSimulation',True)[0]
    assert dev.get_simulation_mode(), 'Refusing non-simulation target'
    app=p.find('Application',True)[0]
    log('Simulation assertion passed; no gateway scan or connection used')
    with online.create_online_application(app) as oa:
        oa.login(OnlineChangeOption.Never,False)
        oa.start()
        log('Native simulation started: '+str(oa.application_state))
        oa.set_prepared_value('PLC_PRG.RunTests','TRUE')
        oa.write_prepared_values()
        deadline=time.time()+100
        while time.time()<deadline:
            done=oa.read_value('PLC_PRG.Tests.Done')
            if done.lower()=='true': break
            system.delay(1000)
            log('Progress '+str(oa.read_values(('PLC_PRG.Tests.Index','PLC_PRG.Tests.Passed','PLC_PRG.Tests.Failed'))))
        assert done.lower()=='true','Test harness did not complete'
        cases=json.load(open(os.path.join(ROOT,'tests','scenarios.json')))
        batch=list(oa.read_values(tuple(x for case in cases for x in ('PLC_PRG.Tests.Actual[%d]'%case['id'],'PLC_PRG.Tests.Result[%d]'%case['id']))))
        results=[]
        for offset,case in enumerate(cases):
            i=case['id']
            observed=batch[2*offset]
            passed=batch[2*offset+1].lower()=='true'
            result=dict(id=i,name=case['name'],expected=case['description'],predicate=case['expected'],observed=observed,status='PASS' if passed else 'FAIL',execution='Actual CODESYS simulation; 10ms logical model scans, 100 per task call')
            results.append(result); log(str(result))
        # A normal-time live cycle exercises the demonstration instance separately.
        oa.set_prepared_value('PLC_PRG.HMI.Start','TRUE'); oa.write_prepared_values()
        for i in range(9):
            system.delay(1000)
            log('LIVE '+str(oa.read_values(('PLC_PRG.Cell.State','PLC_PRG.Cell.Stats.Total','PLC_PRG.Cell.Stats.OK','PLC_PRG.Heartbeat'))))
        live=oa.read_values(('PLC_PRG.Cell.Stats.Total','PLC_PRG.Cell.Stats.OK','PLC_PRG.Cell.Fault.Code','PLC_PRG.Cell.Stats.LastCycle'))
        numbers=[int(x.split('#')[-1]) for x in live[:3]]
        duration=live[3].split('#')[-1]
        units={'d':86400000,'h':3600000,'m':60000,'s':1000,'ms':1}
        ms=sum(float(n)*units[u] for n,u in re.findall(r'([0-9.]+)(ms|d|h|m|s)',duration))
        results.append(dict(id=51,name='Normal task-time demonstration cycle',expected='One accepted part, no fault, cycle at least 6.3s',observed=str(list(live)),status='PASS' if numbers==[1,1,0] and 6300<=ms<7000 else 'FAIL',execution='Actual CODESYS simulation, normal 10ms cyclic task'))
        with open(os.path.join(RES,'test_results.json'),'w') as out: json.dump(results,out,indent=2)
        with open(os.path.join(RES,'regression_scan_checks.txt'),'w') as out: out.write(oa.read_value('PLC_PRG.Tests.ScanChecks'))
        oa.stop(); oa.logout()
    p.close()  # do not save: keep the committed project unchanged
    log('Finished; simulation stopped and logged out')
except:
    log(traceback.format_exc())
finally: f.close()
