#!/bin/bash

FILE="$1"

if [ -z "$FILE" ]; then
  echo "Usage: $0 <postman_collection.json>"
  exit 1
fi

if [ ! -f "$FILE" ]; then
  echo "File tidak ditemukan: $FILE"
  exit 1
fi

echo "===================================="
echo " Postman Collection Endpoint Checker"
echo "===================================="
echo "File: $FILE"
echo

echo "[+] Total endpoints:"
jq '[.. | objects | select(has("request"))] | length' "$FILE"
echo

echo "[+] Total per HTTP method:"
jq -r '
.. | objects
| select(has("request"))
| .request.method
' "$FILE" | sort | uniq -c
echo

echo "[+] Duplicate berdasarkan METHOD + URL:"
jq -r '
.. | objects
| select(has("request"))
| [
    .request.method,
    (.request.url.raw // "")
  ] | @tsv
' "$FILE" | sort | uniq -cd
echo

echo "[+] Duplicate berdasarkan METHOD + URL + BODY:"
jq -r '
.. | objects
| select(has("request"))
| [
    .request.method,
    (.request.url.raw // ""),
    (
      if .request.body.raw then
        (.request.body.raw | fromjson? | tojson) // .request.body.raw
      elif .request.body then
        (.request.body | tostring)
      else
        ""
      end
    )
  ] | @tsv
' "$FILE" | sort | uniq -cd
echo

echo "[+] List semua endpoint:"
jq -r '
.. | objects
| select(has("request"))
| [
    (.name // "unnamed"),
    .request.method,
    (.request.url.raw // "")
  ] | @tsv
' "$FILE" > endpoint_list.tsv

echo "Saved: endpoint_list.tsv"

echo
echo "[+] Duplicate detail saved to duplicate_method_url.tsv"

jq -r '
.. | objects
| select(has("request"))
| [
    .request.method,
    (.request.url.raw // "")
  ] | @tsv
' "$FILE" | sort | uniq -cd > duplicate_method_url.tsv

echo "Done."
