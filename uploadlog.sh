#!/bin/sh
log show --last 5m --predicate 'process == "akd"' > /tmp/akd_log.txt 2>&1
wc -l /tmp/akd_log.txt
python3 - <<'PYEOF'
import os,base64,json,ssl,urllib.request
tok=open(os.path.expanduser('~/t1')).read().strip()
data=base64.b64encode(open('/tmp/akd_log.txt','rb').read()).decode()
u='https://api.github.com/repos/tucoluqum48-lab/tmp-tok/contents/akd_log.txt'
ctx=ssl._create_unverified_context()
sha=None
try:
    req=urllib.request.Request(u,headers={'Authorization':'token '+tok,'Accept':'application/vnd.github+json'})
    x=json.loads(urllib.request.urlopen(req,timeout=30,context=ctx).read().decode()); sha=x.get('sha')
except Exception:
    sha=None
body={'message':'akd log','content':data}
if sha: body['sha']=sha
req=urllib.request.Request(u,method='PUT',data=json.dumps(body).encode(),headers={'Authorization':'token '+tok,'Accept':'application/vnd.github+json','Content-Type':'application/json'})
try:
    x=urllib.request.urlopen(req,timeout=30,context=ctx); print('upload',x.status)
except Exception as e:
    print('upload fail',repr(e))
PYEOF
