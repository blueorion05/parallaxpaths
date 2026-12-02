"""Generate read-only Studio source checksum expectations from the Rojo mapping.

Run output with execute_luau in Edit. This checks source, never replaces geometry.
"""
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
mapping=json.loads((root/'default.project.json').read_text())['tree']
expected=[]
def walk(node,path):
    if not isinstance(node,dict):return
    if '$path' in node and str(node['$path']).startswith('src/'):
        source=(root/node['$path']).read_text(encoding='utf-8').replace('\r\n','\n').rstrip()+'\n'
        h=0
        for b in source.encode():h=(h*31+b)%2**32
        expected.append(dict(path=path,file=node['$path'],hash=h,bytes=len(source.encode())))
    for key,value in node.items():
        if not key.startswith('$'):walk(value,path+[key])
walk(mapping,[])
code='''local expected=game.HttpService:JSONDecode([==[EXPECTED_DATA]==])
local result={checked=0,mismatches={}}
for _,e in expected do
    local s=game for _,name in e.path do s=s and s:FindFirstChild(name)end
    if not s or not s:IsA('LuaSourceContainer')then table.insert(result.mismatches,{file=e.file,reason='missing'})
    else
        local source=s.Source:gsub('\\r\\n','\\n'):gsub('%s+$','')..'\\n'
        local h=0 for i=1,#source do h=(h*31+source:byte(i))%4294967296 end
        if h~=e.hash or #source~=e.bytes then table.insert(result.mismatches,{file=e.file,path=s:GetFullName(),expected=e.hash,actual=h})end
    end
    result.checked+=1
end
return result
'''.replace('EXPECTED_DATA',json.dumps(expected,separators=(',',':')))
out=root/'evidence'/'PP-SPHERE-003'/'check-sources.luau'
out.write_text(code,encoding='utf-8')
print('Prepared',len(expected),'source comparisons')
