#!/usr/bin/env python3
# Docker giả mô phỏng TRỌN luồng thành công; MODE điều khiển lỗi:
#  ok | leak (rm container không xoá được) | netcreate_timeout (network create treo, network vẫn được tạo)
#  | sumfail (làm hỏng 1 file sau khi tạo checksum – mô phỏng qua biến) | notrunning_ready (state exited nhưng có đủ dấu hiệu)
import sys, os, json, time, subprocess, io, tarfile, csv, re
a=sys.argv[1:]; mode=os.environ.get('MODE','ok')
st='/tmp/fakebin/st2'; os.makedirs(st, exist_ok=True)
def P(s): sys.stdout.write(s+'\n')
def load(): 
    try: return json.load(open(st+'/db.json'))
    except: return {'c':{}, 'n':{}}
def save(db): json.dump(db, open(st+'/db.json','w'))
db=load()
LIB=os.environ['FAKE_LIB']
if a[:2]==['image','inspect']: P('sha256:fake' if '-f' in a else '[]'); sys.exit(0)
if a[:2]==['network','create']:
    name=a[-1]; nid='n'+str(abs(hash(name))%10**12); db['n'][nid]=name; save(db)
    if mode=='netcreate_timeout': time.sleep(100)
    P(nid); sys.exit(0)
if a[:2]==['network','rm']:
    db['n'].pop(a[2],None); save(db); sys.exit(0)
if a[:2]==['network','ls']:
    flt=[x for x in a if x.startswith('id=') or x.startswith('name=')]
    fmt='{{.ID}} {{.Name}}' in a
    for nid,nm in db['n'].items():
        if any((f.startswith('id=') and nid.startswith(f[3:])) or (f.startswith('name=') and f[5:] in nm) for f in flt):
            P(f'{nid} {nm}' if fmt else nid)
    sys.exit(0)
if a[0]=='run' and '--rm' in a:
    o=[x for x in a if x.endswith(':/o')][0].split(':')[0]
    if 'plan' in a: subprocess.run(['python3',LIB,'plan',o+'/TEST_MATRIX.csv'],check=True)
    if 'analyze' in a:
        subprocess.run(['python3',LIB,'analyze',o],check=True,stdout=subprocess.DEVNULL)
        if mode=='sumfail': os.chmod(o+'/RESULTS.csv',0)
    sys.exit(0)
if a[0]=='run' and '-d' in a:
    n=a[a.index('--name')+1]; cid='c'+str(abs(hash(n))%10**12)
    tpl=[x for x in a if ':/etc/nginx/templates' in x]; db['c'][cid]={'name':n,'tpl':tpl[0].split(':')[0] if tpl else ''}; save(db); P(cid); sys.exit(0)
if a[0]=='inspect':
    cid=a[-1]; P('exited/0' if mode=='notrunning_ready' else 'running/0'); sys.exit(0)
if a[0]=='logs':
    cid=a[-1]; P('/docker-entrypoint.sh: Configuration complete; ready for start up')
    f=st+'/audit_'+cid
    if os.path.exists(f): sys.stdout.write(open(f).read())
    sys.exit(0)
if a[0]=='exec':
    cid=a[1]; c=db['c'].get(cid,{}); cmd=' '.join(a[2:])
    if '/proc/1/cmdline' in cmd: P('nginx: master process nginx -g daemon off;'); sys.exit(0)
    if 'worker process' in cmd: P('1'); sys.exit(0)
    if cmd=='nginx -t': P('nginx: configuration file /etc/nginx/nginx.conf test is successful'); sys.exit(0)
    if 'modsecurity-override.conf' in cmd and cmd.startswith('cat'): sys.stdout.write(open(c['tpl']).read()); sys.exit(0)
    if 'SecRuleEngine' in cmd:
        for l in ['SecRuleEngine On','SecAuditEngine On','SecAuditLogParts ABHZ','SecAuditLogFormat JSON','SecAuditLogType Serial','SecAuditLog /dev/stdout',
                  'tx.blocking_paranoia_level=1','tx.detection_paranoia_level=1','tx.inbound_anomaly_score_threshold=5','tx.outbound_anomaly_score_threshold=4']: P(l)
        sys.exit(0)
    if 'client' in cmd:
        v=a[a.index('client')+1]; out=a[a.index('client')+2]
        sys.path.insert(0,os.path.dirname(LIB)); import fp2_lib as L
        gwid=[k for k,x in db['c'].items() if x['name'].startswith('fp2exec-gw-'+v)][0]
        rows=[]; aud=open(st+'/audit_'+gwid,'w')
        for cs in L.cases():
            name,kind,eb,ec=cs[0],cs[7],cs[5],cs[6]; code=eb if v=='baseline' else ec
            rid=f'fp2r2-{v}-{name}'; rows.append([v,name,rid,'t',code])
            rules=(['942230','949110'] if (kind in('fix','scope','url') or v=='baseline') else ['942100','949110']) if code==403 else []
            if cs[4]=='numeric': rules.append('920350')
            msgs=[{'message':'x','details':{'ruleId':r,'match':'found within ARGS:json.commentText: x'}} for r in rules]
            aud.write(json.dumps({'transaction':{'unique_id':'U'+rid,'request':{'headers':{'X-Request-Id':rid}},'response':{'http_code':code},'messages':msgs}})+'\n')
        bio=io.StringIO(); w=csv.writer(bio); w.writerow(['variant','case','x_request_id','utc','http_status']); w.writerows(rows)
        open(st+'/file_'+cid,'w').write(bio.getvalue()); sys.exit(0)
    sys.exit(0)
if a[0]=='cp':
    cid=a[1].split(':')[0]; data=open(st+'/file_'+cid,'rb').read()
    buf=io.BytesIO(); t=tarfile.open(fileobj=buf,mode='w'); ti=tarfile.TarInfo('x.csv'); ti.size=len(data); t.addfile(ti,io.BytesIO(data)); t.close()
    sys.stdout.buffer.write(buf.getvalue()); sys.exit(0)
if a[0]=='rm':
    for x in a[1:]:
        if x.startswith('-'): continue
        if mode=='leak' and db['c'].get(x,{}).get('name','').startswith('fp2exec-mock-candidate'): continue
        db['c'].pop(x,None)
    save(db); sys.exit(0)
if a[0]=='ps':
    if mode=='residual' and any(x.startswith('name=fp2exec-.*-') for x in a): P('cphantom')
    flt=[x for x in a if x.startswith('id=') or x.startswith('name=')]; fmt='{{.ID}} {{.Names}}' in a
    for cid,c in db['c'].items():
        if any((f.startswith('id=') and cid.startswith(f[3:])) or (f.startswith('name=') and re.search(f[5:],c['name'])) for f in flt):
            P(f"{cid} {c['name']}" if fmt else cid)
    sys.exit(0)
sys.exit(0)
