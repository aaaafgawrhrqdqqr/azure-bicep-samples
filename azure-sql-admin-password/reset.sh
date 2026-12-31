#!/usr/bin/env bash
# CLIで管理者パスワードを変え、古い・新しいパスワードでつながるかを数秒おきに確かめる
export MSYS_NO_PATHCONV=1
RG=rg-sqlpw-demo; SV=${SV:-sqlpw-demo-1231}; ADMIN=sqladminuser; PWDIR=${PWDIR:?}
python -c "import secrets,string;a=string.ascii_letters+string.digits;print(''.join(secrets.choice(a) for _ in range(20))+'bB2#')" > "$PWDIR/pw2"
echo "$(date +%T) update start"
az sql server update -g $RG -n $SV -p "$(cat "$PWDIR/pw2")" -o none && echo "$(date +%T) update done"
for i in 1 2 3 4 5 6; do
  echo -n "old: "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw1" | cut -c1-90
  echo -n "new: "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw2" | cut -c1-90
  sleep 5
done
