# Weighted Round Robin Load Balancer with Health Checkups in NS2

set ns [new Simulator]
set nf [open out.nam w]
$ns namtrace-all $nf
set tf [open out.tr w]
$ns trace-all $tf

# Create nodes
set client [$ns node]
set lb [$ns node]
set server1 [$ns node]
set server2 [$ns node]
set server3 [$ns node]

# Create links
$ns duplex-link $client $lb 1Mb 10ms DropTail
$ns duplex-link $lb $server1 1Mb 10ms DropTail
$ns duplex-link $lb $server2 1Mb 10ms DropTail
$ns duplex-link $lb $server3 1Mb 10ms DropTail

# Agents and traffic
set tcp0 [new Agent/TCP]
$ns attach-agent $client $tcp0

set sink1 [new Agent/TCPSink]
set sink2 [new Agent/TCPSink]
set sink3 [new Agent/TCPSink]

$ns attach-agent $server1 $sink1
$ns attach-agent $server2 $sink2
$ns attach-agent $server3 $sink3

# Traffic source
set ftp [new Application/FTP]
$ftp attach-agent $tcp0

# Function to connect and send
proc send_to_server {ns tcp sink time ftp} {
    $ns connect $tcp $sink
    $ns at $time "$ftp start"
}

# Weighted Round Robin Distribution (3:2:1)
send_to_server $ns $tcp0 $sink1 1.0 $ftp
$ns at 2.0 "$ftp stop"

send_to_server $ns $tcp0 $sink1 2.5 $ftp
$ns at 3.5 "$ftp stop"

send_to_server $ns $tcp0 $sink1 4.0 $ftp
$ns at 5.0 "$ftp stop"

# Simulate server2 active before failure
send_to_server $ns $tcp0 $sink2 5.5 $ftp
$ns at 6.5 "$ftp stop"

# Simulate server2 failure by skipping send between 7.0 - 10.0

# Now send to server3
send_to_server $ns $tcp0 $sink3 7.0 $ftp
$ns at 8.0 "$ftp stop"

# Simulate server2 recovery (we start using it again)
send_to_server $ns $tcp0 $sink2 10.0 $ftp
$ns at 11.0 "$ftp stop"

# Finish simulation
proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam out.nam &
    exit 0
}
$ns at 12.0 "finish"
$ns run

