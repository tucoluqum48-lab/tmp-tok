#!/bin/sh
echo "--- sw_vers"
sw_vers
python3 - <<'PY'
import struct, os
def text_fo_of(p):
    b=open(p,'rb').read()
    magic,cputype,cpusub,ft,ncmds,sizeofcmds,flags,res=struct.unpack_from('<IIIIIIII', b, 0)
    off=32; tfo=None
    for i in range(ncmds):
        cmd,cmdsize=struct.unpack_from('<II', b, off)
        if cmd==0x19:
            segname=b[off+8:off+24].split(b'\0')[0].decode(errors='ignore')
            vmaddr,vmsize,fileoff,filesize=struct.unpack_from('<QQQQ', b, off+24)
            if segname=='__TEXT': tfo=fileoff
        off+=cmdsize
    return b, tfo
for f in ['CoreFP_arm64e.bin','fairplayd_arm64e.bin','storedownloadd_arm64e','AMPLibraryAgent_arm64e']:
    p='/tmp/vm_slices/'+f
    if not os.path.exists(p): print('missing', f); continue
    b,tfo=text_fo_of(p)
    print('%s size=%d text_fo=%s' % (f, len(b), hex(tfo) if tfo is not None else None))
b,tfo=text_fo_of('/tmp/vm_slices/CoreFP_arm64e.bin')
w=struct.unpack_from('<I', b, tfo+0xc88760)[0]
print('CoreFP word at text_fo+0xc88760 = %#x (15.8.3 expects 0x1a9f17e8)' % w)
PY
