#!/usr/bin/env bash
# mieru-local-manager-v2
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Mieru Manager contributors
# Distributed without warranty. See LICENSE or https://www.gnu.org/licenses/gpl-3.0.html
# Справка доступна без sudo. Выполни bash mieru.sh --help
usage() {
cat <<'MIERU_HELP'
MIERU  |  Установка и управление сервером mita в Docker

Для Ubuntu и Debian. Нужны локальный Docker Engine, Git, Python 3,
доступ к GitHub и права sudo. Скрипт установит qrencode через apt,
если утилиты нет. Запускай из каталога скрипта вне /opt/mieru.

ЕСЛИ СЕРВЕР УЖЕ РАБОТАЕТ
  sudo bash ./mieru.sh menu-install
  sudo mieru

  Первая команда ставит только меню, без пересборки и перезапуска mita.
  Затем выбери пункт 11 для настройки адреса клиентов.

С ЧЕГО НАЧАТЬ
  Выбери одну команду в зависимости от того, что уже есть на сервере.

  sudo bash ./mieru.sh install     Первая установка на чистом сервере.
  sudo bash ./mieru.sh update      Обновление с сохранением пользователей,
                                   паролей, адреса, порта и тома с метриками.
  sudo bash ./mieru.sh reset       Чистая переустановка. Подтверди словом RESET.

  Для update и reset нужен существующий контейнер mita и каталог
  /opt/mieru от поддерживаемой установки. Не удаляй их вручную.
  Скрипт берёт последний стабильный релиз GitHub (поддерживается 3.x)
  и проверяет новый контейнер перед переключением.

  ВАЖНО. После успешного reset старые конфиги, пользователи и метрики
  удаляются. Пароль меняется. На устройствах нужно заменить профиль.
  Если нужна копия старых настроек, сохрани её заранее вне /opt/mieru.

АДРЕС, ПОРТ И ЛОГИН
  sudo bash ./mieru.sh install [адрес [порт [логин]]]
  sudo bash ./mieru.sh reset   [адрес [порт [логин]]]

  Квадратные скобки обозначают необязательные параметры. Пример
  с условным IP, который нужно заменить на публичный IPv4 своего VPS.

  sudo bash ./mieru.sh install 203.0.113.10 35443 ivan

  Без параметров install определяет внешний IPv4, reset берёт прежний адрес.
  Обе команды по умолчанию задают TCP 35443 и логин mieru. Если раньше
  был другой порт, укажи его явно вместе с IP. Допустимы порты 1025–65535.
  Docker публикует порт на всех интерфейсах. Скрипт не меняет UFW.
  Проверь доступность порта извне и правила у провайдера.

ПОСЛЕ УСТАНОВКИ
  sudo mieru                 Открыть меню управления.
  sudo mieru status          Проверить образ, IP, порт и статус RUNNING.
  sudo mieru link            Показать ссылку mierus:// для импорта в клиент.
  sudo mieru qr              Показать QR-код со ссылкой в терминале.
  sudo mieru users           Вывести логины без паролей.
  sudo mieru stats           Посмотреть статистику трафика по пользователям.
  sudo mieru restart         Перезапустить сервер и проверить статус.
  sudo mieru update          Обновить сервер с сохранением настроек.
  sudo mieru remove          Удалить сервер, конфиги, том и меню после REMOVE.
  sudo mieru --help          Показать эту инструкцию.

  Если команда mieru не найдена, используй sudo /usr/local/sbin/mieru.

АДРЕС КЛИЕНТОВ  |  пункт 11
  sudo mieru ip                      Показать адрес в профилях и порт.
  sudo mieru ip auto                 Один раз определить внешний IPv4.
  sudo mieru ip 203.0.113.10         Задать IPv4 вручную (пример).
  sudo mieru domain vpn.example.com  Задать домен без схемы и порта.
  Для install и reset тоже можно указать домен вместо IPv4.

  При автоопределении сверяй найденный адрес с адресом VPS у хостера.
  IP исходящих соединений может отличаться от адреса для подключения.
  Любая смена требует подтверждения. Выбор IPv4 заменяет сохранённый домен.
  Команда обновляет клиентские файлы и адрес в новых ссылках и QR-кодах.
  Она не меняет сеть VPS, DNS-записи, пароли и работающий контейнер.

  Для домена создай A-запись на публичный IPv4 сервера. После смены
  адреса в меню обнови профиль на каждом устройстве. Если клиент хранит
  домен, при следующей смене IP обнови только A-запись и дождись обновления
  DNS-кэша. При необходимости переподключись.

ОТДЕЛЬНЫЙ ПРОФИЛЬ ДЛЯ ТЕЛЕФОНА
  sudo mieru add phone       Создать пользователя со случайным паролем.
  sudo mieru qr phone        Отсканировать код в совместимом клиенте.
  sudo mieru link phone      Или скопировать ссылку для импорта.

  Чтобы отозвать доступ, выполни sudo mieru delete phone и введи DELETE.
  Последнего пользователя удалить нельзя. При изменении списка логинов
  скрипт перезапускает контейнер. Активные подключения прервутся.

ФАЙЛЫ В /opt/mieru
  server.json                Серверная конфигурация и все пароли.
  client.json                Профиль для клиента Mieru.
  clash-mieru.yaml           Конфигурация для совместимого клиента Mihomo.
  connection.txt             Ссылка для импорта.

  Клиентские файлы относятся к первому пользователю. Для остальных
  указывай логин после link или qr. Ссылки, QR-коды и конфиги содержат
  данные для доступа. Не публикуй их и не отправляй в общие чаты.
MIERU_HELP
}
case "${1:-}" in
    help|-h|--help) usage; exit 0 ;;
esac
set -eu
export PATH=/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C.UTF-8
unset DOCKER_HOST DOCKER_CONTEXT
umask 077
if [[ $EUID != 0 ]]; then echo "Запусти sudo bash $0 $*"; exit 1; fi
exec python3 -I -c "$(cat <<'PY'
import os,sys,json,subprocess as sp,shutil,tempfile,time,re,secrets,ipaddress,fcntl
from pathlib import Path
from urllib.parse import quote,urlencode
from urllib.request import urlopen
from contextlib import suppress
src=Path(sys.argv[1]).resolve()
root=Path("/opt/mieru")
tool=Path("/usr/local/sbin/mieru")
marker="# mieru-local-manager-v2"
def check(ok,msg):
    if not ok: raise RuntimeError(msg)
def run(*a,t=30,show=False,soft=False):
    p=sp.run(a,stdin=sp.DEVNULL,stdout=None if show else sp.PIPE,
        stderr=None if show else (sp.STDOUT if a[-2:]==("mita","status") else sp.PIPE),text=True,timeout=t)
    if p.returncode and not soft: raise RuntimeError((p.stderr or p.stdout or a[0]+" завершился с ошибкой").strip())
    return (p.stdout or "").strip()
def d(*a,**kw): return run("docker",*a,**kw)
def inspect(name):
    if name not in d("ps","-a","--format","{{.Names}}").splitlines(): return None
    return json.loads(d("container","inspect",name))[0]
def write(path,data,mode=0o600):
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as f:
        f.write(data if isinstance(data,bytes) else data.encode())
    os.chmod(f.name,mode)
    os.replace(f.name,path)
def dump(path,obj): write(path,json.dumps(obj,indent=2)+"\n")
def read(path): return json.loads(path.read_text())
def ask(word):
    check(input("Для подтверждения введи "+word+" > ").strip()==word,"Отменено")
def user(name):
    check(re.fullmatch(r"[a-zA-Z0-9._-]{1,64}",name),"Недопустимый логин")
    return dict(name=name,password=secrets.token_hex(24))
def endpoint(addr):
    ip=ipaddress.IPv4Address(addr)
    check(not ip.is_unspecified and not ip.is_multicast,"Проверь IPv4")
    return str(ip)
def domain(value):
    name=value.strip().lower().encode("idna").decode("ascii")
    if name.endswith("."): name=name[:-1]
    parts=name.split(".")
    check(len(name)<=253 and len(parts)>1 and re.search("[a-z]",parts[-1])
          and all(re.fullmatch("[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?",x) for x in parts),
          "Укажи домен без схемы, пути и порта, например vpn.example.com")
    return name
def address(value):
    return endpoint(value) if re.fullmatch("[0-9.]+",value) else domain(value)
def host(server):
    return server.get("domainName") or server["ipAddress"]
def getip():
    for url in ["https://api.ipify.org","https://ipv4.icanhazip.com"]:
        try: return endpoint(urlopen(url,timeout=5).read(64).decode().strip())
        except Exception: pass
    raise RuntimeError("Не удалось определить IPv4. Укажи адрес вручную.")
def latest():
    with urlopen("https://api.github.com/repos/enfein/mieru/releases/latest",timeout=15) as f:
        r=json.load(f)
    tag=r["tag_name"]
    check(not r.get("prerelease") and not r.get("draft") and re.fullmatch(r"v3\.\d+\.\d+",tag),"Проверь версию на GitHub")
    return tag
def profile(cfg,addr,u):
    b=cfg["portBindings"][0]
    server={"portBindings":[b]}
    server["ipAddress" if re.fullmatch("[0-9.]+",addr) else "domainName"]=addr
    return dict(profileName="mieru-vps",user=u,servers=[server],mtu=1400,
        multiplexing=dict(level="MULTIPLEXING_HIGH"),handshakeMode="HANDSHAKE_STANDARD")
def link(p):
    u=p["user"]; s=p["servers"][0]; b=s["portBindings"][0]
    return "mierus://"+quote(u["name"],safe="")+":"+quote(u["password"],safe="")+"@"+host(s)+"?"+urlencode(
        dict(profile=p["profileName"],port=b["port"],protocol="TCP",mtu=1400,multiplexing="MULTIPLEXING_HIGH",**{"handshake-mode":"HANDSHAKE_STANDARD"}))
def export(folder,cfg,ip):
    p=profile(cfg,ip,cfg["users"][0])
    dump(folder/"client.json",dict(profiles=[p],activeProfile=p["profileName"],rpcPort=8964,socks5Port=1080,loggingLevel="INFO"))
    write(folder/"connection.txt",link(p)+"\n")
    proxy=dict(name="mieru-vps",type="mieru",server=ip,port=cfg["portBindings"][0]["port"],transport="TCP",
        udp=True,username=p["user"]["name"],password=p["user"]["password"],multiplexing="MULTIPLEXING_HIGH")
    dump(folder/"clash-mieru.yaml",{"mixed-port":7890,"mode":"rule","proxies":[proxy],"rules":["MATCH,mieru-vps"]})
def ready(name):
    for i in range(10):
        try:
            out=d("exec",name,"mita","status",t=5,soft=True)
            if re.search(r"\bRUNNING\b",out):
                print(name,out,flush=True);return
        except sp.TimeoutExpired: pass
        time.sleep(1)
    d("logs","--tail","20",name,show=True,soft=True,t=6)
    raise RuntimeError("Нет RUNNING у "+name)
def check_tool():
    check(not tool.is_symlink() and (not tool.exists() or marker in tool.read_text(errors="ignore").splitlines()[:5]),"Команда mieru уже занята")
def current():
    c=inspect("mita")
    if not c:
        check(not root.exists() and not root.is_symlink(),"Остался каталог без контейнера. Проверь /opt/mieru")
        return None
    check(root.is_dir() and not root.is_symlink() and root.resolve()==root and root.stat().st_uid==0
        and not root.stat().st_mode & 0o022,"Проверь владельца и права /opt/mieru")
    labels=c["Config"].get("Labels") or {}
    managed=labels.get("local.mieru.owner")=="v2"
    allowed={"server.json","connection.txt","client.json","clash-mieru.yaml"}
    if managed:
        allowed.add("state.json")
    else:
        check(labels.get("com.docker.compose.project.working_dir")==str(root) and
              labels.get("com.docker.compose.service")=="mita" and
              labels.get("com.docker.compose.project")=="mieru","Чужой проект Compose")
        allowed.update(["src","compose.yaml"])
    check(all(f.name in allowed and not f.is_symlink() and (f.is_file() or f.name=="src") for f in root.iterdir()),"В /opt/mieru есть посторонние файлы. Очистка отменена")
    mounts={m["Destination"]:m for m in c["Mounts"]}
    m=mounts["/etc/mita/server.json"]; v=mounts["/var/lib/mita"]
    check(m["Source"]==str(root/"server.json") and v["Type"]=="volume","Чужие точки монтирования")
    vol=v["Name"]
    check(bool(re.fullmatch("mieru_data_[0-9a-f]{12}",vol)) if managed else vol=="mieru_mita_data","Неизвестный том")
    check(d("ps","-aq","--no-trunc","--filter","volume="+vol)==c["Id"],"Том используется другими контейнерами")
    img=c["Config"]["Image"]
    check(re.fullmatch(r"local/mita:[0-9.]+(?:-[a-f0-9]+)?",img),"Неизвестный образ")
    cfg=read(root/"server.json")
    check(len(cfg["portBindings"])==1 and cfg["portBindings"][0]["protocol"]=="TCP","Нестандартный конфиг")
    ip=read(root/"state.json")["ip"] if managed else host(read(root/"client.json")["profiles"][0]["servers"][0])
    return dict(id=c["Id"],img=img,vol=vol,cfg=cfg,ip=address(ip),managed=managed,running=c["State"]["Running"],imageid=c["Image"])
def clean(old,folder,keep=False):
    d("rm",old["id"])
    if not keep: d("volume","rm",old["vol"])
    if not old["managed"] and "mieru_default" in d("network","ls","--format","{{.Name}}").splitlines():
        net=json.loads(d("network","inspect","mieru_default"))[0]
        if not net["Containers"] and (net.get("Labels") or {}).get("com.docker.compose.project")=="mieru":
            d("network","rm",net["Id"],soft=True)
    if not d("ps","-aq","--filter","ancestor="+old["img"]) and d("image","inspect","-f","{{.Id}}",old["img"],soft=True)==old["imageid"]:
        d("image","rm",old["img"],soft=True)
    shutil.rmtree(folder)
def launch(name,image,folder,vol=None,port=None):
    args=["run","-d","--name",name,"--label","local.mieru.owner=v2","-e","MITA_CONFIG_JSON_FILE=/etc/mita/server.json",
          "-e","MITA_LOG_NO_TIMESTAMP=1","-v",str(folder/"server.json")+":/etc/mita/server.json:ro"]
    if vol: args+=["-v",vol+":/var/lib/mita","--restart","unless-stopped","-p",str(port)+":"+str(port)+"/tcp"]
    else: args+=["--network","none","--tmpfs","/var/lib/mita"]
    d(*args,image,t=60)
    ready(name)
def deploy(action,old,args):
    check_tool()
    check((action=="install")== (old is None),"Для первой установки используй install, для пересборки reset или update")
    keep=action=="update"
    if keep: cfg=old["cfg"];ip=old["ip"]
    else:
        ip=address(args[0]) if args else (old["ip"] if old else getip())
        port=int(args[1]) if len(args)>1 else 35443
        check(1025<=port<=65535,"Недопустимый порт")
        cfg=dict(portBindings=[dict(port=port,protocol="TCP")],users=[user(args[2] if len(args)>2 else "mieru")],loggingLevel="INFO")
    port=cfg["portBindings"][0]["port"]
    tag=latest()
    print("GitHub",tag,"Адрес",ip,"TCP",port,"Порт публикуется на всех интерфейсах.",flush=True)
    if action=="reset":
        print("После успешного запуска удалю старые конфиги, пользователей, исходники и том",old["vol"])
        ask("RESET")
    if not shutil.which("qrencode"):
        run("apt-get","update",show=True,t=240)
        run("apt-get","install","-y","--no-install-recommends","qrencode",show=True,t=180)
    token=secrets.token_hex(6)
    image="local/mita:"+tag[1:]+"-"+token
    vol=old["vol"] if keep else "mieru_data_"+token
    trial="mita-check-"+token
    backup=root.with_name(".mieru-old-"+token)
    code=src.read_bytes()
    with tempfile.TemporaryDirectory(prefix=".mieru-build-",dir="/opt") as tmp:
        base=Path(tmp); stage=base/"new";stage.mkdir()
        dump(stage/"server.json",cfg);dump(stage/"state.json",dict(ip=ip,version=tag))
        export(stage,cfg,ip)
        run("git","clone","--depth","1","--branch",tag,"https://github.com/enfein/mieru.git",str(base/"src"),show=True,t=240)
        d("build","-t",image,"-f",str(base/"src/deployments/docker/mita/Dockerfile"),str(base/"src"),show=True,t=1800)
        try:
            try: launch(trial,image,stage)
            finally: d("rm","-fv",trial,soft=True)
            moved=False;swapped=False;renamed=False
            try:
                if old:
                    d("stop",old["id"],t=60)
                    d("rename",old["id"],"mita-old-"+token);renamed=True
                    root.rename(backup);moved=True
                stage.rename(root);swapped=True
                launch("mita",image,root,vol,port)
                tool.parent.mkdir(exist_ok=True,parents=True)
                write(tool,code,0o755)
            except BaseException:
                print("Ошибка запуска, пробую откатить изменения. Резервный путь",backup)
                if swapped:
                    if d("container","inspect","-f","{{.Config.Image}}","mita",soft=True)==image:
                        d("rm","-f","mita")
                    root.rename(stage)
                if moved: backup.rename(root)
                if old:
                    if renamed: d("rename",old["id"],"mita")
                    if old["running"]: d("start",old["id"],t=60)
                raise
        except BaseException:
            if not keep: d("volume","rm",vol,soft=True)
            d("image","rm",image,soft=True)
            raise
        if old:
            try: clean(old,backup,keep)
            except Exception:
                print("Новый сервер работает. Проверь остатки старой установки",backup)
                raise
    print("Готово.",tag,"Меню — sudo /usr/local/sbin/mieru")
    print("Ссылка — sudo mieru link    QR — sudo mieru qr")
def change_address(old,cmd,a):
    print("Адрес в профилях",old["ip"]," TCP",old["cfg"]["portBindings"][0]["port"])
    if cmd=="address":
        print("1  Определить внешний IPv4 автоматически")
        print("2  Ввести IPv4 вручную")
        print("3  Использовать домен")
        n=input("Выбор (0 — выход) > ").strip()
        if n in ("","0"): return
        check(n in ("1","2","3"),"Нет такого пункта")
        cmd="domain" if n=="3" else "ip"
        a=["auto" if n=="1" else input("Домен > " if n=="3" else "IPv4 > ").strip()]
    if cmd=="ip" and not a: return
    check(len(a)==1,"Укажи один адрес")
    if cmd=="domain":
        new=domain(a[0])
        print("Проверь A-запись у DNS-провайдера. Скрипт её не меняет.")
    elif a[0]=="auto":
        new=getip()
        print("Это IP исходящих соединений. Сверь его с адресом VPS у хостера.")
    else: new=endpoint(a[0])
    if new==old["ip"]:
        print("Адрес уже задан.")
        return
    print("Новый адрес для всех пользователей",new)
    if input("Обновить клиентские файлы? [д/Н] > ").strip().lower() not in ("д","да","y","yes"):
        print("Отменено.")
        return
    files=["client.json","connection.txt","clash-mieru.yaml"]
    with tempfile.TemporaryDirectory(dir=root.parent,prefix=".mieru-address-") as tmp:
        stage=Path(tmp)
        export(stage,old["cfg"],new)
        if old["managed"]:
            state=read(root/"state.json")
            state["ip"]=new
            dump(stage/"state.json",state)
            files.append("state.json")
        previous={}
        try:
            for name in files:
                dest=root/name
                previous[dest]=dest.read_bytes() if dest.exists() else None
                os.replace(stage/name,dest)
        except BaseException:
            for dest,data in previous.items():
                if data is None:
                    with suppress(FileNotFoundError):dest.unlink()
                else: write(dest,data)
            raise
    print("Адрес сохранён. Обнови профили устройств через sudo mieru link или sudo mieru qr.")
def main(args):
    opts=["status","link","qr","users","add","delete","stats","restart","update","remove","address"]
    if not args:
        print("MIERU   /   управление сервером")
        for i,line in enumerate(["Статус","Ссылка","QR","Пользователи","Добавить","Удалить пользователя","Статистика","Перезапуск","Обновление","Удалить сервер","Адрес клиентов — IPv4 или домен"],1):
            print(i,line)
        n=int(input("Выбор (0 — выход) > "))
        if n==0:return
        check(1<=n<=len(opts),"Нет такого пункта")
        args=[opts[n-1]]
    cmd,*a=args
    check(cmd in opts+["install","reset","ip","domain","menu-install"],"См. --help")
    lock=open("/run/mieru-local.lock","a")
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    old=current()
    if cmd in ["install","reset","update"]:
        check(len(a)<=(0 if cmd=="update" else 3),"Лишние параметры")
        return deploy(cmd,old,a)
    check(old,"Нет установки. Запусти install")
    if cmd=="menu-install":
        check_tool()
        tool.parent.mkdir(exist_ok=True,parents=True)
        write(tool,src.read_bytes(),0o755)
        print("Меню установлено. Выполни sudo mieru и выбери пункт 11.")
        return
    if cmd in ["address","ip","domain"]: return change_address(old,cmd,a)
    cfg=old["cfg"]; users=cfg["users"]
    if cmd=="status":
        print(old["img"],old["ip"],cfg["portBindings"])
        ready("mita")
    elif cmd=="restart": d("restart","mita",t=60);ready("mita")
    elif cmd=="stats": d("exec","mita","mita","get","users",show=True,t=10)
    elif cmd=="users": print(*(u["name"] for u in users),sep="\n")
    elif cmd=="remove":
        check_tool()
        print("Удаление /opt/mieru, контейнера mita, тома",old["vol"],"и меню")
        ask("REMOVE")
        d("stop",old["id"],t=60);clean(old,root)
        if tool.exists():tool.unlink()
        print("Mieru удалён")
    else:
        if len(users)>1: print("Логины:",", ".join(u["name"] for u in users))
        name=a[0] if a else (users[0]["name"] if len(users)==1 and cmd in ["qr","link"] else input("Логин > ").strip())
        u=next((x for x in users if x["name"]==name),None)
        if cmd in ["link","qr"]:
            check(u,"Нет такого пользователя")
            url=link(profile(cfg,old["ip"],u))
            if cmd=="link":print(url)
            else:sp.run(["qrencode","-t","ANSIUTF8"],input=url,text=True,check=True)
            return
        if cmd=="add":
            check(not u,"Логин занят");users.append(user(name))
        else:
            check(u and len(users)>1,"Нет такого пользователя или он последний")
            ask("DELETE");users.remove(u)
        path=root/"server.json";before=path.read_bytes()
        try:
            dump(path,cfg)
            d("restart","mita",t=60);ready("mita")
            export(root,cfg,old["ip"])
        except BaseException:
            write(path,before);d("restart","mita",t=60);export(root,json.loads(before),old["ip"])
            raise
        print("Готово. Для ссылки — sudo mieru link ЛОГИН")
try: main(sys.argv[2:])
except (Exception,KeyboardInterrupt) as e:
    print("Ошибка:",str(e) or type(e).__name__,file=sys.stderr)
    sys.exit(1)
PY
)" "$0" "$@"
