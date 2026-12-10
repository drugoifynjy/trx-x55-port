import os,struct,select,time,glob
FMT='llHHi'; ESZ=struct.calcsize(FMT)
def find_dev(name):
    for d in glob.glob('/sys/class/input/event*/device/name'):
        try:
            if open(d).read().strip()==name:
                return '/dev/input/'+d.split('/')[4]
        except:
            pass
    return None
dev=find_dev('gpio-keys-control') or find_dev('Xbox 360 Controller')
if not dev:
    raise SystemExit(0)
fd=os.open(dev, os.O_RDONLY|os.O_NONBLOCK)
start=sel=False
t0=None
while True:
    r,_,_=select.select([fd],[],[],0.2)
    if r:
        try:
            data=os.read(fd, ESZ*64)
        except BlockingIOError:
            data=b''
        off=0
        while off+ESZ <= len(data):
            sec,usec,typ,code,val=struct.unpack_from(FMT,data,off)
            if typ==1 and val!=2:
                if code==315: start=(val==1)
                if code==314: sel=(val==1)
            off+=ESZ
    if start and sel:
        if t0 is None: t0=time.time()
        elif time.time()-t0 >= 0.5:
            os.system('killall TRX 2>/dev/null')
            os.system('killall -9 TRX 2>/dev/null')
            break
    else:
        t0=None
