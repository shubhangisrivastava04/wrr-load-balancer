# NS2 Script: Weighted Round Robin Load Balancer with 100 Servers and Health Checkups

set ns [new Simulator]
set nf [open out.nam w]
$ns namtrace-all $nf
set tf [open out.tr w]
$ns trace-all $tf

# Create client and load balancer
set client [$ns node]
set lb [$ns node]

# Create 98 server nodes
for {set i 0} {$i < 98} {incr i} {
    set server($i) [$ns node]
    $ns duplex-link $lb $server($i) 1Mb 10ms DropTail
}

# Link client to load balancer
$ns duplex-link $client $lb 1Mb 10ms DropTail

# Create individual TCP and FTP agents for each server with WRR distribution
set time 1.0
#set weights {1 2 3 1 1 2 1 3 2 1 1 2 1 3 1 1 2 1 1 1 2 3 2 1 1 2 1 1 3 1 2 1 1 1 2 1 3 2 1 1 2 1 3 2 1 1 1 2 1 3 1 1 2 3 2 1 1 1 2 1 3 2 1 1 1 3 2 1 2 1 1 3 1 2 1 1 3 1 2 1 1 2 1 3 2 1 1 2 1 3 2 1 1 2 1 3 2 1}
set weights [list]
for {set i 0} {$i < 100} {incr i} {
    lappend weights [expr {1 + int(rand() * 3)}]
}


for {set i 0} {$i < 98} {incr i} {
    set tcp($i) [new Agent/TCP]
    set sink($i) [new Agent/TCPSink]
    set ftp($i) [new Application/FTP]

    $ns attach-agent $client $tcp($i)
    $ns attach-agent $server($i) $sink($i)
    $ns connect $tcp($i) $sink($i)
    $ftp($i) attach-agent $tcp($i)

    # Allocate FTP sessions based on weights
    set weight [lindex $weights $i]
    for {set k 0} {$k < $weight} {incr k} {
        set stime [expr {$time + $k * 15.0}]
        set etime [expr {$stime + 5.0}]
        $ns at $stime "$ftp($i) start"
        $ns at $etime "$ftp($i) stop"
    }
}

# Safe detach and attach procedures
proc safe_detach {ns node sink} {
    catch { $ns detach-agent $node $sink }
}

proc safe_attach {ns node sink} {
    catch { $ns attach-agent $node $sink }
}

# Simulate multiple random server failures and recoveries
 for {set i 0} {$i < 5} {incr i} {
    set sid [expr {2 + int(rand() * 96)}] ;# Random server ID between 2 and 97
    set down_time [expr {30 + $i * 5}]    ;# Staggered start time
    set up_time [expr {$down_time + 10}]  ;# Recovery 10 seconds later
#    puts "Simulating failure for server $sid at $down_time and recovery at $up_time"
    $ns at $down_time "safe_detach $ns $lb \$sink($sid)"
    $ns at $up_time "safe_attach $ns $lb \$sink($sid)"
 }

# Finish procedure
$ns at 100.0 "finish"
proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam out.nam &
    exit 0
}

$ns run
