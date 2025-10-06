#!/bin/bash

# Kontrollime, et anti täpselt kaks parameetrit
if [ $# -ne 2 ]; then
  echo "Kasutusjuhend: $0 kasutajad.txt paroolid.txt"
  exit 1
fi

kasutajad_fail=$1
paroolid_fail=$2

# Kontrollime, et failid eksisteerivad ja on loetavad
if [ ! -f "$kasutajad_fail" ] || [ ! -r "$kasutajad_fail" ]; then
  echo "Viga: Kasutajate fail '$kasutajad_fail' ei ole olemas või pole loetav."
  exit 1
fi

if [ ! -f "$paroolid_fail" ] || [ ! -r "$paroolid_fail" ]; then
  echo "Viga: Paroolide fail '$paroolid_fail' ei ole olemas või pole loetav."
  exit 1
fi

# Kontrollime, et ridade arv mõlemas failis oleks sama
kasutajate_arv=$(wc -l < "$kasutajad_fail")
paroolide_arv=$(wc -l < "$paroolid_fail")

if [ "$kasutajate_arv" -ne "$paroolide_arv" ]; then
  echo "Viga: Kasutajate ja paroolide arv ei klapi!"
  echo "Kasutajaid: $kasutajate_arv, paroole: $paroolide_arv"
  exit 1
fi

echo "Lisame $kasutajate_arv kasutajat..."

# Loeme ridu ridade kaupa paralleelselt
paste "$kasutajad_fail" "$paroolid_fail" | while IFS="$(printf '\t')" read -r kasutaja parool; do
  if id "$kasutaja" &>/dev/null; then
    echo "Kasutaja '$kasutaja' on juba olemas – vahele jäetud."
    continue
  fi

  # Lisa kasutaja
  useradd -m -s /bin/bash "$kasutaja"
  if [ $? -eq 0 ]; then
    echo "$kasutaja:$parool" | chpasswd
    echo "Kasutaja '$kasutaja' lisatud koos parooliga."
  else
    echo "Viga kasutaja '$kasutaja' lisamisel."
  fi
done
