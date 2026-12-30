# SPDX-License-Identifier: GPL-3.0-only
"""Exercise the CLI in a temporary directory, with Docker and network calls mocked."""
import os,sys,pathlib,tempfile,shutil
from pathlib import Path
src=Path("mieru.sh")
code=src.read_text().split("<<'PY'\n")[1].split("\nPY\n")[0]
compile(code,"m","exec")
sys.argv.append(str(src))
with tempfile.TemporaryDirectory() as t:
 p=Path(t)
 exec(code.split("try: main(sys.argv")[0].replace('"/opt"',repr(t)).replace('"/run/mieru-local.lock"',repr(t+'/lock')).replace('st_uid==0','st_uid==os.getuid()'))
 root=p/"mieru";tool=p/"tool";latest=lambda:'v3.41.0';ask=lambda _:None
 run=lambda *a,**kw:None
 containers={};fail=False
 def d(*a,**kw):
    if a[0]=='run':
        n=a[3];vol=next((x.split(':')[0] for x in a if x.endswith(':/var/lib/mita')),'trial')
        containers[n]=dict(Id=n+vol,Config=dict(Labels={'local.mieru.owner':'v2'},Image=a[-1]),Mounts=[dict(Destination='/etc/mita/server.json',Source=str(root/'server.json')),dict(Destination='/var/lib/mita',Type='volume',Name=vol)],Image='sha',State=dict(Running=True))
    elif a[0]=='exec':
        if fail and a[1]=='mita': raise RuntimeError('test rollback')
        return 'status "RUNNING"'
    elif a[0]=='ps':
        if a[-1].startswith('volume='):return containers['mita']['Id']
        return '\n'.join(containers)
    elif a[0]=='container':
        if a[2]=='-f':return containers['mita']['Config']['Image']
        return json.dumps([containers[a[-1]]])
    elif a[0]=='rename': containers[a[-1]]=containers.pop(next(n for n,v in containers.items() if v['Id']==a[1]))
    elif a[0]=='rm':
        if len(a)==3:containers.pop(a[-1])
        else:containers.pop(next(n for n,v in containers.items() if v['Id']==a[1]))
    return ''
 main(['install','198.51.100.55'])
 old=current();oldpass=old['cfg']['users'][0]['password']
 assert 'port=35443' in (root/'connection.txt').read_text()
 c=containers['mita'];c['Config']=dict(Image='local/mita:3.34.0',Labels={'com.docker.compose.project.working_dir':str(root),'com.docker.compose.service':'mita','com.docker.compose.project':'mieru'})
 c['Mounts'][1]['Name']='mieru_mita_data'
 (root/'state.json').unlink();(root/'src').mkdir()
 from unittest.mock import patch
 def choose(cmd,*answers):
    with patch('builtins.input',side_effect=answers):main(cmd)
 def verify_address():
    before=(root/'server.json').read_bytes()
    main(['menu-install']);assert tool.read_bytes()==src.read_bytes()
    choose([],'11','3','Vpn.Test.Example.','д')
    assert current()['ip']=='vpn.test.example'
    srv=read(root/'client.json')['profiles'][0]['servers'][0]
    assert srv['domainName']=='vpn.test.example' and 'ipAddress' not in srv
    assert '@vpn.test.example?' in (root/'connection.txt').read_text()
    assert read(root/'clash-mieru.yaml')['proxies'][0]['server']=='vpn.test.example'
    choose(['ip','198.51.100.47'],'n')
    assert current()['ip']=='vpn.test.example'
    with patch.dict(globals(),getip=lambda:'198.51.100.42'):
        choose([],'11','1','да')
    assert current()['ip']=='198.51.100.42'
    choose([],'11','2','198.51.100.43','y')
    assert read(root/'client.json')['profiles'][0]['servers'][0]['ipAddress']=='198.51.100.43'
    for bad in ['https://test.net','abc:345','not a domain','5.2.3.4','bad..name']:
        try:domain(bad)
        except (ValueError,RuntimeError,UnicodeError):pass
        else:raise AssertionError(bad)
    choose(['domain','vpn.example.org'],'y')
    assert (root/'server.json').read_bytes()==before
    assert current()['ip']=='vpn.example.org'
 verify_address()
 fail=True
 try:main(['reset'])
 except RuntimeError as err:assert str(err)=='test rollback'
 else:raise AssertionError
 assert current()['cfg']==old['cfg']
 fail=False;main(['reset'])
 assert current()['cfg']['users'][0]['password']!=oldpass
 main(['add','buddy']);verify_address();old=current();main(['update']);assert current()['ip']=='vpn.example.org';assert current()['cfg']==old['cfg'] and current()['vol']==old['vol']
 main(['delete','buddy'])
 (root/'extra').touch()
 try:main(['remove'])
 except RuntimeError:pass
 else:raise AssertionError
 (root/'extra').unlink();main(['remove']);assert not containers and not root.exists()
 print('OK')
