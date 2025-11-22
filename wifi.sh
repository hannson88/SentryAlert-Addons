bt_wifi_init()
{
    # GPIO2_2, used as uart for 4G
    bspmm 0x10260008 0x1200
    echo 18 > /sys/class/gpio/export
    echo out > /sys/class/gpio/gpio18/direction
    echo 0 > /sys/class/gpio/gpio18/value
    sleep 0.1
    echo 1 > /sys/class/gpio/gpio18/value

    # GPIO4_3
    bspmm 0x10260054 0x1103 > /dev/null
    echo 35 > /sys/class/gpio/export
    echo out > /sys/class/gpio/gpio35/direction
    echo 0 > /sys/class/gpio/gpio35/value
    sleep 0.1
    echo 1 > /sys/class/gpio/gpio35/value

    echo "detect" > /proc/mmc1/status
    sleep 0.1

    insmod /yc300/app/ko/aic8800_bsp.ko
    insmod /yc300/app/ko/aic8800_btlpm.ko
    bspmm 0x102600B0 0x1101
    insmod /yc300/app/ko/aic8800_fdrv.ko
    bspmm 0x102600B0 0x1101
    insmod /yc300/app/ko/aic8800_fdrv.ko

    # uart1 for bluetootch
    bspmm 0x0102600d8 0x1301 > /dev/null
    bspmm 0x0102600dc 0x1201 > /dev/null
    bspmm 0x0102600e0 0x1201 > /dev/null
    bspmm 0x0102600e4 0x1201 > /dev/null
    bspmm 0x011041030 0xc301 > /dev/null

    mkdir -p /dev/socket
    /usr/local/bin/gocsdk > /dev/null &

    ifconfig lo up
    ifconfig wlan0 up
    ifconfig wlan0 192.168.2.1 netmask 255.255.255.0
    telnetd

    /usr/local/bin/hostapd -B /etc/hostapd.conf > /dev/null &
    touch /data/udhcpd.leases
    udhcpd -f /etc/udhcpd.conf > /dev/null &
    source /etc/linksdkenv > /dev/null
    /usr/local/bin/mdnsd > /dev/null &
}

bt_wifi_init
/usr/local/bin/sshd  -f /etc/sshd_config -h /etc/ssh/ssh_host_rsa_key
telnetd
