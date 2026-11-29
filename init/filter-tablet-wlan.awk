# WLAN is loaded by vendor_modprobe.sh before the tablet's boot trigger.
$0 == "    #Load WLAN driver" { next }

NF == 9 && $1 == "exec_background" && $2 == "u:r:vendor_modprobe:s0" &&
    $3 == "--" && $4 == "/vendor/bin/modprobe" && $5 == "-a" && $6 == "-d" &&
    $8 == "qca_cld3_wlan" && $9 == "qca_cld3_qca6390" &&
    ($7 == "/vendor/lib/modules/" || $7 == "/vendor/lib/modules/5.4-gki") {
    removed[$7]++
    next
}

{ print }

END {
    if (removed["/vendor/lib/modules/"] != 1 ||
        removed["/vendor/lib/modules/5.4-gki"] != 1) {
        print "Expected exactly two late WLAN modprobe commands" > "/dev/stderr"
        exit 1
    }
}
