# Lời giải đề cương Linux

> Môi trường chính: Ubuntu chạy bằng Terminal. Các thao tác quản trị, phân vùng, mạng và dịch vụ nên thực hiện trong máy ảo có snapshot.

## Phần I — Quản trị hệ thống

### 1. Thư mục trong home của root
```bash
sudo mkdir -p /root/baitap
```

### 2. Xem và đếm tài khoản trong /etc/passwd
```bash
cat /etc/passwd
awk -F: '$3 < 1000 {n++} END {print n+0}' /etc/passwd
awk -F: '$3 == 100 {print}' /etc/passwd
```

### 3. Lọc user UID=100, GID=100 vào dsuser
```bash
sudo awk -F: '$3 == 100 && $4 == 100' /etc/passwd | sudo tee /root/baitap/dsuser
```

### 4. Xem và đếm nhóm hệ thống
```bash
cat /etc/group
awk -F: '$3 < 1000 {n++} END {print n+0}' /etc/group
```

### 5–6. Tạo nhóm và user
```bash
sudo groupadd hocvien
sudo groupadd admin
sudo groupadd user
sudo useradd -m -g hocvien hv1
sudo useradd -m -g hocvien hv2
sudo useradd -m -g hocvien hv3
sudo useradd -m -g user user1
sudo useradd -m -g user user2
sudo passwd hv1
```
Dùng `sudo passwd <username>` để đặt mật khẩu cho từng tài khoản. Chỉ dùng mật khẩu đơn giản trong máy lab.

### 7. Xóa hv3
```bash
sudo userdel -r hv3
```

### 8. Phân quyền file
```bash
sudo chmod 640 /root/baitap/dsuser
```

### 9 và 19. Umask
```bash
umask 027
touch test_file
mkdir test_dir
stat -c '%a %n' test_file test_dir
```
File mới thường có quyền 640, thư mục 750.

### 10. Kiểm tra quyền đọc
```bash
sudo -iu user1
cat /root/baitap/dsuser
```
Có thể nhận Permission denied do user1 không được đi xuyên thư mục /root.

### 11. Kiểm tra mount /home
```bash
findmnt /home
findmnt -T /home
lsblk -f
df -hT /home
```
Không tự phân vùng/format ổ đĩa đang dùng.

### 12–13. Tạo nhóm, user và mô tả
```bash
sudo groupadd hocvien
sudo groupadd admin
for u in hv1 hv2 hv3; do sudo useradd -m -g hocvien "$u"; done
for u in admin1 admin2; do sudo useradd -m -g admin "$u"; done
sudo usermod -c "Nguoi dung quan tri he thong" admin1
sudo usermod -c "Nguoi dung quan tri he thong" admin2
```

### 14–18. Quota
```bash
sudo apt update
sudo apt install quota
```
Bật tùy chọn `usrquota` cho filesystem chứa /home trong /etc/fstab, remount rồi cấu hình:
```bash
sudo mount -o remount /home
sudo quotacheck -cum /home
sudo quotaon /home
sudo edquota -u hv1
sudo edquota -u hv2
sudo edquota -u hv3
sudo edquota -u admin1
sudo edquota -u admin2
sudo edquota -t
quota -u hv1
sudo repquota -a
```
Đặt soft/hard limit theo yêu cầu đề. Đơn vị quota phụ thuộc filesystem/cấu hình. Quota không tự xóa dữ liệu; nó giới hạn việc ghi thêm sau grace period.

### 20 và 40. Theo dõi tiến trình/tài nguyên
```bash
who
w
top
ps -u "$USER" -o pid,comm,%cpu,%mem
sudo apt install acct
sudo accton on
sa
```

### 21. Phân vùng /
Thực hiện trong máy ảo mới bằng trình cài Ubuntu. Ubuntu hiện đại thường dùng EFI (nếu UEFI), /, swapfile và /home; /usr thường nằm chung /. Không chạy lệnh format trên máy thật.

### 22. Bảng định tuyến
```bash
ip route
ip route | sudo tee /root/routing
```

### 23. Kiểm tra ping
```bash
command -v ping
ping -c 4 172.29.8.2
ping -c 4 172.29.8.10
```

### 24–25. Thêm/xóa route
```bash
ip route
sudo ip route del default
sudo ip route add default via 192.168.10.1
sudo ip route add 192.168.10.0/24 dev enp0s3
```
Thay gateway/interface bằng thông tin thật lấy từ `ip -br addr` và `ip route`. Có thể mất kết nối SSH.

### 26. Đổi hostname
```bash
hostname
sudo hostnamectl set-hostname ubuntu-lab
```
Có thể cần cập nhật /etc/hosts.

### 27–28. Cấu hình IP tĩnh
Xem interface bằng `ip -br addr`. Ubuntu dùng Netplan trong /etc/netplan/*.yaml. Ví dụ:
```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [192.168.10.XX/24]
      routes:
        - to: default
          via: 192.168.10.1
      nameservers:
        addresses: [1.1.1.1, 8.8.8.8]
```
Áp dụng từ console:
```bash
sudo netplan try
sudo netplan apply
```

### 29. SSH server
```bash
systemctl status ssh
sudo apt update
sudo apt install openssh-server
sudo systemctl enable --now ssh
```

### 30. DHCP server
Trong mạng lab riêng:
```bash
sudo apt install isc-dhcp-server
```
Ví dụ /etc/dhcp/dhcpd.conf:
```conf
subnet 192.168.10.0 netmask 255.255.255.0 {
  range 192.168.10.100 192.168.10.150;
  option routers 192.168.10.1;
  option domain-name-servers 1.1.1.1, 8.8.8.8;
}
```
Chọn interface trong /etc/default/isc-dhcp-server, kiểm tra bằng `sudo dhcpd -t -cf /etc/dhcp/dhcpd.conf`, sau đó restart dịch vụ. Không bật DHCP trên mạng trường/công ty nếu chưa được phép.

### 31–32. NFS và rpcbind
```bash
dpkg -l | grep -E 'nfs-kernel-server|nfs-common|rpcbind'
sudo apt install nfs-kernel-server nfs-common rpcbind
systemctl status nfs-server
systemctl status rpcbind
```

### 33–34. Export và mount NFS
Thêm đường dẫn/host phù hợp vào /etc/exports, ví dụ:
```exports
/usr/share 192.168.10.25(ro,sync,no_subtree_check)
/soft 192.168.10.0/24(rw,sync,no_subtree_check)
```
Áp dụng và mount ở client:
```bash
sudo exportfs -ra
sudo exportfs -v
sudo systemctl restart nfs-kernel-server
sudo mkdir -p /mnt/share
sudo mount -t nfs SERVER_IP:/usr/share /mnt/share
```

### 35–39. Kiểm tra RPC/NFS/filesystem
```bash
rpcinfo -p localhost
showmount -e localhost
systemctl status nfs-kernel-server rpcbind
journalctl -u nfs-kernel-server --no-pager -n 100
findmnt
df -hT
mount
sudo exportfs -v
```
Kiểm tra firewall, /etc/exports, quyền thư mục và trạng thái dịch vụ khi có lỗi.

## Phần II — Shell script

Các script mẫu nằm trong thư mục `scripts/`. Cấp quyền chạy:
```bash
chmod +x scripts/*.sh
```

- Câu 41: `./scripts/newwho.sh username` — kiểm tra user và login shell; shell hợp lệ không chứng minh Telnet đang bật.
- Câu 42–43: `./scripts/calculator.sh` — máy tính số nguyên, lặp đến khi nhập q.
- Câu 44: `./scripts/sum_n.sh 10` — tổng 1 đến n.
- Câu 45, 54: `./scripts/triangle.sh` — chu vi và diện tích tam giác theo tọa độ.
- Câu 46, 51: `sudo ./scripts/create_user.sh username groupname` — tạo group/user và đặt mật khẩu.
- Câu 47: `./scripts/user_exists.sh username` — kiểm tra tài khoản.
- Câu 48: `./scripts/established.sh` — đếm TCP ESTABLISHED.
- Câu 49: `sudo ./scripts/add_virtual_ip.sh enp0s3 192.168.10.XX/24` — thêm IP phụ.
- Câu 50: `./scripts/weekend.sh` — thông báo cuối tuần; chỉ logout khi người dùng xác nhận.
- Câu 52: `./scripts/max_number.sh 2 9 4 11` — tìm số lớn nhất.
- Câu 53: `./scripts/sum_squares.sh 5` — tổng bình phương từ 1 đến n.

## Phần III — sed, awk và regex

### 59. Chuyển Dog thành dOG
```bash
echo 'Dog cat' | sed -E 's/\b([A-Z])([a-z])([a-z])/\L\1\U\2\U\3/g'
```

### 60. Thay các chữ số 1, 2, 3 trong file
```bash
sed -i -e 's/1/một/g' -e 's/2/hai/g' -e 's/3/ba/g' somefile
```
Nên sao lưu file trước khi dùng `-i`.

Dữ liệu mẫu `examples/payroll.dat` có các cột: first_name, last_name, hours, wages, week. Chạy các lệnh từ thư mục gốc project.

### 61–66. Truy vấn payroll.dat
```bash
# 61: Tên nhân viên làm tuần 5
awk '$5 == 5 {print $1, $2}' examples/payroll.dat

# 62: Tổng lương Frank Zappa, không tính overtime
awk '$1=="Frank" && $2=="Zappa" {sum += $3*$4} END {print sum+0}' examples/payroll.dat

# 63: Tổng lương, giờ trên 40 tính 1.5 lần
awk '{h=$3; if (h>40) pay += 40*$4+(h-40)*$4*1.5; else pay += h*$4} END {print pay+0}' examples/payroll.dat

# 64: Giờ trung bình Frank Zappa
awk '$1=="Frank" && $2=="Zappa" {sum+=$3; n++} END {if(n) print sum/n; else print "No records"}' examples/payroll.dat

# 65: Số bản ghi overtime
awk '$3 > 40 {n++} END {print n+0}' examples/payroll.dat

# 66: Mức lương trung bình (cột wages)
awk '{sum += $4; n++} END {if(n) print sum/n; else print 0}' examples/payroll.dat
```

### 67–68. Biểu thức chính quy
```regex
# 67: q/Q theo sau bởi ký tự không phải u/U
[qQ][^uU]

# 68: Từ có ít nhất hai chữ x
\b\w*x\w*x\w*\b
```

## Phần IV — Shell, biến và điều kiện

Giả sử `X="Hello World"`, `Y=3`, `Z=5`, `S="acegiklnor"`.

### 1. Các lệnh expr
```bash
expr substr "$X" "$Y" "$Z"   # llo W
expr substr "$X" "$Z" "$Y"   # o W
expr substr "$S" "$Y" "$Z"   # egikl
expr index "$X" "$S"         # 2
expr length "$X"             # 11
expr index "$S" "$X"         # 0
```
`expr index STRING CHARS` trả về vị trí đầu tiên trong STRING có chứa bất kỳ ký tự nào trong CHARS (đếm từ 1), hoặc 0 nếu không có.

### 2–4. In thông tin và lời chào
```bash
echo "User: $USER | Home: $HOME | Current directory: $PWD"
echo "The current date and time are $(date)"
echo "Hello $USER from $location, welcome to $work!"
```

### 5. In Fun! bằng mã hex ASCII
```bash
printf '\x46\x75\x6e\x21\n'
```

### 6. Append lời chào vào file
```bash
echo "Hello $NAME, how are you today?" >> greeting.txt
```
`>>` thêm vào cuối file, tạo file nếu chưa tồn tại.

### 7. Kiểm tra đầu vào khi tính tổng
```bash
#!/usr/bin/env bash
read -r -p "Nhap hai so nguyen: " X Y
if [[ ! $X =~ ^-?[0-9]+$ || ! $Y =~ ^-?[0-9]+$ ]]; then
  echo "Vui long nhap hai so nguyen."
  exit 1
fi
SUM=$((X + Y))
echo "The sum of $X and $Y is $SUM"
```

### 8. Kiểm tra X > Y > Z
```bash
[[ $X -gt $Y && $Y -gt $Z ]]
```
Hoặc POSIX: `[ "$X" -gt "$Y" ] && [ "$Y" -gt "$Z" ]`.

### 9. Kiểm tra owner và group của foo.txt
```bash
[ "$(stat -c %U foo.txt)" = "$USER" ] && [ "$(stat -c %G foo.txt)" = "$(id -gn)" ]
```

### 10. Kiểm tra NUM trong khoảng 90–100
```bash
[[ $NUM =~ ^[0-9]+$ ]] && (( NUM >= 90 && NUM <= 100 ))
```

## Ghi chú
Một số câu trong đề dùng công cụ Linux đời cũ. Trên Ubuntu hiện đại, ưu tiên `ip`, `systemctl`, `ss`, `apt` và `rpcbind` thay cho `ifconfig`, `service`, `netstat`, `rpm` và `portmap`. Thay các IP/interface ví dụ bằng giá trị trong môi trường lab của bạn.
