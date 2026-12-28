from pathlib import Path
import json
root = Path(__file__).resolve().parents[2]
rows = []
def walk(node, path):
    if not isinstance(node, dict): return
    if '$path' in node and node['$path'].startswith('src/'):
        source = (root/node['$path']).read_text(encoding='utf-8').replace('\r\n','\n').rstrip()+'\n'
        h = 0
        for b in source.encode(): h = (h*31+b)%2**32
        rows.append(dict(path=path, file=node['$path'], hash=h, size=len(source.encode())))
    for k,v in node.items():
        if not k.startswith('$'): walk(v,path+[k])
walk(json.loads((root/'default.project.json').read_text())['tree'], [])
code = '''local rows=game.HttpService:JSONDecode([====[DATA]====])
local out={checked=0,mismatches={}}
for _,e in rows do
 local m=game;for _,name in e.path do m=m and m:FindFirstChild(name)end
 if not m then table.insert(out.mismatches,e.file..":missing")else
  local s=m.Source:gsub("\\r\\n","\\n"):gsub("%s+$","").."\\n"
  local h=0;for i=1,#s do h=(h*31+s:byte(i))%4294967296 end
  if h~=e.hash or #s~=e.size then table.insert(out.mismatches,e.file)end
 end
 out.checked+=1
end
return out'''.replace('DATA',json.dumps(rows,separators=(',',':')))
(Path(__file__).parent/'check_sources.luau').write_text(code,encoding='utf-8')
