#!/usr/bin/env python3
"""Pack/unpack boot.img Samsung Spreadtrum (format degas-mkbootimg: header Android v0
dengan dt_size + signature_size, dipakai SM-T285). Pengganti biner i386 lama.

  sprdboot.py info   boot.img
  sprdboot.py unpack boot.img outdir/
  sprdboot.py pack   outdir/ new-boot.img [--kernel zImage] [--dt dt.img] [--ramdisk r.gz]
  sprdboot.py create new-boot.img zImage ramdisk.gz dt.img [seandroid.img]
     (sama dengan: degas-mkbootimg --base 0 --pagesize 2048 --cmdline console=ttyS1,115200n8)
"""
import hashlib, json, os, struct, sys

MAGIC = b"ANDROID!"
# Layout bootimg.h jedld/degas-mkbootimg. Catatan: "signature_size" (=256) jatuh di slot
# tags_addr header Android standar, jadi hasilnya identik dengan boot.img stock (tags 0x100).
HDR = struct.Struct("<8s10I I 12s 512s 8I")
FIELDS = ["kernel_size", "kernel_addr", "ramdisk_size", "ramdisk_addr", "second_size",
          "second_addr", "signature_size", "page_size", "dt_size", "unused", "tags_addr"]

def pages(n, ps): return (n + ps - 1) // ps * ps

def parse(data):
    v = HDR.unpack_from(data, 0)
    if v[0] != MAGIC: sys.exit("bukan boot.img Android (magic salah)")
    h = dict(zip(FIELDS, v[1:12]))
    h["name"] = v[12].rstrip(b"\0").decode(errors="replace")
    h["cmdline"] = v[13].rstrip(b"\0").decode(errors="replace")
    ps = h["page_size"]; off = ps; parts = {}
    for k in ("kernel", "ramdisk", "second", "dt"):
        n = h[k + "_size"]; parts[k] = data[off:off + n]; off += pages(n, ps)
    parts["tail"] = data[off:]  # signature SEANDROIDENFORCE + padding
    return h, parts

def build(h, parts):
    ps = h["page_size"]
    for k in ("kernel", "ramdisk", "second", "dt"): h[k + "_size"] = len(parts[k])
    sha = hashlib.sha1()
    for k in ("kernel", "ramdisk", "second"):
        sha.update(parts[k]); sha.update(struct.pack("<I", h[k + "_size"]))
    if h["dt_size"]:
        sha.update(parts["dt"]); sha.update(struct.pack("<I", h["dt_size"]))
    ident = struct.unpack("<5I", sha.digest()) + (0, 0, 0)
    hdr = HDR.pack(MAGIC, *[h[f] for f in FIELDS], h["name"].encode(), h["cmdline"].encode(), *ident)
    out = hdr.ljust(ps, b"\0")
    for k in ("kernel", "ramdisk", "second", "dt"):
        out += parts[k].ljust(pages(len(parts[k]), ps), b"\0")
    return out + parts["tail"]

def main(a):
    if len(a) < 2: sys.exit(__doc__)
    cmd = a[0]
    if cmd == "info":
        h, p = parse(open(a[1], "rb").read())
        h["tail_bytes"] = len(p["tail"]); h["seandroid"] = b"SEANDROIDENFORCE" in p["tail"]
        print(json.dumps(h, indent=2))
    elif cmd == "unpack":
        h, p = parse(open(a[1], "rb").read()); os.makedirs(a[2], exist_ok=True)
        for k, v in p.items(): open(os.path.join(a[2], k), "wb").write(v)
        json.dump(h, open(os.path.join(a[2], "header.json"), "w"), indent=2)
        print("ok:", a[2])
    elif cmd == "pack":
        d, outp, opts = a[1], a[2], a[3:]
        h = json.load(open(os.path.join(d, "header.json")))
        p = {k: open(os.path.join(d, k), "rb").read() for k in ("kernel", "ramdisk", "second", "dt", "tail")}
        for i in range(0, len(opts), 2):
            p[opts[i].lstrip("-")] = open(opts[i + 1], "rb").read()
        img = build(h, p); open(outp, "wb").write(img)
        print("ok:", outp, len(img), "bytes")
    elif cmd == "create":
        outp, kern, rd, dt = a[1:5]
        h = {"kernel_addr": 0x8000, "ramdisk_addr": 0x1000000, "second_addr": 0xF00000,
             "signature_size": 256, "page_size": 2048, "unused": 0, "tags_addr": 0,
             "name": "", "cmdline": "console=ttyS1,115200n8"}
        p = {"kernel": open(kern, "rb").read(), "ramdisk": open(rd, "rb").read(), "second": b"",
             "dt": open(dt, "rb").read(), "tail": open(a[5], "rb").read() if len(a) > 5 else b""}
        img = build(h, p); open(outp, "wb").write(img)
        print("ok:", outp, len(img), "bytes")
    else: sys.exit(__doc__)

if __name__ == "__main__": main(sys.argv[1:])
