#!/usr/bin/env bash
read -r -p "Nhap x1 y1: " x1 y1
read -r -p "Nhap x2 y2: " x2 y2
read -r -p "Nhap x3 y3: " x3 y3
for v in "$x1" "$y1" "$x2" "$y2" "$x3" "$y3"; do
  if ! [[ $v =~ ^-?[0-9]+([.][0-9]+)?$ ]]; then echo "Toa do khong hop le."; exit 1; fi
done
awk -v x1="$x1" -v y1="$y1" -v x2="$x2" -v y2="$y2" -v x3="$x3" -v y3="$y3" 'BEGIN {
  a=sqrt((x2-x1)^2+(y2-y1)^2); b=sqrt((x3-x2)^2+(y3-y2)^2); c=sqrt((x1-x3)^2+(y1-y3)^2);
  p=a+b+c; area=0.5*sqrt(((x1*y2+x2*y3+x3*y1)-(y1*x2+y2*x3+y3*x1))^2);
  printf "Chu vi: %.4f\nDien tich: %.4f\n", p, area
}'
