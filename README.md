# Weighted Round Robin Load Balancer with Health Monitoring using NS2

A network simulation project built using NS2 that demonstrates a Weighted Round Robin (WRR) load balancing mechanism with basic server health monitoring and failover behaviour.

The simulation distributes TCP traffic across multiple backend servers using weighted scheduling and dynamically skips failed servers during runtime.

---

## Project Overview

This project simulates a client-server architecture consisting of:

- 1 Client Node
- 1 Load Balancer Node
- 3 Backend Servers

Traffic is distributed using a **Weighted Round Robin strategy** with weights:

| Server | Weight |
|--------|--------|
| Server 1 | 3 |
| Server 2 | 2 |
| Server 3 | 1 |

The simulation also demonstrates:
- Server failure handling
- Traffic rerouting
- Server recovery behaviour
- Packet analysis using AWK

---

## Network Topology

```text
Client ---> Load Balancer ---> Server 1
                           ---> Server 2
                           ---> Server 3
```

---

## Features

- Weighted Round Robin traffic scheduling
- TCP-based traffic simulation
- Server failure simulation
- Recovery and rerouting logic
- Trace file generation
- Packet analysis using AWK
- NAM visualisation support

---

## Technologies Used

- NS2
- TCL
- AWK
- TCP Networking
- Network Simulation

---

## File Structure

```bash
├── load_balancer.tcl          # Main simulation script
├── load_balancer_100.tcl      # Scaled topology version
├── analyze.awk                # Packet analysis script
└── README.md
```

---

## Simulation Logic

### Weighted Round Robin Scheduling

Traffic is distributed in a 3:2:1 ratio:

- Server 1 receives traffic three times
- Server 2 receives traffic two times
- Server 3 receives traffic one time

### Failure Simulation

Server 2 is intentionally skipped between:

```text
7.0s → 10.0s
```

to simulate server downtime/failure.

Traffic is redirected to available servers during this interval.

### Recovery

Server 2 resumes receiving traffic after recovery at:

```text
10.0s
```

---

# How to Run

## Step 1 — Install NS2

Install NS2 on Linux/WSL.

Check installation:

```bash
ns
```

If installed correctly, the NS2 prompt should appear.

---

## Step 2 — Clone Repository

```bash
git clone https://github.com/YOUR_USERNAME/weighted-round-robin-load-balancer.git
cd weighted-round-robin-load-balancer
```

---

## Step 3 — Run Simulation

```bash
ns load_balancer.tcl
```

This generates:

```text
out.tr    -> Trace file
out.nam   -> NAM visualisation file
```

---

## Step 4 — Open NAM Visualisation

```bash
nam out.nam
```

This displays:
- Network topology
- Packet flow
- Traffic distribution
- Server communication

---

## Step 5 — Analyse Packet Distribution

Run the AWK analysis script:

```bash
awk -f analyze.awk out.tr
```

Example Output:

```text
Server 1 packets: 18
Server 2 packets: 10
Server 3 packets: 6
```

This verifies the weighted traffic distribution behaviour.

---

## Scaled Simulation

The project also includes:

```bash
load_balancer_100.tcl
```

which scales the topology to support larger node configurations for testing traffic behaviour under heavier load conditions.

Run using:

```bash
ns load_balancer_100.tcl
```

---

## Output

The simulation produces:

- Trace files (`.tr`)
- NAM visualisations (`.nam`)
- Packet distribution statistics

---
