import base64, copy, hmac, json, os, re, secrets, signal, subprocess, threading, time, urllib.error, urllib.parse, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

VERSION='0.7.3'
ROOT=Path('/data')
CONFIGS=ROOT/'configs'
ACTIVE=Path('/reforger/Configs/config.json')
for p in (CONFIGS, ACTIVE.parent, ROOT/'logs'): p.mkdir(parents=True,exist_ok=True)
os.chmod(ROOT,0o700)
lock=threading.RLock()
proc=None
PASSWORD=os.environ.get('MANAGER_PASSWORD','')
if len(PASSWORD)<12: raise SystemExit('MANAGER_PASSWORD muss mindestens 12 Zeichen enthalten')
DEFAULT={'bindAddress':'0.0.0.0','bindPort':2001,'game':{'name':'Mein Arma Reforger Server','password':'','passwordAdmin':'','admins':[],'scenarioId':'{ECC61978EDCC2B5A}Missions/23_Campaign.conf','maxPlayers':32,'visible':True,'crossPlatform':True,'supportedPlatforms':['PLATFORM_PC','PLATFORM_XBL','PLATFORM_PSN'],'gameProperties':{'serverMaxViewDistance':2500,'serverMinGrassDistance':50,'networkViewDistance':1000,'disableThirdPerson':False,'fastValidation':True,'battlEye':True},'mods':[]}}
def safe_name(n):
 if not isinstance(n,str) or not re.fullmatch(r'[A-Za-z0-9_-]{1,60}',n): raise ValueError('Profilname: nur Buchstaben, Ziffern, _ und -, maximal 60 Zeichen.')
 return n

def write(path, obj):
 tmp=path.with_suffix('.tmp'); tmp.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n'); os.chmod(tmp,0o600); os.replace(tmp,path)
def validate(c):
 if not isinstance(c,dict) or not isinstance(c.get('game'),dict): raise ValueError('Die JSON-Datei benötigt ein game-Objekt.')
 g=c['game']
 if not isinstance(g.get('mods',[]),list) or not isinstance(g.get('admins',[]),list): raise ValueError('game.mods und game.admins müssen Listen sein.')
 return c

class RateLimitError(Exception): pass
api_lock=threading.Lock()
last_request=0.0
cache_dir=ROOT/'workshop-cache'
cache_dir.mkdir(exist_ok=True)
def fetch(path):
 global last_request
 # Nur feste API-Pfade speichern; Suchabfragen werden nicht gecacht.
 cacheable=bool(re.fullmatch(r'mods/[0-9A-F]{16}(?:/dependencies)?',path))
 cache=cache_dir/(path.replace('/','_')+'.json')
 if cacheable and cache.exists() and time.time()-cache.stat().st_mtime<3600:
  try: return json.loads(cache.read_text())
  except (ValueError,OSError): pass
 with api_lock:
  for attempt in range(3):
   pause=2.2-(time.monotonic()-last_request)
   if pause>0: time.sleep(pause)
   req=urllib.request.Request('https://api.reforgermods.net/v2/'+path,headers={'User-Agent':'ReforgerWerkstatt/0.2','Accept':'application/json'})
   try:
    last_request=time.monotonic()
    with urllib.request.urlopen(req,timeout=20) as r:
     status=r.status
     retry=r.headers.get('Retry-After','5')
     if status==200:
      result=json.load(r)
      if cacheable: write(cache,result)
      return result
     if status!=202: raise ValueError('Unerwarteter API-Status '+str(status))
   except urllib.error.HTTPError as e:
    if e.code not in (429,503): raise ValueError('Workshop-Dienst meldet HTTP '+str(e.code)) from e
    retry=e.headers.get('Retry-After','60')
    try: delay=max(1,int(retry))
    except (ValueError,TypeError): delay=60
    if delay>30 or attempt==2: raise RateLimitError('Workshop-Dienst ist begrenzt oder vorübergehend nicht verfügbar. Nach '+str(delay)+' Sekunden erneut versuchen.') from e
    time.sleep(delay); continue
   try: delay=max(1,int(retry))
   except (ValueError,TypeError): delay=5
   if delay>30 or attempt==2: raise RateLimitError('Workshop-Daten werden vorbereitet. Nach '+str(delay)+' Sekunden erneut versuchen.')
   time.sleep(delay)
 raise RateLimitError('Workshop-Daten vorübergehend nicht verfügbar.')
def resolve(roots, progress=None, initial_names=None):
 found={}; visiting=set(); failed=set(); errors=[]; scenarios=[]; graph={}
 names=dict(initial_names or {}); discovered={x.upper() for x in roots if isinstance(x,str) and re.fullmatch(r'[0-9A-Fa-f]{16}',x)}; checked=set()
 def report(mid):
  if progress: progress({'mod_id':mid,'mod_name':names.get(mid) or 'Name wird ermittelt','checked':len(checked),'discovered':len(discovered)})
 def visit(mid):
  mid=mid.upper()
  if not re.fullmatch(r'[0-9A-F]{16}',mid): errors.append('Ungültige Mod-ID: '+mid); return
  if mid in found or mid in failed: return
  if mid in visiting: errors.append('Abhängigkeitskreis bei '+mid); return
  if len(found)+len(visiting)>=200: errors.append('Limit von 200 Mods erreicht'); return
  visiting.add(mid)
  report(mid)
  try:
   data=fetch('mods/'+mid); mod=data.get('mod')
   if not isinstance(mod,dict): raise ValueError('Mod-Details fehlen in der Antwort')
   names[mid]=mod.get('name') or names.get(mid) or mid;report(mid)
   deps=mod.get('dependencies')
   if not isinstance(deps,list):
    depdata=fetch('mods/'+mid+'/dependencies').get('data')
    deps=depdata.get('dependencies') if isinstance(depdata,dict) else None
   if not isinstance(deps,list): raise ValueError('Abhängigkeiten fehlen auch in der gesonderten API-Antwort')
   graph[mid]=[dep['id'].upper() for dep in deps if isinstance(dep,dict) and isinstance(dep.get('id'),str)]
   checked.add(mid)
   for dep in deps:
    if isinstance(dep,dict) and isinstance(dep.get('id'),str):
     depid=dep['id'].upper()
     if re.fullmatch(r'[0-9A-F]{16}',depid):
      discovered.add(depid)
      if isinstance(dep.get('name'),str) and dep['name']: names.setdefault(depid,dep['name'])
   report(mid)
   for dep in deps:
    if not isinstance(dep,dict) or not isinstance(dep.get('id'),str): errors.append('Ungültige Abhängigkeit bei '+mid); continue
    visit(dep['id'])
   found[mid]={'modId':mid,'name':mod.get('name') or mid,'version':''}
   for scenario in (mod.get('scenarios') or []):
    if isinstance(scenario,dict) and isinstance(scenario.get('gameId'),str): scenarios.append({'id':scenario['gameId'],'name':scenario.get('name') or scenario['gameId'],'mod':mod.get('name') or mid})
  except RateLimitError: raise
  except Exception as e: failed.add(mid); checked.add(mid); report(mid); errors.append(mid+': '+str(e))
  finally: visiting.remove(mid)
 try:
  for mid in roots: visit(mid)
 except RateLimitError as e: errors.append(str(e))
 return {'mods':list(found.values()),'errors':errors,'scenarios':scenarios,'graph':graph}
jobs={}
jobs_lock=threading.Lock()
def create_resolve_job(roots, names):
 if not isinstance(roots,list) or len(roots)>200 or any(not isinstance(x,str) or len(x)>200 for x in roots): raise ValueError('Ungültige Modliste; maximal 200 Einträge.')
 if not isinstance(names,dict) or len(names)>200 or any(not isinstance(k,str) or not re.fullmatch(r'[0-9A-F]{16}',k) or not isinstance(v,str) or len(v)>300 for k,v in names.items()): raise ValueError('Ungültige Modnamen.')
 with jobs_lock:
  now=time.monotonic()
  for key in list(jobs):
   if jobs[key]['state']!='running' and now-jobs[key]['finished_at']>1800: del jobs[key]
  if any(j['state']=='running' for j in jobs.values()): raise ValueError('Eine Abhängigkeitsprüfung läuft bereits. Bitte warten und erneut versuchen.')
  while len(jobs)>=20: del jobs[min(jobs,key=lambda k:jobs[k].get('finished_at',now))]
  job_id=secrets.token_urlsafe(18)
  jobs[job_id]={'state':'running','started_at':now,'mod_id':'','mod_name':'','checked':0,'discovered':len(set(x.upper() for x in roots if re.fullmatch(r'[0-9A-Fa-f]{16}',x)))}
 def report(values):
  with jobs_lock: jobs[job_id].update(values)
 def worker():
  try:
   result=resolve(roots,report,names)
   with jobs_lock: jobs[job_id].update(state='done',result=result,finished_at=time.monotonic())
  except Exception as e:
   with jobs_lock: jobs[job_id].update(state='error',error=str(e),finished_at=time.monotonic())
 threading.Thread(target=worker,daemon=True).start()
 return job_id
def read_resolve_job(job_id):
 with jobs_lock:
  j=jobs.get(job_id)
  if not j: raise ValueError('Prüfung nicht gefunden oder abgelaufen.')
  result=copy.deepcopy(j)
 result['elapsed_seconds']=round((result.get('finished_at',time.monotonic())-result['started_at']),1)
 result.pop('started_at',None);result.pop('finished_at',None)
 return result
current_log_offset=None
def start():
 global proc, current_log_offset
 with lock:
  if proc and proc.poll() is None: raise ValueError('Server läuft bereits.')
  if not ACTIVE.exists(): raise ValueError('Zuerst ein Profil aktivieren.')
  log=open(ROOT/'logs/server.log','ab',buffering=0)
  current_log_offset=log.tell()
  try: proc=subprocess.Popen(['python3','/app/launch.py'],env={**os.environ,'ARMA_CONFIG':'config.json'},stdout=log,stderr=subprocess.STDOUT,start_new_session=True)
  finally: log.close()
def stop():
 global proc
 with lock:
  if proc and proc.poll() is None:
   os.killpg(proc.pid,signal.SIGTERM)
   try: proc.wait(timeout=20)
   except subprocess.TimeoutExpired: os.killpg(proc.pid,signal.SIGKILL); proc.wait()
last_cpu=None
def process_metrics():
 global last_cpu
 if not proc or proc.poll() is not None: last_cpu=None; return None
 ticks=0; rss=0; has_game=False; members=0
 for entry in Path('/proc').iterdir():
  if not entry.name.isdigit(): continue
  try:
   raw=(entry/'stat').read_text(); fields=raw[raw.rfind(')')+2:].split()
   if int(fields[2])!=proc.pid: continue
   members+=1; ticks+=int(fields[11])+int(fields[12]); rss+=max(0,int(fields[21]))*os.sysconf('SC_PAGE_SIZE')
   cmd=(entry/'cmdline').read_bytes().replace(b'\x00',b' ').decode(errors='replace')
   if re.search(r'(?:^|[/ ])ArmaReforgerServer(?: |$)',cmd): has_game=True
  except (OSError,ValueError,IndexError): continue
 now=time.monotonic(); cpu=None
 if last_cpu and now>last_cpu[0] and ticks>=last_cpu[1]: cpu=round((ticks-last_cpu[1])/os.sysconf('SC_CLK_TCK')/(now-last_cpu[0])*100,1)
 last_cpu=(now,ticks)
 try: cpus=os.sched_getaffinity(0)
 except (AttributeError,OSError): cpus=set(range(os.cpu_count() or 1))
 physical=set()
 for cpu_id in cpus:
  try:
   p=Path('/sys/devices/system/cpu')/('cpu'+str(cpu_id))/'topology'
   physical.add(((p/'physical_package_id').read_text().strip(),(p/'core_id').read_text().strip()))
  except OSError: physical=set(); break
 logical=max(1,len(cpus)); cores=len(physical) if physical else None
 return {'cpu_percent_one_core':cpu,'cpu_percent_total':round(cpu/logical,1) if cpu is not None else None,'logical_cpus':logical,'physical_cores':cores,'ram_bytes':rss,'game_process':has_game,'process_count':members}
def status():
 running=bool(proc and proc.poll() is None); metrics=process_metrics() if running else None
 return {'running':running,'returncode':proc.poll() if proc else None,'phase':('Spielserver-Prozess läuft' if metrics and metrics['game_process'] else 'Initialisiert / startet' if running else 'Gestoppt'),'metrics':metrics,'version':VERSION}

class Handler(BaseHTTPRequestHandler):
 def log_message(self,fmt,*args): pass
 def auth(self):
  try:
   t=self.headers.get('Authorization',''); raw=base64.b64decode(t[6:],validate=True).decode(); user,pw=raw.split(':',1)
   return t.startswith('Basic ') and hmac.compare_digest(user,'admin') and hmac.compare_digest(pw,PASSWORD)
  except Exception: return False
 def send(self,obj,status=200,typ='application/json; charset=utf-8'):
  data=json.dumps(obj,ensure_ascii=False).encode() if typ.startswith('application/json') else obj
  self.send_response(status); self.send_header('Content-Type',typ); self.send_header('Cache-Control','no-store'); self.send_header('X-Content-Type-Options','nosniff'); self.send_header('Content-Security-Policy',"default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'; connect-src 'self'; img-src 'self' https://raw.githubusercontent.com; frame-ancestors 'none'"); self.send_header('Content-Length',str(len(data))); self.end_headers(); self.wfile.write(data)
 def allowed(self):
  if self.auth(): return True
  self.send_response(401); self.send_header('WWW-Authenticate','Basic realm="Reforger Werkstatt"'); self.send_header('Content-Length','0'); self.end_headers(); return False
 def do_GET(self):
  if not self.allowed(): return
  try:
   u=urllib.parse.urlsplit(self.path); q=urllib.parse.parse_qs(u.query)
   if u.path=='/': return self.send(Path('/opt/manager/index.html').read_bytes(),typ='text/html; charset=utf-8')
   if u.path=='/icon.png': return self.send(Path('/opt/manager/icon.png').read_bytes(),typ='image/png')
   if u.path=='/api/default': return self.send(copy.deepcopy(DEFAULT))
   if u.path=='/api/resolve-job': return self.send(read_resolve_job(q.get('id',[''])[0]))
   if u.path=='/api/profiles': return self.send({'profiles':[p.stem for p in sorted(CONFIGS.glob('*.json'))],'status':status()})
   if u.path=='/api/modstate':
    p=ROOT/'modstate'/(safe_name(q.get('name',[''])[0])+'.json'); return self.send(json.loads(p.read_text()) if p.exists() else {'disabled':[]})
   if u.path=='/api/profile':
    p=CONFIGS/(safe_name(q.get('name',[''])[0])+'.json'); return self.send(json.loads(p.read_text()) if p.exists() else copy.deepcopy(DEFAULT))
   if u.path=='/api/search': return self.send(fetch('mods?'+urllib.parse.urlencode({'search':q.get('q',[''])[0],'page':q.get('page',['1'])[0]})))
   if u.path=='/api/log':
    p=ROOT/'logs/server.log'
    if not p.exists(): return self.send({'log':'','download_lines':[]})
    with p.open('rb') as f:
     end=f.seek(0,2); f.seek(max(0,end-30000)); log=f.read().decode(errors='replace')
     beginning=max(current_log_offset or 0,end-64000)
     if current_log_offset is None: lines=[]
     else:
      f.seek(beginning); recent=f.read().decode(errors='replace'); lines=[x for x in recent.splitlines() if re.search(r'download|workshop|addon',x,re.I)][-30:]
    return self.send({'log':log,'download_lines':lines})
   if u.path=='/api/log/export':
    p=ROOT/'logs/server.log'
    if not p.exists(): return self.send(b'',typ='text/plain; charset=utf-8')
    with p.open('rb') as f:
     size=f.seek(0,2); f.seek(max(0,size-50*1024*1024)); data=f.read(50*1024*1024)
    return self.send(data,typ='text/plain; charset=utf-8')
   self.send({'error':'Nicht gefunden'},404)
  except Exception as e: self.send({'error':str(e)},400)
 def do_POST(self):
  if not self.allowed(): return
  try:
   origin=self.headers.get('Origin'); host=self.headers.get('Host','')
   if origin and urllib.parse.urlsplit(origin).netloc!=host: raise ValueError('Fremde Herkunft nicht erlaubt')
   n=int(self.headers.get('Content-Length','0'))
   if n>2_000_000: raise ValueError('Anfrage zu groß')
   d=json.loads(self.rfile.read(n) or b'{}'); path=urllib.parse.urlsplit(self.path).path
   if path=='/api/save':
    name=safe_name(d['name']); config=validate(d['config']); disabled=d.get('disabled',[]); graph=d.get('graph',{})
    if not isinstance(disabled,list) or len(disabled)>200 or any(not isinstance(m,dict) or not re.fullmatch(r'[0-9A-F]{16}',m.get('modId','')) or not isinstance(m.get('name',''),str) for m in disabled): raise ValueError('Ungültige deaktivierte Mods')
    if not isinstance(graph,dict) or len(graph)>200 or any(not isinstance(k,str) or not re.fullmatch(r'[0-9A-F]{16}',k) or not isinstance(v,list) or len(v)>200 or any(not isinstance(i,str) or not re.fullmatch(r'[0-9A-F]{16}',i) for i in v) for k,v in graph.items()): raise ValueError('Ungültige Abhängigkeitsdaten')
    meta=ROOT/'modstate';meta.mkdir(exist_ok=True);write(meta/(name+'.json'),{'disabled':disabled,'graph':graph});write(CONFIGS/(name+'.json'),config);return self.send({'ok':True})
   if path=='/api/activate':
    p=CONFIGS/(safe_name(d['name'])+'.json')
    if status()['running']: raise ValueError('Server zuerst stoppen; Änderungen gelten nach Neustart.')
    write(ACTIVE,validate(json.loads(p.read_text()))); return self.send({'ok':True})
   if path=='/api/delete':
    name=safe_name(d['name']);(CONFIGS/(name+'.json')).unlink();(ROOT/'modstate'/(name+'.json')).unlink(missing_ok=True);return self.send({'ok':True})
   if path=='/api/resolve-job': return self.send({'id':create_resolve_job(d.get('ids'),d.get('names',{}))})
   if path=='/api/resolve': return self.send(resolve(d['ids']))
   if path=='/api/start': start(); return self.send(status())
   if path=='/api/stop': stop(); return self.send(status())
   self.send({'error':'Nicht gefunden'},404)
  except Exception as e: self.send({'error':str(e)},400)
if __name__=='__main__':
 s=ThreadingHTTPServer(('0.0.0.0',6444),Handler)
 def shutdown(*a):
  stop(); threading.Thread(target=s.shutdown,daemon=True).start()
 signal.signal(signal.SIGTERM,shutdown); signal.signal(signal.SIGINT,shutdown); s.serve_forever(); s.server_close()
