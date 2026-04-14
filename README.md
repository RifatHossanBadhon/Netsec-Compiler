# NetSec Policy Compiler (NSPC)
### Compiler Design Lab Project

A domain-specific language (DSL) compiler that translates high-level network security policy scripts into executable Linux shell commands (`nmap` and `iptables`).

---

## Project Structure

```
netsec-compiler/
├── src/
│   ├── netsec.l       ← Lex: Lexical Analyzer (tokenizer)
│   └── netsec.y       ← Yacc/Bison: Grammar + Semantic Actions
├── Makefile
├── rules.nsp          ← Example policy file (input)
└── README.md
```

---

## Build & Run

```bash
# 1. Compile the compiler
make

# 2. Write your policy file (rules.nsp)
# 3. Run the compiler
./nspc rules.nsp

# 4. Execute the generated script (requires root for iptables)
sudo bash execute_policy.sh
```

---

## Policy Language (NSP)

### SCAN Rules → translated to `nmap`

| Syntax | Generated Command |
|--------|-------------------|
| `SCAN TARGET <ip> PORT <ports> WITH SYN_STEALTH` | `nmap -sS -p <ports> <ip>` |
| `SCAN TARGET <ip> PORT <ports> WITH VULN_SCAN` | `nmap --script vuln -p <ports> <ip>` |
| `SCAN TARGET <ip> PORT <ports> WITH OS_DETECT` | `nmap -O -p <ports> <ip>` |
| `SCAN TARGET <ip> PORT <ports> WITH PING_SCAN` | `nmap -sn <ip>` |

### FIREWALL Rules → translated to `iptables`

| Syntax | Generated Command |
|--------|-------------------|
| `BLOCK INBOUND FROM <ip> PROTOCOL TCP PORT <port>` | `iptables -A INPUT -p tcp -s <ip> --dport <port> -j DROP` |
| `ALLOW OUTBOUND TO <ip> PROTOCOL UDP PORT <port>` | `iptables -A OUTPUT -p udp -d <ip> --dport <port> -j ACCEPT` |

### Example Policy File (`rules.nsp`)

```text
# Scanning rules
SCAN TARGET 192.168.1.100 PORT 80,443 WITH SYN_STEALTH
SCAN TARGET 10.0.0.0/24 PORT 22 WITH VULN_SCAN

# Firewall rules
BLOCK INBOUND FROM 10.0.0.5 PROTOCOL UDP PORT 53
ALLOW OUTBOUND TO 8.8.8.8 PROTOCOL TCP PORT 443
```

---

## Error Detection

The compiler catches errors before execution:

```
# Invalid IP (octet > 255)
SCAN TARGET 192.168.1.999 PORT 80 WITH SYN_STEALTH
→ Line 1 Error: Invalid IP Address format (192.168.1.999). Octets cannot exceed 255.

# Wrong protocol
BLOCK INBOUND FROM 10.0.0.5 PROTOCOL HTTP PORT 53
→ Line 1 Syntax Error: Expected network protocol (TCP/UDP/ICMP), got HTTP.
```

---

## Compiler Pipeline

```
Input (.nsp) → [Lex] → Tokens → [Yacc/Bison] → Parse Tree → [Semantic Actions] → Bash Script
```

### Phase 1 — Lexical Analysis (netsec.l)
- Regex patterns match keywords, IPs, CIDRs, port lists
- IP octets validated (0–255) at tokenization time
- Returns tokens: T_SCAN, T_IP_ADDR, T_CIDR, T_PORT_LIST, etc.

### Phase 2 — Syntax Analysis (netsec.y)
- BNF grammar validates token sequences
- Catches wrong keyword order or unsupported protocols
- Reports line numbers in all error messages

### Phase 3 — Code Generation (Semantic Actions in netsec.y)
- Maps DSL keywords to tool flags (SYN_STEALTH → `-sS`, BLOCK → `-j DROP`)
- Writes syntactically correct shell commands to `execute_policy.sh`

---

## Dependencies

- `flex` — Lexical analyzer generator
- `bison` — Parser generator (Yacc-compatible)
- `gcc` — C compiler
- `nmap`, `iptables` — Required at runtime to execute the output script
