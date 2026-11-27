#!/bin/bash
# Dipanggil lewat `repo forall` oleh sync.sh. Repo LineageOS cm-14.1 masih menerima backport
# keamanan sampai 2024, padahal fork framework jedld berhenti di awal 2019. Kombinasi keduanya
# tidak bisa dikompilasi (contoh: IMms userId di frameworks/opt/telephony). Jadi setiap repo
# LineageOS dipin ke commit terakhir sebelum PIN_DATE.
PIN_DATE=${PIN_DATE:-2019-03-01}
case "$REPO_PROJECT" in LineageOS/*) ;; *) exit 0 ;; esac
case "$REPO_RREV" in refs/heads/*|cm-*|lineage-*) ;; *) exit 0 ;; esac   # revisi SHA/tag dibiarkan
BR=${REPO_RREV#refs/heads/}
pick() { git rev-list -1 --before="$PIN_DATE" FETCH_HEAD 2>/dev/null; }
# Kalau commit terbaru sudah lebih tua dari PIN_DATE, tidak perlu apa-apa.
[ -z "$(git rev-list -1 --since="$PIN_DATE" HEAD 2>/dev/null)" ] && exit 0
for since in 2018-06-01 2016-01-01; do
  git fetch -q --shallow-since="$since" "$REPO_REMOTE" "$BR" 2>/dev/null || continue
  C=$(pick); [ -n "$C" ] && break
done
if [ -z "${C:-}" ]; then
  git fetch -q --unshallow "$REPO_REMOTE" "$BR" 2>/dev/null; C=$(pick)
fi
# Tidak ketemu commit sebelum PIN_DATE (mis. branch ditulis ulang): biarkan di HEAD.
[ -n "${C:-}" ] || { echo "[pin] LEWAT $REPO_PROJECT (tetap di HEAD)"; exit 0; }
# Branch yang ditulis ulang (rebase ke upstream baru, mis. openssh/nano Juni-Juli 2019) membuat
# commit "sebelum PIN_DATE" berupa commit upstream murni tanpa file build Android. Lewati repo itu.
if ! git cat-file -e "$C:Android.mk" 2>/dev/null && ! git cat-file -e "$C:Android.bp" 2>/dev/null \
   && { git cat-file -e "HEAD:Android.mk" 2>/dev/null || git cat-file -e "HEAD:Android.bp" 2>/dev/null; }; then
  echo "[pin] LEWAT $REPO_PROJECT (branch ditulis ulang, tetap di HEAD)"; exit 0
fi
git checkout -q --detach "$C" && echo "[pin] $REPO_PROJECT -> $(git log -1 --format='%h %cd' --date=short)"
