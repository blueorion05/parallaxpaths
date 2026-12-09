import json
from pathlib import Path

root = Path.cwd()
expected = []

def visit(node, path):
    if not isinstance(node, dict):
        return
    source = node.get('$path')
    if source and source.endswith('.luau'):
        text = (root/source).read_text(encoding='utf-8-sig').replace('\r\n', '\n').rstrip()+'\n'
        data = text.encode('utf-8')
        h = 0
        for b in data:
            h = (h*31+b) % 4294967296
        expected.append(dict(path=path, file=source, hash=h, bytes=len(data)))
    for name, child in node.items():
        if not name.startswith('$'):
            visit(child, path+[name])

visit(json.loads((root/'default.project.json').read_text())['tree'], [])
code = 'local expected=game.HttpService:JSONDecode([====['+json.dumps(expected)+']====])\n'
code += '''local r={checked=0,mismatches={}}
for _,e in expected do
 local s=game for _,n in e.path do s=s and s:FindFirstChild(n)end
 if not s or not s:IsA('LuaSourceContainer')then table.insert(r.mismatches,{file=e.file,reason='missing'})
 else local source=s.Source:gsub('\\r\\n','\\n'):gsub('%s+$','')..'\\n'
 local h=0 for i=1,#source do h=(h*31+source:byte(i))%4294967296 end
 if h~=e.hash or #source~=e.bytes then table.insert(r.mismatches,{file=e.file,expected=e.hash,actual=h})end end
 r.checked+=1
end return r
'''
(root/'evidence/PP-SPHERE-010/check-sources.luau').write_text(code,encoding='utf-8')
print(f'{len(expected)} mapped sources')
