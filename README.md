# DNS管理系统 - 一键安装脚本

## 📋 脚本说明

本目录包含DNS管理系统的完整安装脚本，用于在Ubuntu 22.04 LTS系统上一键安装和配置所有必要的服务。

## 📦 包含文件

### 安装脚本
- `01_install_database.sh` - 数据库安装脚本（MySQL + Redis）
- `02_install_dnsbackend.sh` - DNS后台服务安装脚本（BIND9 + SmartDNS + DNS Backend）
- `dnscloude.sql` - 数据库初始化SQL脚本（干净的配置数据）

### 配置文件
- `configs/config.yaml` - DNS Backend配置文件
- `configs/smartdns.conf` - SmartDNS配置文件（监听54端口，避免与BIND9冲突）
- `system/dnsbackend.service` - DNS Backend systemd服务文件

### 程序文件
- `bin/dns-backend` - DNS Backend二进制文件
- `smartdns/` - SmartDNS安装包

### 其他
- `README.md` - 本说明文档
- `logs/` - 日志目录
- `uploads/` - 上传文件目录

## ✅ 系统要求

- **操作系统**: Ubuntu 22.04 LTS及以上
- **权限**: root或sudo权限
- **网络**: 需要联网下载软件包
- **磁盘空间**: 至少10GB可用空间
- **内存**：大于等于4G

## 🚀 使用方法

### 完整安装流程

#### 步骤1: git 克隆将整个`install_dnsbackend_scripts`目录上传到服务器的`/data`目录中：

```bash
sudo mkdir /data
cd /data
sudo git clone https://gitee.com/waizxw/install_dnsbackend_scripts.git
```

#### 步骤2: 安装数据库（MySQL + Redis）

```bash
cd /data/install_dnsbackend_scripts
sudo chmod +x 01_install_database.sh
sudo ./01_install_database.sh
```

**此脚本会自动完成：**
1. ✅ 环境检查
2. ✅ 安装MySQL 8.0
3. ✅ 配置MySQL（设置root密码、创建数据库）
4. ✅ 安装Redis 6.0
5. ✅ 配置Redis（设置密码、持久化等）
6. ✅ 初始化数据库（创建29个表和初始数据）
7. ✅ 显示安装信息

**预计时间**: 3-5分钟

#### 步骤3: 安装DNS后台服务（BIND9 + SmartDNS + DNS Backend）

```bash
cd /data/install_dnsbackend_scripts
sudo chmod +x 01_install_database.sh
sudo ./02_install_dnsbackend.sh
```

**此脚本会自动完成：**
1. ✅ 环境检查（检查MySQL、Redis是否已安装）
2. ✅ 安装BIND9 DNS服务
3. ✅ 安装SmartDNS智能DNS服务
4. ✅ 禁用systemd-resolved（避免53端口冲突）
5. ✅ 启动BIND9和SmartDNS服务
6. ✅ 安装DNS Backend管理后端
7. ✅ 验证所有服务状态
8. ✅ 显示访问信息

**预计时间**: 2-3分钟

#### 步骤4: 访问管理后台

安装完成后，通过浏览器访问：

```
http://服务器IP:3000
```

**默认账号**:
- 用户名: `admin`
- 密码: `password`

## 🔧 默认配置

### MySQL配置
- **Root密码**: `123456`
- **数据库名**: `dnscloude`
- **字符集**: `utf8mb4`
- **排序规则**: `utf8mb4_unicode_ci`
- **端口**: `3306`
- **远程访问**: 已启用

### Redis配置
- **密码**: `123456`
- **端口**: `6379`
- **最大内存**: `256MB`
- **持久化**: RDB + AOF
- **监听地址**: `127.0.0.1`（仅本地访问）

### DNS Backend配置
- **监听地址**: `0.0.0.0`
- **端口**: `3000`
- **工作目录**: `/data/install_dnsbackend_scripts`
- **配置文件**: `/data/install_dnsbackend_scripts/configs/config.yaml`
- **日志目录**: `/data/install_dnsbackend_scripts/logs`

### BIND9配置
- **端口**: `53`
- **配置目录**: `/etc/bind`
- **后端程序会自动配置BIND9**

### SmartDNS配置
- **端口**: `54` （避免与BIND9的53端口冲突）
- **配置文件**: `/etc/smartdns/smartdns.conf`
- **安装时自动复制**: `configs/smartdns.conf` → `/etc/smartdns/smartdns.conf`
- **后端程序会自动配置SmartDNS**

### 默认管理员账户
- **用户名**: `admin`
- **密码**: `password`
- **角色**: `super_admin`
- **邮箱**: `admin@example.com`

## 📊 数据库表结构

脚本会自动创建以下29个数据库表（从实际运行数据库导出，已清理运行时数据）：

### 核心表
1. `users` - 用户表
2. `dns_zones` - DNS区域管理表
3. `dns_records` - DNS记录表
4. `dns_forwarders` - DNS转发器表
5. `dns_settings` - DNS系统设置表
6. `dns_test_records` - DNS解析测试记录表
7. `access_control_rules` - 访问控制规则表

### 监控告警表
8. `system_metrics` - 系统监控指标表
9. `system_services` - 系统服务监控表
10. `system_settings` - 系统设置表
11. `alert_rules` - 告警规则表
12. `alert_history` - 告警历史表
13. `alert_notifications` - 告警通知记录表
14. `alert_statistics` - 告警统计表
15. `alert_rule_groups` - 告警规则组表
16. `metric_data` - 监控指标数据表

### DNS监控表
17. `dns_monitor_stats` - DNS监控统计表
18. `dns_query_logs` - DNS查询日志表

### SmartDNS表
19. `smartdns_groups` - SmartDNS服务器分组表
20. `smartdns_servers` - SmartDNS服务器配置表
21. `smartdns_domain_rules` - SmartDNS域名分流规则表
22. `smartdns_config` - SmartDNS基础配置表

### 系统管理表
23. `operation_logs` - 操作日志表
24. `email_configs` - 邮件配置表
25. `email_templates` - 邮件模板表
26. `email_logs` - 邮件发送日志表
27. `notification_settings` - 通知设置表
28. `notification_robots` - 通知机器人表
29. `notification_logs` - 通知日志表
30. `host_monitors` - 主机监控表

## 📝 初始数据

脚本会自动插入以下初始数据（从实际运行数据库导出，已清理运行时数据）：

- **1个默认管理员用户** (admin/password)
- **1个默认DNS转发器** (SmartDNS智能转发)
- **8个默认DNS系统设置**
- **5个默认系统服务监控** (MySQL, Redis, BIND9, DNS Backend, SmartDNS)
- **9个默认系统设置**
- **10个默认告警规则** (CPU、内存、磁盘、网络、服务等)
- **10个SmartDNS分组** (国内DNS、国内安全DNS、国外DNS、IPv6等)
- **28个默认SmartDNS服务器** (阿里、腾讯、百度、Google、Cloudflare等)
- **SmartDNS域名分流规则** (中国域名等)
- **SmartDNS地址过滤规则** (广告屏蔽)
- **SmartDNS配置项** (端口、缓存、TTL、日志、审计等)
- **1个默认邮件配置**
- **1个默认邮件模板** (告警通知)
- **通知机器人配置**
- **通知设置**

## 🔍 验证安装

安装完成后，可以通过以下命令验证：

### 检查所有服务状态
```bash
# 一键检查所有服务
systemctl status mysql redis-server named smartdns dnsbackend

# 或分别检查
systemctl status mysql        # MySQL数据库
systemctl status redis-server # Redis缓存
systemctl status named         # BIND9 DNS服务
systemctl status smartdns      # SmartDNS服务
systemctl status dnsbackend    # DNS Backend后台
```

### 检查端口监听
```bash
# 检查所有关键端口
netstat -tuln | grep -E ':(3306|6379|53|3000) '

# 或使用ss命令
ss -tuln | grep -E ':(3306|6379|53|3000) '

# 预期结果：
# 3306  - MySQL
# 6379  - Redis
# 53    - DNS服务（BIND9/SmartDNS）
# 3000  - DNS Backend
```

### 检查MySQL
```bash
# 检查MySQL服务状态
systemctl status mysql

# 登录MySQL
mysql -uroot -p123456

# 查看数据库
SHOW DATABASES;

# 使用数据库
USE dnscloude;

# 查看表（应该有29个表）
SHOW TABLES;

# 查看用户
SELECT * FROM users;
```

### 检查Redis
```bash
# 检查Redis服务状态
systemctl status redis-server

# 测试Redis连接
redis-cli -a 123456 ping

# 查看Redis信息
redis-cli -a 123456 info
```

### 检查DNS服务
```bash
# 检查BIND9
systemctl status named
journalctl -u named -n 20

# 检查SmartDNS
systemctl status smartdns
journalctl -u smartdns -n 20

# 测试DNS解析
dig @localhost www.baidu.com
nslookup www.baidu.com localhost
```

### 检查DNS Backend
```bash
# 检查服务状态
systemctl status dnsbackend

# 查看实时日志
journalctl -u dnsbackend -f

# 测试API访问
curl http://localhost:3000/api/health
```

## 📋 日志文件

### 安装日志
- **数据库安装日志**: `/tmp/dns_install_YYYYMMDD_HHMMSS.log`
- **后台服务安装日志**: `/tmp/dns_backend_install_YYYYMMDD_HHMMSS.log`

### 运行日志
- **DNS Backend日志**: `journalctl -u dnsbackend -f`
- **SmartDNS日志**: `journalctl -u smartdns -f`
- **BIND9日志**: `journalctl -u named -f`
- **MySQL日志**: `/var/log/mysql/error.log`
- **Redis日志**: `journalctl -u redis-server -f`

如果安装过程中出现问题，请查看对应的日志文件获取详细信息。

## ⚠️ 注意事项

1. **安装顺序**: 必须先执行`01_install_database.sh`，再执行`02_install_dnsbackend.sh`
2. **密码安全**: 脚本使用的是默认密码，生产环境请务必修改！
3. **防火墙**: 如需远程访问，请配置防火墙规则开放3000端口
4. **备份**: 定期备份数据库数据
5. **权限**: 脚本需要root权限执行
6. **网络**: 安装过程需要联网下载软件包
7. **端口冲突**: 脚本会自动禁用systemd-resolved以释放53端口
8. **工作目录**: 安装包必须放在`/data/install_dnsbackend_scripts`目录

## 🔒 安全建议

### 修改MySQL root密码，注意部署完成后，如果你修改了数据库用户名和密码，那么需要对应的修改configs/config.yaml 中的连接信息和后端dnsbackend.service中启动检查mysql连接的配置信息，否则后端将无法启动
```bash
mysql -uroot -p123456
ALTER USER 'root'@'localhost' IDENTIFIED BY 'your-new-password';
ALTER USER 'root'@'%' IDENTIFIED BY 'your-new-password';
FLUSH PRIVILEGES;
```

### 修改Redis密码，注意部署完成后，如果你修改了redis用户名和密码，那么需要对应的修改configs/config.yaml 中的连接信息和后端dnsbackend.service中启动检查redis连接的配置信息，否则后端将无法启动
```bash
# 编辑Redis配置文件
sudo vim /etc/redis/redis.conf

# 修改requirepass行
requirepass your-new-password

# 重启Redis
sudo systemctl restart redis-server
```

### 限制MySQL远程访问
```bash
mysql -uroot -p
USE mysql;
UPDATE user SET host='localhost' WHERE user='root' AND host='%';
FLUSH PRIVILEGES;
```

## 🛠️ 故障排查

### MySQL启动失败
```bash
# 查看MySQL日志
sudo journalctl -u mysql -n 50

# 检查MySQL错误日志
sudo tail -f /var/log/mysql/error.log

# 重启MySQL
sudo systemctl restart mysql
```

### Redis启动失败
```bash
# 查看Redis日志
sudo journalctl -u redis-server -n 50

# 检查Redis配置
sudo redis-server /etc/redis/redis.conf --test-config

# 重启Redis
sudo systemctl restart redis-server
```

### 数据库初始化失败
```bash
# 查看安装日志
cat /tmp/dns_install_*.log

# 手动执行SQL文件
mysql -uroot -p123456 dnscloude < init_database.sql
```

### BIND9启动失败
```bash
# 查看BIND9日志
sudo journalctl -u named -n 50

# 检查BIND9配置
sudo named-checkconf

# 检查53端口是否被占用
sudo netstat -tuln | grep :53

# 重启BIND9
sudo systemctl restart named
```

### SmartDNS启动失败
```bash
# 查看SmartDNS日志
sudo journalctl -u smartdns -n 50

# 检查SmartDNS配置
sudo smartdns -c /etc/smartdns/smartdns.conf -t

# 检查53端口是否被占用
sudo netstat -tuln | grep :53

# 重启SmartDNS
sudo systemctl restart smartdns
```

### DNS Backend启动失败
```bash
# 查看DNS Backend日志
sudo journalctl -u dnsbackend -n 100

# 查看安装日志
cat /tmp/dns_backend_install_*.log

# 检查配置文件
cat /data/install_dnsbackend_scripts/configs/config.yaml

# 检查二进制文件权限
ls -lh /data/install_dnsbackend_scripts/bin/dns-backend

# 手动启动测试
cd /data/install_dnsbackend_scripts
./bin/dns-backend

# 重启服务
sudo systemctl restart dnsbackend
```

### 53端口冲突
```bash
# 查看占用53端口的进程
sudo netstat -tulnp | grep :53
sudo ss -tulnp | grep :53

# 停止systemd-resolved
sudo systemctl stop systemd-resolved
sudo systemctl disable systemd-resolved

# 检查是否还有其他进程占用
sudo lsof -i :53
```

### 3000端口无法访问
```bash
# 检查DNS Backend是否运行
systemctl status dnsbackend

# 检查端口监听
netstat -tuln | grep :3000

# 检查防火墙
sudo ufw status
sudo ufw allow 3000/tcp

# 检查iptables
sudo iptables -L -n | grep 3000
```

## 📞 技术支持

- **邮箱**: zxw@xxjsjl.cn
- **项目地址**: https://gitee.com/waizxw/install_dnsbackend_scripts.git

## 📄 许可证

本脚本遵循项目主许可证。

---

**DNS Cloud Management System** - 让DNS管理变得简单高效！🚀

