#!/bin/sh
gzip -c /tmp/akd_log.txt > /tmp/akd_log.txt.gz
ls -l /tmp/akd_log.txt.gz
python3 - <<'PYEOF'
import os,base64,json,ssl,urllib.request,time,gzip
tok=open(os.path.expanduser('~/t1')).read().strip()
data=base64.b64encode(open('/tmp/akd_log.txt.gz','rb').read()).decode()
u='https://api.github.com/repos/tucoluqum48-lab/tmp-tok/contents/akd_log.txt.gz'
ctx=ssl._create_unverified_context()
sha=None
try:
    req=urllib.request.Request(u,headers={'Authorization':'token '+tok,'Accept':'application/vnd.github+json'})
    x=json.loads(urllib.request.urlopen(req,timeout=60,context=ctx).read().decode()); sha=x.get('sha')
except Exception:
    sha=None
for attempt in range(3):
    body={'message':'akd log gz','content':data}
    if sha: body['sha']=sha
    req=urllib.request.Request(u,method='PUT',data=json.dumps(body).encode(),headers={'Authorization':'token '+tok,'Accept':'application/vnd.github+json','Content-Type':'application/json'})
    try:
        x=urllib.request.urlopen(req,timeout=120,context=ctx); print('upload',x.status); break
    except Exception as e:
        print('try',attempt,'fail',repr(e)); time.sleep(3)
PYEOF
