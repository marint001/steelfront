# Where does the time of a step go? Measures the functions listed in tools/profile_gd.txt ("file function" per line): self time, whole time, calls per step.
# It changes the scripts, so only ever use it on a COPY of godot/ outside the repository:
#   cp -r godot <tmp>/godot; python tools/profile_gd.py <tmp>/godot tools/profile_gd.txt; <Godot> --headless --path <tmp>/godot --import
#   <Godot> --path <tmp>/godot --windowed -- --test=stepperf --size=256 --warm=1200 --steps=150     (alone; prints PROF lines)
# The timer itself costs some 0.3 us per call, so functions with hundreds of calls look a little slower than they are.
import re,sys,os
root=sys.argv[1]
if os.path.exists(os.path.join(root,'..','.git')): sys.exit('This is the repository, not a copy.')
sel=[l.split() for l in open(sys.argv[2]) if l.strip()]
by={}
for f,n in sel: by.setdefault(f,[]).append(n)
def params(s):
    out=[];d=0;cur=''
    for ch in s:
        if ch in '([{': d+=1
        if ch in ')]}': d-=1
        if ch==',' and d==0: out.append(cur);cur=''
        else: cur+=ch
    if cur.strip(): out.append(cur)
    return [re.match(r'\s*(\w+)',p).group(1) for p in out]
for f,ns in by.items():
    p=os.path.join(root,'scripts',f+'.gd'); s=open(p,encoding='utf-8',newline='').read().replace('\r\n','\n')
    for n in ns:
        m=re.search(r'^(static )?func %s\('%re.escape(n),s,re.M)
        if not m: print('missing',f,n); continue
        i=m.end();d=1;j=i
        while d: 
            if s[j] in '([{': d+=1
            if s[j] in ')]}': d-=1
            j+=1
        ps=s[i:j-1]; k=s.index(':',j); ret=s[j:k].strip(); st=m.group(1) or ''
        a=', '.join(params(ps)); void='void' in ret
        has= not void
        new='%sfunc %s(%s)%s:\n\tProf.a()\n\t'%(st,n,ps,' '+ret if ret else '')
        new+= ('%s_P(%s); Prof.b("%s.%s")\n'%(n,a,f,n)) if void else ('var r_P = %s_P(%s); Prof.b("%s.%s"); return r_P\n'%(n,a,f,n))
        s=s[:m.start()]+new+st+'func '+n+'_P('+s[i:]
    open(p,'w',encoding='utf-8',newline='').write(s)
open(os.path.join(root,'scripts','prof.gd'),'w').write('''extends Node
var on := false; var s0 := PackedInt64Array(); var sc := PackedInt64Array(); var n := 0; var T := {}
func _ready() -> void: s0.resize(256); sc.resize(256)
func a() -> void:
	if not on or OS.get_thread_caller_id() != OS.get_main_thread_id(): return
	sc[n] = 0; n += 1; s0[n - 1] = Time.get_ticks_usec()
func b(k: String) -> void:
	if not on or n == 0 or OS.get_thread_caller_id() != OS.get_main_thread_id(): return
	var e := Time.get_ticks_usec(); n -= 1; var d := e - s0[n]; if n > 0: sc[n - 1] += d
	var q = T.get(k); if q == null: q = [0, 0, 0]; T[k] = q
	q[0] += d - sc[n]; q[1] += d; q[2] += 1
''')
pg=os.path.join(root,'project.godot'); s=open(pg,encoding='utf-8').read(); print(re.findall(r'\[autoload\][^\[]*',s))
s=s.replace('[autoload]\n','[autoload]\n\nProf="*res://scripts/prof.gd"\n',1); open(pg,'w',encoding='utf-8').write(s)
