#!/bin/bash

################################################################################
# DNS管理系统 - DNS 后台系统一键安装脚本
# 适用于: Ubuntu 22.04 LTS
# 作者: DNS Cloud Team
# 日期: 2025-10-14
# 说明: 本脚本将自动安装和配置bind9、smartDNS、dnsbackend
# 程序工作目录: /data/install_dnsbackend_scripts
################################################################################

set -e  # 遇到错误立即退出

# ============================================================================
# 全局变量定义
# ============================================================================

SCRIPT_DIR="/data/install_dnsbackend_scripts"
LOG_FILE="/tmp/dns_backend_install_$(date +%Y%m%d_%H%M%S).log"
INSTALL_USER=$(whoami)

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# 日志函数
# ============================================================================

log() {
    echo -e "${GREEN}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
}

log_step() {
    echo -e "${BLUE}[STEP]${NC} $1" | tee -a "$LOG_FILE"
}

# ============================================================================
# 错误处理函数
# ============================================================================

error_exit() {
    log_error "$1"
    log_error "安装失败，请检查日志: $LOG_FILE"
    exit 1
}

# ============================================================================
# 环境检查函数
# ============================================================================

check_environment() {
    log_step "开始环境检查..."

    # 检查是否为root用户
    if [ "$EUID" -ne 0 ]; then
        error_exit "请使用root权限运行此脚本 (sudo ./install_dnsbackend.sh)"
    fi

    # 检查操作系统版本
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        if [ "$ID" != "ubuntu" ] || [ "$VERSION_ID" != "22.04" ]; then
            log_warn "此脚本专为Ubuntu 22.04设计，当前系统: $ID $VERSION_ID"
            read -p "是否继续安装? (y/n): " -n 1 -r
            echo
            if [[ ! $REPLY =~ ^[Yy]$ ]]; then
                exit 1
            fi
        fi
    fi

    # 检查工作目录
    if [ ! -d "$SCRIPT_DIR" ]; then
        error_exit "工作目录不存在: $SCRIPT_DIR"
    fi

    # 检查必要文件
    if [ ! -f "$SCRIPT_DIR/bin/dns-backend" ]; then
        error_exit "dns-backend二进制文件不存在: $SCRIPT_DIR/bin/dns-backend"
    fi

    if [ ! -f "$SCRIPT_DIR/configs/config.yaml" ]; then
        error_exit "配置文件不存在: $SCRIPT_DIR/configs/config.yaml"
    fi

    if [ ! -f "$SCRIPT_DIR/configs/smartdns.conf" ]; then
        error_exit "SmartDNS配置文件不存在: $SCRIPT_DIR/configs/smartdns.conf"
    fi

    if [ ! -f "$SCRIPT_DIR/system/dnsbackend.service" ]; then
        error_exit "systemd服务文件不存在: $SCRIPT_DIR/system/dnsbackend.service"
    fi

    if [ ! -d "$SCRIPT_DIR/smartdns" ]; then
        error_exit "SmartDNS安装包不存在: $SCRIPT_DIR/smartdns"
    fi

    # 检查网络连接
    log "检查网络连接..."
    if ! ping -c 1 -W 3 mirrors.aliyun.com &> /dev/null; then
        log_warn "无法连接到阿里云镜像源，可能影响软件包安装"
    fi

    # 检查MySQL和Redis是否已安装
    log "检查依赖服务..."
    if ! command -v mysql &> /dev/null; then
        error_exit "MySQL未安装，请先运行 install_database.sh 安装MySQL和Redis"
    fi

    if ! command -v redis-cli &> /dev/null; then
        error_exit "Redis未安装，请先运行 install_database.sh 安装MySQL和Redis"
    fi

    # 检查MySQL服务状态
    if ! systemctl is-active --quiet mysql; then
        error_exit "MySQL服务未运行，请先启动MySQL服务"
    fi

    # 检查Redis服务状态
    if ! systemctl is-active --quiet redis-server; then
        error_exit "Redis服务未运行，请先启动Redis服务"
    fi

    log "✅ 环境检查通过"
}

# ============================================================================
# 安装BIND9
# ============================================================================

install_bind9() {
    log_step "开始安装BIND9..."

    # 更新软件包列表
    log "更新软件包列表..."
    apt update >> "$LOG_FILE" 2>&1 || error_exit "更新软件包列表失败"

    # 安装BIND9
    log "安装BIND9及相关工具..."
    apt install -y bind9 bind9-utils bind9-dnsutils >> "$LOG_FILE" 2>&1 || error_exit "BIND9安装失败"

    # 检查BIND9是否安装成功
    if ! command -v named &> /dev/null; then
        error_exit "BIND9安装失败，named命令不可用"
    fi

    log "✅ BIND9安装成功"
    log "BIND9版本: $(named -v | head -n 1)"
}

# ============================================================================
# 安装SmartDNS
# ============================================================================

install_smartdns() {
    log_step "开始安装SmartDNS..."

    # 进入SmartDNS目录
    cd "$SCRIPT_DIR/smartdns" || error_exit "无法进入SmartDNS目录"

    # 检查安装脚本
    if [ ! -f "install" ]; then
        error_exit "SmartDNS安装脚本不存在"
    fi

    # 设置执行权限
    chmod +x install || error_exit "无法设置SmartDNS安装脚本执行权限"

    # 执行安装
    log "执行SmartDNS安装..."
    ./install -i >> "$LOG_FILE" 2>&1 || error_exit "SmartDNS安装失败"

    # 检查SmartDNS是否安装成功
    if ! command -v smartdns &> /dev/null; then
        error_exit "SmartDNS安装失败，smartdns命令不可用"
    fi

    log "✅ SmartDNS安装成功"

    # 覆盖SmartDNS systemd服务文件
    log "配置SmartDNS systemd服务..."
    cat > /etc/systemd/system/smartdns.service <<'EOF'
[Unit]
Description=SmartDNS Server
After=network.target network-online.target
Wants=network-online.target nss-lookup.target

[Service]
Type=simple
ExecStart=/usr/sbin/smartdns -c /etc/smartdns/smartdns.conf -f
Restart=always
RestartSec=2

# 超时与信号配置
TimeoutStopSec=10
KillSignal=SIGTERM
SendSIGKILL=yes

# 日志直写 systemd
StandardOutput=journal
StandardError=journal
SyslogIdentifier=smartdns

# 如果想让 SmartDNS 以普通用户运行，可以启用这两行
# User=nobody
# Group=nogroup

[Install]
WantedBy=multi-user.target
Alias=smartdns.service
EOF

    if [ $? -ne 0 ]; then
        error_exit "SmartDNS systemd服务文件创建失败"
    fi

    log "✅ SmartDNS systemd服务配置完成"

    # 返回脚本目录
    cd "$SCRIPT_DIR" || error_exit "无法返回脚本目录"

    # 复制SmartDNS配置文件（避免占用53端口，使用54端口）
    log "复制SmartDNS配置文件..."
    if [ ! -f "$SCRIPT_DIR/configs/smartdns.conf" ]; then
        error_exit "SmartDNS配置文件不存在: $SCRIPT_DIR/configs/smartdns.conf"
    fi

    # 备份原配置文件（如果存在）
    if [ -f "/etc/smartdns/smartdns.conf" ]; then
        log "备份原SmartDNS配置文件..."
        cp /etc/smartdns/smartdns.conf /etc/smartdns/smartdns.conf.bak.$(date +%Y%m%d_%H%M%S) || log_warn "备份原配置文件失败"
    fi

    # 复制新配置文件
    cp "$SCRIPT_DIR/configs/smartdns.conf" /etc/smartdns/smartdns.conf || error_exit "复制SmartDNS配置文件失败"

    # 设置配置文件权限
    chmod 640 /etc/smartdns/smartdns.conf || log_warn "设置配置文件权限失败"

    # 创建日志目录
    mkdir -p /var/log/smartdns || log_warn "创建SmartDNS日志目录失败"

    # 创建缓存目录
    mkdir -p /var/cache/smartdns || log_warn "创建SmartDNS缓存目录失败"

    log "✅ SmartDNS配置文件已复制 (监听端口: 54，避免与BIND9冲突)"
    log "SmartDNS版本: $(smartdns -v 2>&1 | head -n 1)"
}

# ============================================================================
# 禁用systemd-resolved
# ============================================================================

disable_systemd_resolved() {
    log_step "禁用systemd-resolved（避免53端口冲突）..."

    # 检查systemd-resolved是否在运行
    if systemctl is-active --quiet systemd-resolved; then
        log "停止systemd-resolved服务..."
        systemctl stop systemd-resolved >> "$LOG_FILE" 2>&1 || log_warn "停止systemd-resolved失败"
    fi

    # 禁用systemd-resolved
    log "禁用systemd-resolved服务..."
    systemctl disable systemd-resolved >> "$LOG_FILE" 2>&1 || log_warn "禁用systemd-resolved失败"

    # 检查53端口是否被占用
    if netstat -tuln 2>/dev/null | grep -q ':53 '; then
        log_warn "53端口仍被占用，请手动检查"
        netstat -tuln | grep ':53 ' | tee -a "$LOG_FILE"
    else
        log "✅ 53端口已释放"
    fi
}

# ============================================================================
# 启动DNS服务
# ============================================================================

start_dns_services() {
    log_step "启动DNS服务..."

    # 重新加载systemd配置
    log "重新加载systemd配置..."
    systemctl daemon-reload >> "$LOG_FILE" 2>&1 || error_exit "systemd配置重载失败"

    # 启动并启用SmartDNS
    log "启动SmartDNS服务..."
    systemctl enable smartdns >> "$LOG_FILE" 2>&1 || error_exit "启用SmartDNS服务失败"
    systemctl start smartdns >> "$LOG_FILE" 2>&1 || error_exit "启动SmartDNS服务失败"

    # 等待服务启动
    sleep 2

    # 检查SmartDNS状态
    if systemctl is-active --quiet smartdns; then
        log "✅ SmartDNS服务启动成功"
    else
        error_exit "SmartDNS服务启动失败，请检查日志: journalctl -u smartdns -n 50"
    fi

    # 启动并启用BIND9
    log "启动BIND9服务..."
    systemctl enable named >> "$LOG_FILE" 2>&1 || error_exit "启用BIND9服务失败"
    systemctl start named >> "$LOG_FILE" 2>&1 || error_exit "启动BIND9服务失败"

    # 等待服务启动
    sleep 2

    # 检查BIND9状态
    if systemctl is-active --quiet named; then
        log "✅ BIND9服务启动成功"
    else
        error_exit "BIND9服务启动失败，请检查日志: journalctl -u named -n 50"
    fi
}

# ============================================================================
# 安装DNS Backend服务
# ============================================================================

install_dnsbackend() {
    log_step "开始安装DNS Backend服务..."

    # 检查二进制文件
    if [ ! -f "$SCRIPT_DIR/bin/dns-backend" ]; then
        error_exit "dns-backend二进制文件不存在"
    fi

    # 设置执行权限
    log "设置dns-backend执行权限..."
    chmod +x "$SCRIPT_DIR/bin/dns-backend" || error_exit "设置执行权限失败"

    # 创建必要的目录
    log "创建必要的目录..."
    mkdir -p "$SCRIPT_DIR/logs" || error_exit "创建logs目录失败"
    mkdir -p "$SCRIPT_DIR/uploads" || error_exit "创建uploads目录失败"

    # 设置目录权限
    chmod 755 "$SCRIPT_DIR/logs" || error_exit "设置logs目录权限失败"
    chmod 755 "$SCRIPT_DIR/uploads" || error_exit "设置uploads目录权限失败"

    # 复制systemd服务文件
    log "安装systemd服务文件..."
    cp "$SCRIPT_DIR/system/dnsbackend.service" /etc/systemd/system/ || error_exit "复制服务文件失败"

    # 重新加载systemd配置
    log "重新加载systemd配置..."
    systemctl daemon-reload >> "$LOG_FILE" 2>&1 || error_exit "systemd配置重载失败"

    # 启动并启用DNS Backend服务
    log "启动DNS Backend服务..."
    systemctl enable dnsbackend >> "$LOG_FILE" 2>&1 || error_exit "启用DNS Backend服务失败"
    systemctl start dnsbackend >> "$LOG_FILE" 2>&1 || error_exit "启动DNS Backend服务失败"

    # 等待服务启动
    log "等待DNS Backend服务启动..."
    sleep 5

    # 检查服务状态
    if systemctl is-active --quiet dnsbackend; then
        log "✅ DNS Backend服务启动成功"
    else
        error_exit "DNS Backend服务启动失败，请检查日志: journalctl -u dnsbackend -n 50"
    fi
}

# ============================================================================
# 验证安装
# ============================================================================

verify_installation() {
    log_step "验证安装..."

    local all_ok=true

    # 检查BIND9
    log "检查BIND9服务..."
    if systemctl is-active --quiet named; then
        log "  ✅ BIND9服务运行正常"
    else
        log_error "  ❌ BIND9服务未运行"
        all_ok=false
    fi

    # 检查SmartDNS
    log "检查SmartDNS服务..."
    if systemctl is-active --quiet smartdns; then
        log "  ✅ SmartDNS服务运行正常"
    else
        log_error "  ❌ SmartDNS服务未运行"
        all_ok=false
    fi

    # 检查DNS Backend
    log "检查DNS Backend服务..."
    if systemctl is-active --quiet dnsbackend; then
        log "  ✅ DNS Backend服务运行正常"
    else
        log_error "  ❌ DNS Backend服务未运行"
        all_ok=false
    fi

    # 检查端口监听
    log "检查端口监听..."

    # 检查3000端口（DNS Backend）
    if netstat -tuln 2>/dev/null | grep -q ':3000 ' || ss -tuln 2>/dev/null | grep -q ':3000 '; then
        log "  ✅ DNS Backend端口3000监听正常"
    else
        log_warn "  ⚠️  DNS Backend端口3000未监听"
        all_ok=false
    fi

    # 检查53端口（DNS服务）
    if netstat -tuln 2>/dev/null | grep -q ':53 ' || ss -tuln 2>/dev/null | grep -q ':53 '; then
        log "  ✅ DNS服务端口53监听正常"
    else
        log_warn "  ⚠️  DNS服务端口53未监听"
        all_ok=false
    fi

    if [ "$all_ok" = true ]; then
        log "✅ 所有服务验证通过"
        return 0
    else
        log_warn "⚠️  部分服务验证失败，请检查日志"
        return 1
    fi
}

# ============================================================================
# 显示安装信息
# ============================================================================

show_installation_info() {
    echo ""
    echo "=========================================="
    echo "  DNS管理系统安装完成！"
    echo "=========================================="
    echo ""
    echo "📦 已安装的服务："
    echo "  - BIND9 DNS服务"
    echo "  - SmartDNS智能DNS服务"
    echo "  - DNS Backend管理后端"
    echo ""
    echo "🔧 服务状态："
    echo "  - BIND9:       $(systemctl is-active named)"
    echo "  - SmartDNS:    $(systemctl is-active smartdns)"
    echo "  - DNS Backend: $(systemctl is-active dnsbackend)"
    echo ""
    echo "🌐 访问信息："
    echo "  - 管理后台: http://$(hostname -I | awk '{print $1}'):3000/login"
    echo "  - 默认账号: admin"
    echo "  - 默认密码: password"
    echo ""
    echo "📋 常用命令："
    echo "  - 查看DNS Backend日志: journalctl -u dnsbackend -f"
    echo "  - 查看SmartDNS日志:    journalctl -u smartdns -f"
    echo "  - 查看BIND9日志:        journalctl -u named -f"
    echo "  - 重启DNS Backend:      systemctl restart dnsbackend"
    echo "  - 重启SmartDNS:         systemctl restart smartdns"
    echo "  - 重启BIND9:            systemctl restart named"
    echo ""
    echo "📝 安装日志: $LOG_FILE"
    echo ""
    echo "=========================================="
    echo "  🎉 安装成功！祝您使用愉快！"
    echo "=========================================="
    echo ""
}

# ============================================================================
# 主函数
# ============================================================================

main() {
    # 显示欢迎信息
    echo ""
    echo "=========================================="
    echo "  DNS管理系统 - 后台服务安装脚本"
    echo "=========================================="
    echo "  版本: v1.0.0"
    echo "  日期: 2025-10-14"
    echo "  适用: Ubuntu 22.04 LTS"
    echo "=========================================="
    echo ""

    # 创建日志文件
    touch "$LOG_FILE" || error_exit "无法创建日志文件"
    log "安装开始时间: $(date '+%Y-%m-%d %H:%M:%S')"
    log "安装日志文件: $LOG_FILE"
    log "工作目录: $SCRIPT_DIR"

    # 1. 环境检查
    check_environment

    # 2. 安装BIND9
    install_bind9

    # 3. 安装SmartDNS
    install_smartdns

    # 4. 禁用systemd-resolved
    disable_systemd_resolved

    # 5. 启动DNS服务
    start_dns_services

    # 6. 安装DNS Backend
    install_dnsbackend

    # 7. 验证安装
    verify_installation

    # 8. 显示安装信息
    show_installation_info

    log "安装完成时间: $(date '+%Y-%m-%d %H:%M:%S')"
    log "安装成功！"
}

# ============================================================================
# 脚本入口
# ============================================================================

# 捕获错误
trap 'error_exit "脚本执行过程中发生错误，行号: $LINENO"' ERR

# 执行主函数
main "$@"

exit 0
