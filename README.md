
# Cấu trúc
- `solutions.md`: hướng dẫn các bài thực hành.
- `scripts/`: các script Bash mẫu.
- `examples/payroll.dat`: dữ liệu mẫu cho awk.

## Yêu cầu
Ubuntu 22.04/24.04,  `quota`, `nfs-kernel-server`, `isc-dhcp-server`.

## Chạy thử
```bash
chmod +x scripts/*.sh
./scripts/newwho.sh "$USER"
./scripts/user_exists.sh "$USER"
./scripts/sum_n.sh 10
./scripts/max_number.sh 2 9 4 11
```

Các script quản trị cần quyền root. Chỉ chạy trong máy ảo/lab do bạn quản lý.

## 
Các thao tác phân vùng, mount, quota, DHCP, NFS, đổi IP, route và bootloader có thể làm mất dữ liệu hoặc mất kết nối. Dùng máy ảo có snapshot; không chạy lệnh phá hủy trên máy thật.
