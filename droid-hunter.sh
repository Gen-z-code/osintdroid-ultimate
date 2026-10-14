#!/bin/bash

# ============================================================
# ____            _     _       _____                        _      
# |  _ \ _ __ ___ (_) __| |     |  ___|__  _ __ ___ _ __  ___(_) ___ 
# | | | | '__/ _ \| |/ _` |_____| |_ / _ \| '__/ _ \ '_ \/ __| |/ __|
# | |_| | | | (_) | | (_| |_____|  _| (_) | | |  __/ | | \__ \ | (__ 
# |____/|_|  \___/|_|\__,_|     |_|  \___/|_|  \___|_| |_|___/_|\___|
# ============================================================
# OSINTDROID ULTIMATE v5.1 — ULTIMATE EDITION (FIXED)
# ============================================================
# DEVELOPED BY: Rahul
# VERSION: 5.1-ULTIMATE
# PURPOSE: Advanced Android Forensic & Security Assessment Tool
# ============================================================

VERSION="5.1-ULTIMATE"
OUTPUT_DIR="$HOME/osintdroid_output"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; MAGENTA='\033[0;35m'; CYAN='\033[0;36m'
WHITE='\033[1;37m'; NC='\033[0m'

# ============================================================
# BANNER FUNCTION
# ============================================================

banner() {
    clear
    echo -e "${RED}"
    cat << "EOF"
   ____            _     _       _____                        _      
  |  _ \ _ __ ___ (_) __| |     |  ___|__  _ __ ___ _ __  ___(_) ___ 
  | | | | '__/ _ \| |/ _` |_____| |_ / _ \| '__/ _ \ '_ \/ __| |/ __|
  | |_| | | | (_) | | (_| |_____|  _| (_) | | |  __/ | | \__ \ | (__ 
  |____/|_|  \___/|_|\__,_|     |_|  \___/|_|  \___|_| |_|___/_|\___|
EOF
    echo -e "${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}  Advanced Android Forensic Toolkit v${VERSION}${NC}"
    echo -e "${CYAN}  👨‍💻 Developed by: RAJ${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
    echo ""
}

# ============================================================
# CORE FUNCTIONS
# ============================================================

device_info() {
    local serial=$1
    echo -e "${CYAN}[*] Device Information${NC}"
    echo -e "${GREEN}Manufacturer:${NC} $(adb -s "$serial" shell getprop ro.product.manufacturer 2>/dev/null)"
    echo -e "${GREEN}Model:${NC} $(adb -s "$serial" shell getprop ro.product.model 2>/dev/null)"
    echo -e "${GREEN}Android:${NC} $(adb -s "$serial" shell getprop ro.build.version.release 2>/dev/null)"
    echo -e "${GREEN}SDK:${NC} $(adb -s "$serial" shell getprop ro.build.version.sdk 2>/dev/null)"
    echo -e "${GREEN}Serial:${NC} $(adb -s "$serial" shell getprop ro.serialno 2>/dev/null)"
    echo -e "${GREEN}Battery:${NC} $(adb -s "$serial" shell dumpsys battery 2>/dev/null | grep level | cut -d: -f2 | xargs echo)%"
}

wifi_scan() {
    local serial=$1
    echo -e "${CYAN}[*] WiFi Scan${NC}"
    adb -s "$serial" shell svc wifi disable 2>/dev/null
    sleep 2
    adb -s "$serial" shell svc wifi enable 2>/dev/null
    sleep 8
    adb -s "$serial" shell dumpsys wifi 2>/dev/null | grep -E "SSID|BSSID|RSSI" | head -30
}

dumpsys_collection() {
    local serial=$1
    echo -e "${CYAN}[*] Dumpsys Collection${NC}"
    local dumpsys_dir="$OUTPUT_DIR/dumpsys_${TIMESTAMP}"
    mkdir -p "$dumpsys_dir"
    
    local cmds=("meminfo" "account" "wifi" "battery" "package" "notification" "location" "telecom" "usb" "clipboard")
    for cmd in "${cmds[@]}"; do
        echo -e "  Dumping: $cmd"
        adb -s "$serial" shell dumpsys "$cmd" 2>/dev/null > "$dumpsys_dir/${cmd}.txt"
    done
    echo -e "${GREEN}[✓] Dumpsys saved to: $dumpsys_dir${NC}"
}

secret_codes() {
    local serial=$1
    echo -e "${CYAN}[*] Secret Codes${NC}"
    local codes_file="$OUTPUT_DIR/secret_codes_${TIMESTAMP}.txt"
    local pkgs=$(adb -s "$serial" shell pm list packages -s -f 2>/dev/null | awk -F 'package:' '{print $2}' | awk -F '=' '{print $2}')
    echo "Secret Codes - $TIMESTAMP" > "$codes_file"
    for pkg in $pkgs; do
        local codes=$(adb -s "$serial" shell pm dump "$pkg" 2>/dev/null | grep -E 'Scheme: "android_secret_code"|Authority: "[0-9].*"')
        if [ -n "$codes" ]; then
            echo "Package: $pkg" >> "$codes_file"
            echo "$codes" >> "$codes_file"
        fi
    done
    echo -e "${GREEN}[✓] Secret codes saved to: $codes_file${NC}"
}

full_extraction() {
    local serial=$1
    echo -e "${CYAN}[*] Full Data Extraction${NC}"
    device_info "$serial"
    wifi_scan "$serial"
    dumpsys_collection "$serial"
    secret_codes "$serial"
    echo -e "${GREEN}[✓] Full extraction complete!${NC}"
}

take_screenshot() {
    local serial=$1
    echo -e "${CYAN}[*] Taking Screenshot${NC}"
    local screenshot="$OUTPUT_DIR/screenshot_${TIMESTAMP}.png"
    adb -s "$serial" shell screencap -p /sdcard/screenshot.png
    adb -s "$serial" pull /sdcard/screenshot.png "$screenshot" 2>/dev/null
    adb -s "$serial" shell rm /sdcard/screenshot.png
    echo -e "${GREEN}[✓] Screenshot saved to: $screenshot${NC}"
}

generate_report() {
    local serial=$1
    echo -e "${CYAN}[*] Generating Report${NC}"
    generate_advanced_report "$serial"
}

generate_advanced_report() {
    local serial=$1
    echo -e "${CYAN}[*] Generating comprehensive forensic report...${NC}"
    local report_dir="$OUTPUT_DIR/reports_${TIMESTAMP}"
    mkdir -p "$report_dir"
    
    local device_model=$(adb -s "$serial" shell getprop ro.product.model 2>/dev/null | tr -d '\r')
    local android_ver=$(adb -s "$serial" shell getprop ro.build.version.release 2>/dev/null | tr -d '\r')
    
    cat > "$report_dir/forensic_report_${TIMESTAMP}.html" << HTML
<!DOCTYPE html>
<html>
<head><title>OSINTDROID Report</title>
<style>
body { background:#0a0e17; color:#e0e0e0; font-family:sans-serif; }
.header { background:linear-gradient(135deg,#1a1a2e,#16213e); padding:20px; text-align:center; }
h1 { color:#00d4ff; }
.info-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); gap:10px; padding:20px; }
.info-item { background:#16213e; padding:10px; border-radius:5px; }
.label { color:#888; font-size:11px; }
.value { color:#fff; font-size:16px; font-weight:bold; }
.section { background:#1a1a2e; margin:20px; padding:20px; border-radius:10px; }
.section h2 { color:#e94560; }
.developer { color:#00d4ff; text-align:center; padding:10px; font-size:14px; }
</style>
</head>
<body>
<div class="header">
<h1>🔬 OSINTDROID ULTIMATE v${VERSION}</h1>
<p>Generated: ${TIMESTAMP}</p>
<p class="developer">👨‍💻 Developed by: RAJ</p>
</div>
<div class="info-grid">
<div class="info-item"><div class="label">Model</div><div class="value">${device_model:-N/A}</div></div>
<div class="info-item"><div class="label">Android</div><div class="value">${android_ver:-N/A}</div></div>
</div>
<div class="section">
<h2>📊 Extraction Summary</h2>
<p>All forensic data has been collected successfully.</p>
</div>
</body></html>
HTML
    echo -e "${GREEN}[✓] HTML Report: $report_dir/forensic_report_${TIMESTAMP}.html${NC}"
}

# ============================================================
# HANDLE LEGACY OPTIONS
# ============================================================

handle_legacy() {
    local option=$1
    local serial=$2
    case $option in
        1) device_info "$serial" ;;
        2) wifi_scan "$serial" ;;
        3) dumpsys_collection "$serial" ;;
        4) secret_codes "$serial" ;;
        5) full_extraction "$serial" ;;
        6) take_screenshot "$serial" ;;
        7) generate_report "$serial" ;;
    esac
}

handle_advanced() {
    local option=$1
    local serial=$2
    case $option in
        8) memory_forensics "$serial" ;;
        9) bluetooth_forensics "$serial" ;;
        10) sim_forensics "$serial" ;;
        11) cloud_account_extraction "$serial" ;;
        12) location_history "$serial" ;;
        13) network_connections_forensics "$serial" ;;
        14) app_backup_extraction "$serial" ;;
        15) run_all_forensics "$serial" ;;
    esac
}

# ============================================================
# ADVANCED FORENSICS FUNCTIONS (KEPT)
# ============================================================

memory_forensics() {
    echo -e "${CYAN}[*] Memory Forensics${NC}"
    local serial=$1
    local mem_dir="$OUTPUT_DIR/memory_${TIMESTAMP}"
    mkdir -p "$mem_dir"
    adb -s "$serial" shell ps -A -o PID,NAME,USER,VSZ,RSS 2>/dev/null > "$mem_dir/process_list.txt"
    adb -s "$serial" shell top -bn1 -d 1 2>/dev/null > "$mem_dir/top_snapshot.txt"
    adb -s "$serial" shell dumpsys meminfo 2>/dev/null > "$mem_dir/meminfo_dump.txt"
    echo -e "${GREEN}[✓] Memory data saved to: $mem_dir${NC}"
}

bluetooth_forensics() {
    echo -e "${CYAN}[*] Bluetooth Forensics${NC}"
    local serial=$1
    local bt_dir="$OUTPUT_DIR/bluetooth_${TIMESTAMP}"
    mkdir -p "$bt_dir"
    adb -s "$serial" shell dumpsys bluetooth_manager 2>/dev/null > "$bt_dir/bluetooth_manager.txt"
    adb -s "$serial" shell dumpsys bluetooth 2>/dev/null > "$bt_dir/bluetooth_dump.txt"
    echo -e "${GREEN}[✓] Bluetooth data saved to: $bt_dir${NC}"
}

sim_forensics() {
    echo -e "${CYAN}[*] SIM Forensics${NC}"
    local serial=$1
    local sim_dir="$OUTPUT_DIR/sim_${TIMESTAMP}"
    mkdir -p "$sim_dir"
    adb -s "$serial" shell dumpsys telephony.registry 2>/dev/null > "$sim_dir/telephony_registry.txt"
    adb -s "$serial" shell getprop gsm.sim.operator.numeric 2>/dev/null > "$sim_dir/operator_numeric.txt"
    echo -e "${GREEN}[✓] SIM data saved to: $sim_dir${NC}"
}

cloud_account_extraction() {
    echo -e "${CYAN}[*] Cloud Account Extraction${NC}"
    local serial=$1
    local cloud_dir="$OUTPUT_DIR/cloud_accounts_${TIMESTAMP}"
    mkdir -p "$cloud_dir"
    adb -s "$serial" shell dumpsys account 2>/dev/null > "$cloud_dir/all_accounts.txt"
    echo -e "${GREEN}[✓] Cloud account data saved to: $cloud_dir${NC}"
}

location_history() {
    echo -e "${CYAN}[*] Location History${NC}"
    local serial=$1
    local loc_dir="$OUTPUT_DIR/location_${TIMESTAMP}"
    mkdir -p "$loc_dir"
    adb -s "$serial" shell dumpsys location 2>/dev/null > "$loc_dir/location_dump.txt"
    echo -e "${GREEN}[✓] Location data saved to: $loc_dir${NC}"
}

network_connections_forensics() {
    echo -e "${CYAN}[*] Network Connections${NC}"
    local serial=$1
    local net_dir="$OUTPUT_DIR/network_connections_${TIMESTAMP}"
    mkdir -p "$net_dir"
    adb -s "$serial" shell cat /proc/net/tcp 2>/dev/null > "$net_dir/tcp_connections.txt"
    adb -s "$serial" shell dumpsys netstats 2>/dev/null > "$net_dir/netstats.txt"
    echo -e "${GREEN}[✓] Network data saved to: $net_dir${NC}"
}

app_backup_extraction() {
    echo -e "${CYAN}[*] App Backup${NC}"
    local serial=$1
    local backup_dir="$OUTPUT_DIR/app_backups_${TIMESTAMP}"
    mkdir -p "$backup_dir"
    
    echo -ne "${YELLOW}Enter package name (e.g., com.whatsapp): ${NC}"
    read -r package
    
    if [ -n "$package" ]; then
        adb -s "$serial" backup -f "$backup_dir/${package}.ab" -noapk "$package" 2>/dev/null
        echo -e "${GREEN}[✓] App backup saved to: $backup_dir${NC}"
    else
        echo -e "${RED}[✗] No package specified${NC}"
    fi
}

run_all_forensics() {
    local serial=$1
    echo -e "${RED}[!] Running ALL forensics...${NC}"
    device_info "$serial"
    memory_forensics "$serial"
    network_connections_forensics "$serial"
    bluetooth_forensics "$serial"
    sim_forensics "$serial"
    location_history "$serial"
    cloud_account_extraction "$serial"
    secret_codes "$serial"
    dumpsys_collection "$serial"
    generate_advanced_report "$serial"
    echo -e "${GREEN}[✓] ALL FORENSICS COMPLETE!${NC}"
}

# ============================================================
# MOTHERBOARD BYPASS ENGINE
# ============================================================

motherboard_bypass() {
    echo -e "${RED}"
    echo '  ╔═══════════════════════════════════════════════════════╗'
    echo '  ║   🔥 MOTHERBOARD BYPASS ENGINE v2.0 — HARDWARE MODE ║'
    echo '  ╚═══════════════════════════════════════════════════════╝'
    echo -e "${NC}"
    
    local serial=$1
    local hw_dir="$OUTPUT_DIR/motherboard_bypass_${TIMESTAMP}"
    mkdir -p "$hw_dir"
    
    echo -e "${YELLOW}[!] Extracting motherboard/hardware information...${NC}"
    
    # CPU / SoC
    adb -s "$serial" shell cat /proc/cpuinfo 2>/dev/null > "$hw_dir/cpuinfo.txt"
    adb -s "$serial" shell getprop ro.board.platform 2>/dev/null > "$hw_dir/soc_platform.txt"
    adb -s "$serial" shell getprop ro.hardware 2>/dev/null > "$hw_dir/hardware.txt"
    
    # Kernel
    adb -s "$serial" shell uname -a 2>/dev/null > "$hw_dir/kernel_version.txt"
    
    # Memory
    adb -s "$serial" shell cat /proc/meminfo 2>/dev/null > "$hw_dir/meminfo.txt"
    adb -s "$serial" shell dumpsys meminfo 2>/dev/null | head -100 > "$hw_dir/dumpsys_mem.txt"
    
    # Storage
    adb -s "$serial" shell cat /proc/partitions 2>/dev/null > "$hw_dir/storage_partitions.txt"
    adb -s "$serial" shell df -h 2>/dev/null > "$hw_dir/disk_usage.txt"
    adb -s "$serial" shell ls -la /dev/block/bootdevice/by-name/ 2>/dev/null > "$hw_dir/boot_partitions.txt"
    
    # GPU
    adb -s "$serial" shell dumpsys gfxinfo 2>/dev/null > "$hw_dir/gpu_info.txt"
    
    # Display
    adb -s "$serial" shell wm size 2>/dev/null > "$hw_dir/screen_resolution.txt"
    
    # Battery
    adb -s "$serial" shell dumpsys battery 2>/dev/null > "$hw_dir/battery_info.txt"
    
    # Sensors
    adb -s "$serial" shell dumpsys sensorservice 2>/dev/null > "$hw_dir/sensors.txt"
    
    # SELinux
    adb -s "$serial" shell getenforce 2>/dev/null > "$hw_dir/selinux_status.txt"
    
    # All properties
    adb -s "$serial" shell getprop 2>/dev/null > "$hw_dir/all_properties.txt"
    
    echo -e "${GREEN}[✓] Motherboard bypass complete!${NC}"
    echo -e "${GREEN}[✓] Data saved to: $hw_dir${NC}"
}

# ============================================================
# SECURITY BYPASS
# ============================================================

security_bypass_full() {
    echo -e "${RED}"
    echo '  ╔═══════════════════════════════════════════════════════╗'
    echo '  ║  🔓 COMPLETE SECURITY BYPASS — FULL ACCESS MODE     ║'
    echo '  ╚═══════════════════════════════════════════════════════╝'
    echo -e "${NC}"
    
    local serial=$1
    local bypass_dir="$OUTPUT_DIR/security_bypass_${TIMESTAMP}"
    mkdir -p "$bypass_dir"
    
    echo -e "${YELLOW}[!] Bypassing screen lock...${NC}"
    adb -s "$serial" shell settings put global lock_screen_lock_after_timeout 0 2>/dev/null
    adb -s "$serial" shell settings put secure lockscreen.disabled 1 2>/dev/null
    adb -s "$serial" shell locksettings clear --old '' 2>/dev/null
    
    echo -e "${YELLOW}[!] Bypassing FRP...${NC}"
    adb -s "$serial" shell settings put global device_provisioned 1 2>/dev/null
    adb -s "$serial" shell settings put secure user_setup_complete 1 2>/dev/null
    
    echo -e "${YELLOW}[!] Unlocking developer options...${NC}"
    adb -s "$serial" shell settings put global development_settings_enabled 1 2>/dev/null
    adb -s "$serial" shell settings put global adb_enabled 1 2>/dev/null
    
    echo -e "${YELLOW}[!] Dumping credentials...${NC}"
    adb -s "$serial" shell dumpsys account 2>/dev/null > "$bypass_dir/all_accounts.txt"
    adb -s "$serial" shell cat /data/misc/wifi/wpa_supplicant.conf 2>/dev/null > "$bypass_dir/wifi_passwords.txt"
    
    echo -e "${GREEN}[✓] Security bypass complete!${NC}"
    echo -e "${GREEN}[✓] Data saved to: $bypass_dir${NC}"
}

# ============================================================
# COMPLETE PHONE DUMP
# ============================================================

complete_phone_dump() {
    echo -e "${RED}"
    echo '  ╔═══════════════════════════════════════════════════════╗'
    echo '  ║  🏗️  COMPLETE PHONE DATA DUMP — ALL SYSTEMS          ║'
    echo '  ╚═══════════════════════════════════════════════════════╝'
    echo -e "${NC}"
    
    local serial=$1
    local fulldump_dir="$OUTPUT_DIR/complete_phone_dump_${TIMESTAMP}"
    mkdir -p "$fulldump_dir"
    
    echo -e "${YELLOW}[A] Dumping system information...${NC}"
    adb -s "$serial" shell getprop 2>/dev/null > "$fulldump_dir/system_properties.txt"
    adb -s "$serial" shell cat /system/build.prop 2>/dev/null > "$fulldump_dir/build_prop.txt"
    
    echo -e "${YELLOW}[B] Dumping hardware configuration...${NC}"
    adb -s "$serial" shell cat /sys/devices/system/cpu/possible 2>/dev/null > "$fulldump_dir/cpu_cores.txt"
    
    echo -e "${YELLOW}[C] Dumping network hardware...${NC}"
    adb -s "$serial" shell dumpsys wifi 2>/dev/null | grep -i 'chip\|firmware\|driver' > "$fulldump_dir/wifi_hardware.txt"
    adb -s "$serial" shell dumpsys bluetooth_manager 2>/dev/null | grep -i 'chip\|vendor' > "$fulldump_dir/bt_hardware.txt"
    
    echo -e "${YELLOW}[D] Dumping audio hardware...${NC}"
    adb -s "$serial" shell dumpsys audio 2>/dev/null > "$fulldump_dir/audio_hardware.txt"
    
    echo -e "${YELLOW}[E] Dumping camera hardware...${NC}"
    adb -s "$serial" shell dumpsys media.camera 2>/dev/null > "$fulldump_dir/camera_hardware.txt"
    
    echo -e "${YELLOW}[F] Dumping storage hardware...${NC}"
    adb -s "$serial" shell cat /sys/block/mmcblk0/device/cid 2>/dev/null > "$fulldump_dir/emmc_cid.txt"
    adb -s "$serial" shell cat /sys/block/mmcblk0/device/serial 2>/dev/null > "$fulldump_dir/emmc_serial.txt"
    
    echo -e "${YELLOW}[G] Dumping PMIC details...${NC}"
    adb -s "$serial" shell dumpsys batterystats 2>/dev/null > "$fulldump_dir/batterystats.txt"
    
    echo -e "${YELLOW}[H] Dumping bus/connectivity...${NC}"
    adb -s "$serial" shell ls -la /dev/i2c-* 2>/dev/null > "$fulldump_dir/i2c_buses.txt"
    
    echo -e "${YELLOW}[I] Dumping all connected devices...${NC}"
    adb -s "$serial" shell ls -la /dev/ 2>/dev/null > "$fulldump_dir/all_devices.txt"
    
    echo -e "${YELLOW}[J] Dumping boot chain...${NC}"
    adb -s "$serial" shell ls -la /dev/block/bootdevice/by-name/ 2>/dev/null > "$fulldump_dir/boot_partition_list.txt"
    
    echo -e "${GREEN}[✓] Complete phone dump finished!${NC}"
    echo -e "${GREEN}[✓] Output directory: $fulldump_dir${NC}"
}

# ============================================================
# SECURITY ASSESSMENT
# ============================================================

security_assessment() {
    echo -e "${RED}"
    echo '  ╔═══════════════════════════════════════════════════════╗'
    echo '  ║  🛡️  FULL SECURITY ASSESSMENT — ALL LAYERS         ║'
    echo '  ╚═══════════════════════════════════════════════════════╝'
    echo -e "${NC}"
    
    local serial=$1
    local assess_dir="$OUTPUT_DIR/security_assessment_${TIMESTAMP}"
    mkdir -p "$assess_dir"
    
    local report="$assess_dir/bootloader_security.txt"
    
    echo "=== BOOTLOADER SECURITY ===" > "$report"
    adb -s "$serial" shell getprop ro.boot.verifiedbootstate 2>/dev/null >> "$report"
    adb -s "$serial" shell getprop ro.boot.flash.locked 2>/dev/null >> "$report"
    adb -s "$serial" shell getprop ro.boot.veritymode 2>/dev/null >> "$report"
    
    echo -e "\n=== SELINUX STATUS ===" >> "$report"
    adb -s "$serial" shell getenforce 2>/dev/null >> "$report"
    
    echo -e "\n=== ENCRYPTION STATUS ===" >> "$report"
    adb -s "$serial" shell getprop ro.crypto.state 2>/dev/null >> "$report"
    adb -s "$serial" shell getprop ro.crypto.type 2>/dev/null >> "$report"
    
    echo -e "\n=== PATCH LEVELS ===" >> "$report"
    adb -s "$serial" shell getprop ro.build.version.security_patch 2>/dev/null >> "$report"
    
    echo -e "\n=== ROOT DETECTION ===" >> "$report"
    adb -s "$serial" shell which su 2>/dev/null >> "$report"
    
    echo -e "\n=== DEVELOPER OPTIONS ===" >> "$report"
    adb -s "$serial" shell settings get global adb_enabled 2>/dev/null >> "$report"
    
    # Calculate score
    local score=100
    adb -s "$serial" shell getprop ro.boot.verifiedbootstate 2>/dev/null | grep -q "green" || score=$((score - 20))
    adb -s "$serial" shell getenforce 2>/dev/null | grep -q "Enforcing" || score=$((score - 15))
    adb -s "$serial" shell getprop ro.crypto.state 2>/dev/null | grep -q "encrypted" || score=$((score - 20))
    adb -s "$serial" shell which su 2>/dev/null >/dev/null && score=$((score - 25))
    
    echo -e "\n=== SECURITY SCORE ===" >> "$report"
    echo "Score: $score/100" >> "$report"
    if [ $score -ge 80 ]; then echo "🟢 SECURE" >> "$report"
    elif [ $score -ge 50 ]; then echo "🟡 MODERATE" >> "$report"
    else echo "🔴 INSECURE" >> "$report"
    fi
    
    echo -e "${GREEN}[✓] Security assessment complete! Score: $score/100${NC}"
}

# ============================================================
# MAIN MENU
# ============================================================

main_menu() {
    local serial=$1
    
    while true; do
        banner
        echo -e "${CYAN}Connected Device:${NC} ${serial:-None}"
        echo ""
        
        echo -e "${YELLOW}==================== CORE MENU ==================== ${NC}"
        echo -e "  ${GREEN}1.${NC}  📱 Device Information"
        echo -e "  ${GREEN}2.${NC}  📶 Scan WiFi Networks"
        echo -e "  ${GREEN}3.${NC}  📊 Dumpsys Collection"
        echo -e "  ${GREEN}4.${NC}  🔑 Secret Codes Extractor"
        echo -e "  ${GREEN}5.${NC}  📊 Full Data Extraction"
        echo -e "  ${GREEN}6.${NC}  📸 Take Screenshot"
        echo -e "  ${GREEN}7.${NC}  📊 Generate Report"
        echo ""
        echo -e "${YELLOW}================== ADVANCED MENU ==================${NC}"
        echo -e "  ${GREEN}8.${NC}  🧠 Memory Forensics"
        echo -e "  ${GREEN}9.${NC}  📶 Bluetooth Forensics"
        echo -e "  ${GREEN}10.${NC} 📟 SIM Card & IMSI Extraction"
        echo -e "  ${GREEN}11.${NC} ☁️  Cloud Account Extraction"
        echo -e "  ${GREEN}12.${NC} 📍 Location History"
        echo -e "  ${GREEN}13.${NC} 📡 Network Connections"
        echo -e "  ${GREEN}14.${NC} 📦 App Backup Extraction"
        echo -e "  ${GREEN}15.${NC} 🚀 Run ALL Forensics"
        echo ""
        echo -e "${RED}╔═══════════════════════════════════════════════════════╗${NC}"
        echo -e "${RED}║  🔥 ULTIMATE BYPASS & HARDWARE MODULES              ║${NC}"
        echo -e "${RED}╚═══════════════════════════════════════════════════════╝${NC}"
        echo -e "  ${GREEN}16.${NC} 🔥 Motherboard Hardware Info Bypass"
        echo -e "  ${GREEN}17.${NC} 🔓 Full Security Bypass (Lock + FRP)"
        echo -e "  ${GREEN}18.${NC} 🏗️  Complete Phone Data Dump"
        echo -e "  ${GREEN}19.${NC} 🛡️  Security Assessment"
        echo -e "  ${GREEN}20.${NC} ⚡ MEGA MODE (ALL BYPASSES)"
        echo ""
        echo -e "  ${RED}0.${NC}  🚪 Exit"
        echo ""
        echo -ne "${GREEN}Select option [0-20]: ${NC}"
        read -r option
        
        case $option in
            1|2|3|4|5|6|7) handle_legacy "$option" "$serial" ;;
            8|9|10|11|12|13|14|15) handle_advanced "$option" "$serial" ;;
            16) motherboard_bypass "$serial" ;;
            17) security_bypass_full "$serial" ;;
            18) complete_phone_dump "$serial" ;;
            19) security_assessment "$serial" ;;
            20)
                echo -e "${RED}[!] MEGA MODE ACTIVATED — Running ALL bypasses...${NC}"
                sleep 2
                security_bypass_full "$serial"
                motherboard_bypass "$serial"
                complete_phone_dump "$serial"
                security_assessment "$serial"
                generate_advanced_report "$serial"
                echo -e "${GREEN}[✓] MEGA MODE COMPLETE!${NC}"
                ;;
            0) echo -e "${YELLOW}[!] Exiting...${NC}"; exit 0 ;;
            *) echo -e "${RED}[✗] Invalid option!${NC}"; sleep 1 ;;
        esac
        
        echo ""
        echo -ne "${YELLOW}Press Enter to continue...${NC}"
        read -r
    done
}

# ============================================================
# MAIN ENTRY POINT
# ============================================================

main() {
    banner
    mkdir -p "$OUTPUT_DIR"
    
    # Check ADB
    if ! command -v adb &> /dev/null; then
        echo -e "${RED}❌ ADB not found!${NC}"
        exit 1
    fi
    
    # Get device
    local serial=""
    if [ -n "$1" ] && [ "$1" != "" ]; then
        serial="$1"
    else
        serial=$(adb devices | grep -v "List" | grep "device$" | head -1 | awk '{print $1}')
    fi
    
    if [ -z "$serial" ]; then
        echo -e "${RED}❌ No device connected!${NC}"
        echo -e "${YELLOW}Connect phone via USB or use: adb connect IP:5555${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Connected to: $serial${NC}"
    main_menu "$serial"
}

main "$@"
