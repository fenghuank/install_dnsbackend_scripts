#!/bin/bash

################################################################################
# DNS管理系统 - MySQL和Redis一键安装脚本
# 适用于: Ubuntu 22.04 LTS
# 作者: DNS Cloud Team
# 日期: 2025-10-14
# 说明: 本脚本将自动安装和配置MySQL、Redis，并初始化数据库
################################################################################

set -e  # 遇到错误立即退出

# ============================================================================
# 全局变量定义
# ============================================================================

# 数据库配置
MYSQL_ROOT_PASSWORD="123456"
DB_NAME="dnscloude"
DB_CHARSET="utf8mb4"
DB_COLLATE="utf8mb4_unicode_ci"

# Redis配置
REDIS_PASSWORD="123456"
REDIS_PORT="6379"
REDIS_MAXMEMORY="256mb"

# 默认管理员账号（密码为bcrypt加密后的 "password"）
ADMIN_USERNAME="admin"
ADMIN_PASSWORD_HASH='$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy'  # password
ADMIN_REALNAME="系统管理员"
ADMIN_EMAIL="admin@example.com"
ADMIN_PHONE="13800138000"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志文件
LOG_FILE="/tmp/dns_install_$(date +%Y%m%d_%H%M%S).log"

# ============================================================================
# 工具函数
# ============================================================================

# 打印信息
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_FILE"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
}

# 检查命令是否成功
check_result() {
    if [ $? -eq 0 ]; then
        log_success "$1"
    else
        log_error "$2"
        exit 1
    fi
}

# ============================================================================
# 环境检查
# ============================================================================

check_environment() {
    log_info "开始环境检查..."
    
    # 检查是否为root用户
    if [ "$EUID" -ne 0 ]; then
        log_error "请使用root权限运行此脚本: sudo $0"
        exit 1
    fi
    
    # 检查操作系统版本
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        if [[ "$ID" != "ubuntu" ]] || [[ ! "$VERSION_ID" =~ ^22\. ]]; then
            log_warning "此脚本专为Ubuntu 22.04设计，当前系统: $ID $VERSION_ID"
            read -p "是否继续安装? (y/n): " -n 1 -r
            echo
            if [[ ! $REPLY =~ ^[Yy]$ ]]; then
                exit 1
            fi
        fi
    fi
    
    # 检查网络连接
    log_info "检查网络连接..."
    if ! ping -c 1 -W 2 8.8.8.8 &> /dev/null; then
        log_warning "网络连接可能存在问题，但继续安装..."
    fi
    
    log_success "环境检查完成"
}

# ============================================================================
# 安装MySQL
# ============================================================================

install_mysql() {
    log_info "========================================="
    log_info "开始安装MySQL..."
    log_info "========================================="
    
    # 更新软件包列表
    log_info "更新软件包列表..."
    apt update -y >> "$LOG_FILE" 2>&1
    check_result "软件包列表更新成功" "软件包列表更新失败"
    
    # 安装MySQL
    log_info "安装mysql-server..."
    DEBIAN_FRONTEND=noninteractive apt install -y mysql-server >> "$LOG_FILE" 2>&1
    check_result "MySQL安装成功" "MySQL安装失败"
    
    # 启动MySQL服务
    log_info "启动MySQL服务..."
    systemctl start mysql
    check_result "MySQL服务启动成功" "MySQL服务启动失败"
    
    systemctl enable mysql >> "$LOG_FILE" 2>&1
    check_result "MySQL服务已设置为开机自启" "设置MySQL开机自启失败"
    
    log_success "MySQL安装完成"
}

# ============================================================================
# 配置MySQL
# ============================================================================

configure_mysql() {
    log_info "========================================="
    log_info "开始配置MySQL..."
    log_info "========================================="
    
    # 设置root密码并允许远程连接
    log_info "配置MySQL root用户..."
    
    mysql -uroot <<EOF >> "$LOG_FILE" 2>&1
-- 设置root密码
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_ROOT_PASSWORD}';

-- 允许root远程连接
USE mysql;
UPDATE user SET host='%' WHERE user='root' AND host='localhost';
FLUSH PRIVILEGES;
EOF
    
    check_result "MySQL root用户配置成功" "MySQL root用户配置失败"
    
    # 创建数据库
    log_info "创建数据库: ${DB_NAME}..."
    
    mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" <<EOF >> "$LOG_FILE" 2>&1
CREATE DATABASE IF NOT EXISTS ${DB_NAME}
  DEFAULT CHARACTER SET ${DB_CHARSET}
  DEFAULT COLLATE ${DB_COLLATE};
EOF
    
    check_result "数据库创建成功" "数据库创建失败"
    
    # 重启MySQL服务
    log_info "重启MySQL服务..."
    systemctl restart mysql
    check_result "MySQL服务重启成功" "MySQL服务重启失败"
    
    # 验证配置
    log_info "验证MySQL配置..."
    
    # 测试登录
    if mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" -e "USE ${DB_NAME}; SELECT 1;" >> "$LOG_FILE" 2>&1; then
        log_success "MySQL配置验证成功"
    else
        log_error "MySQL配置验证失败，请检查日志: $LOG_FILE"
        exit 1
    fi
    
    log_success "MySQL配置完成"
}

# ============================================================================
# 安装Redis
# ============================================================================

install_redis() {
    log_info "========================================="
    log_info "开始安装Redis..."
    log_info "========================================="
    
    # 安装Redis
    log_info "安装redis-server..."
    apt install -y redis-server >> "$LOG_FILE" 2>&1
    check_result "Redis安装成功" "Redis安装失败"
    
    log_success "Redis安装完成"
}

# ============================================================================
# 配置Redis
# ============================================================================

configure_redis() {
    log_info "========================================="
    log_info "开始配置Redis..."
    log_info "========================================="
    
    # 备份原配置文件
    if [ -f /etc/redis/redis.conf ]; then
        cp /etc/redis/redis.conf /etc/redis/redis.conf.bak.$(date +%Y%m%d_%H%M%S)
        log_info "已备份原Redis配置文件"
    fi
    
    # 修改Redis配置
    log_info "修改Redis配置文件..."
    
    cat > /etc/redis/redis.conf <<'REDIS_EOF'
# Redis配置文件 - DNS管理系统
# 生成时间: $(date)

# 网络配置
bind 127.0.0.1
port 6379
protected-mode yes
tcp-backlog 511
timeout 0
tcp-keepalive 300

# 通用配置
daemonize no
supervised systemd
pidfile /var/run/redis/redis-server.pid
loglevel notice
logfile /var/log/redis/redis-server.log
databases 16

# 持久化配置 - RDB
save 900 1
save 300 10
save 60 10000
save 300 1000
stop-writes-on-bgsave-error yes
rdbcompression yes
rdbchecksum yes
dbfilename dump.rdb
dir /var/lib/redis

# 持久化配置 - AOF
appendonly yes
appendfilename "appendonly.aof"
appendfsync everysec
no-appendfsync-on-rewrite no
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb

# 安全配置
requirepass REDIS_PASSWORD_PLACEHOLDER

# 内存管理
maxmemory REDIS_MAXMEMORY_PLACEHOLDER
maxmemory-policy allkeys-lru
maxmemory-samples 5

# 慢查询日志
slowlog-log-slower-than 10000
slowlog-max-len 128

# 客户端输出缓冲限制
client-output-buffer-limit normal 0 0 0
client-output-buffer-limit replica 256mb 64mb 60
client-output-buffer-limit pubsub 32mb 8mb 60
REDIS_EOF
    
    # 替换占位符
    sed -i "s/REDIS_PASSWORD_PLACEHOLDER/${REDIS_PASSWORD}/g" /etc/redis/redis.conf
    sed -i "s/REDIS_MAXMEMORY_PLACEHOLDER/${REDIS_MAXMEMORY}/g" /etc/redis/redis.conf
    
    check_result "Redis配置文件修改成功" "Redis配置文件修改失败"
    
    # 重启Redis服务
    log_info "重启Redis服务..."
    systemctl restart redis-server
    check_result "Redis服务重启成功" "Redis服务重启失败"
    
    systemctl enable redis-server >> "$LOG_FILE" 2>&1
    check_result "Redis服务已设置为开机自启" "设置Redis开机自启失败"
    
    # 验证Redis配置
    log_info "验证Redis配置..."
    
    # 测试连接
    if redis-cli -a "${REDIS_PASSWORD}" ping 2>/dev/null | grep -q "PONG"; then
        log_success "Redis配置验证成功"
    else
        log_error "Redis配置验证失败，请检查日志: $LOG_FILE"
        exit 1
    fi
    
    log_success "Redis配置完成"
}

# ============================================================================
# 初始化数据库
# ============================================================================

initialize_database() {
    log_info "========================================="
    log_info "开始初始化数据库..."
    log_info "========================================="

    # 获取脚本所在目录
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    SQL_FILE="${SCRIPT_DIR}/dnscloude.sql"

    # 检查SQL文件是否存在
    if [ ! -f "$SQL_FILE" ]; then
        log_error "SQL初始化文件不存在: $SQL_FILE"
        exit 1
    fi

    log_info "使用SQL文件: $SQL_FILE"
    log_info "正在导入数据库..."

    # 直接导入SQL文件到dnscloude数据库
    if mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${DB_NAME}" < "$SQL_FILE" >> "$LOG_FILE" 2>&1; then
        log_success "数据库导入成功"
    else
        log_error "数据库导入失败，请检查日志: $LOG_FILE"
        exit 1
    fi

    # 验证表是否创建成功
    log_info "验证数据库表..."

    TABLE_COUNT=$(mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${DB_NAME}" -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '${DB_NAME}';" 2>/dev/null)

    if [ -z "$TABLE_COUNT" ] || [ "$TABLE_COUNT" -eq 0 ]; then
        log_error "数据库表创建失败"
        exit 1
    fi

    log_success "成功创建 ${TABLE_COUNT} 个数据库表"

    # 验证默认管理员是否创建
    log_info "验证默认管理员账户..."

    ADMIN_EXISTS=$(mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${DB_NAME}" -sN -e "SELECT COUNT(*) FROM users WHERE username = 'admin';" 2>/dev/null)

    if [ "$ADMIN_EXISTS" -eq 1 ]; then
        log_success "默认管理员账户创建成功"
    else
        log_error "默认管理员账户创建失败"
        exit 1
    fi

    log_success "数据库初始化完成"
}

# ============================================================================
# 显示安装信息
# ============================================================================

show_installation_info() {
    log_info "========================================="
    log_info "安装完成！"
    log_info "========================================="

    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                  DNS管理系统安装成功！                          ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}【数据库信息】${NC}"
    echo -e "  数据库类型: MySQL"
    echo -e "  数据库名称: ${DB_NAME}"
    echo -e "  数据库用户: root"
    echo -e "  数据库密码: ${MYSQL_ROOT_PASSWORD}"
    echo -e "  数据库端口: 3306"
    echo ""
    echo -e "${BLUE}【Redis信息】${NC}"
    echo -e "  Redis端口: ${REDIS_PORT}"
    echo -e "  Redis密码: ${REDIS_PASSWORD}"
    echo -e "  最大内存: ${REDIS_MAXMEMORY}"
    echo ""
    echo -e "${BLUE}【默认管理员账户】${NC}"
    echo -e "  用户名: ${ADMIN_USERNAME}"
    echo -e "  密码: password"
    echo -e "  角色: super_admin"
    echo -e "  邮箱: ${ADMIN_EMAIL}"
    echo ""
    echo -e "${BLUE}【服务状态】${NC}"

    # 检查MySQL状态
    if systemctl is-active --quiet mysql; then
        echo -e "  MySQL: ${GREEN}运行中 ✓${NC}"
    else
        echo -e "  MySQL: ${RED}已停止 ✗${NC}"
    fi

    # 检查Redis状态
    if systemctl is-active --quiet redis-server; then
        echo -e "  Redis: ${GREEN}运行中 ✓${NC}"
    else
        echo -e "  Redis: ${RED}已停止 ✗${NC}"
    fi

    echo ""
    echo -e "${BLUE}【数据库统计】${NC}"

    # 获取表数量
    TABLE_COUNT=$(mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${DB_NAME}" -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '${DB_NAME}';" 2>/dev/null)
    echo -e "  数据库表数量: ${TABLE_COUNT}"

    # 获取用户数量
    USER_COUNT=$(mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${DB_NAME}" -sN -e "SELECT COUNT(*) FROM users;" 2>/dev/null)
    echo -e "  用户数量: ${USER_COUNT}"

    # 获取告警规则数量
    ALERT_RULE_COUNT=$(mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${DB_NAME}" -sN -e "SELECT COUNT(*) FROM alert_rules;" 2>/dev/null)
    echo -e "  告警规则数量: ${ALERT_RULE_COUNT}"

    echo ""
    echo -e "${YELLOW}【重要提示】${NC}"
    echo -e "  1. 请妥善保管数据库密码和Redis密码"
    echo -e "  2. 首次登录后请立即修改默认管理员密码"
    echo -e "  3. 建议配置防火墙规则，限制数据库访问"
    echo -e "  4. 定期备份数据库数据"
    echo ""
    echo -e "${BLUE}【下一步操作】${NC}"
    echo -e "  1. 部署DNS管理系统后端服务"
    echo -e "  2. 配置后端config.yaml文件（数据库和Redis连接信息）"
    echo -e "  3. 启动后端服务: systemctl start dnsbackend.service"
    echo -e "  4. 访问管理界面: http://your-server-ip:3000"
    echo ""
    echo -e "${BLUE}【日志文件】${NC}"
    echo -e "  安装日志: ${LOG_FILE}"
    echo ""
    echo -e "${GREEN}感谢使用DNS管理系统！${NC}"
    echo ""
}

# ============================================================================
# 主函数
# ============================================================================

main() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║          DNS管理系统 - MySQL和Redis一键安装脚本                 ║${NC}"
    echo -e "${BLUE}║                  适用于 Ubuntu 22.04 LTS                       ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    log_info "安装日志将保存到: $LOG_FILE"
    echo ""

    # 确认安装
    read -p "$(echo -e ${YELLOW}是否继续安装? [y/N]: ${NC})" -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "安装已取消"
        exit 0
    fi

    echo ""

    # 执行安装步骤
    check_environment
    echo ""

    install_mysql
    echo ""

    configure_mysql
    echo ""

    install_redis
    echo ""

    configure_redis
    echo ""

    initialize_database
    echo ""

    show_installation_info

    log_success "所有安装步骤已完成！"
}

# 执行主函数
main "$@"


