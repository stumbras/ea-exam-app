/* ================= CompTIA lessons (Solving Life LLC, original wording) =================
   Short slide lessons for A+ Core 1 (17), A+ Core 2 (18), Network+ (19) and Security+ (20). Each unit's regex picks the
   matching practice questions for the quiz at the end. */
// ---- A+ Core 1 ----
U(17,"Mobile devices and laptops",/laptop|phone|tablet|mobile|NFC|Bluetooth|battery|screen|dock|OLED|backlight|antenna|sync/i,[
 {h:"Laptop repair basics",v:{k:"flow",r:["Power off and unplug; remove the battery first","Use ESD protection and track every screw","Replace the part (keyboard, RAM, SSD, screen, Wi-Fi card)","Reconnect, power on, test, then close the case"]},b:["Wi-Fi antennas run through the hinge into the lid; check them after a screen swap.","A dim screen with a faint image means a failed backlight."]},
 {h:"Connect and sync",v:{k:"cmp",a:["Short range",["Bluetooth: pair with a code","NFC: tap, a few centimeters","Tap-to-pay uses NFC"]],b:["Data and accounts",["Email and calendar sync (ActiveSync)","Cloud sync for photos and files","MDM pushes company profiles"]]},b:["A USB-C or Thunderbolt dock carries video, data, network and power over one cable."]},
 {h:"Display types",b:["LCD needs a backlight (IPS has good color and angles; TN is fast and cheap).","OLED pixels make their own light: true blacks, no backlight.","Touch input offset? Calibrate the digitizer before replacing it."]}
],1);
U(17,"Networking essentials for A+",/port|protocol|DHCP|DNS|Wi-Fi|802\.11|cable|router|switch|modem|ONT|T568|IP|subnet|VLAN|SOHO/i,[
 {h:"Ports to memorize",v:{k:"form",n:"Port sheet",s:"Default ports",r:[["1","FTP 20/21 · SSH/SFTP 22 · Telnet 23 · SMTP 25","file and remote"],["2","DNS 53 · DHCP 67/68 · HTTP 80 · HTTPS 443","core services"],["3","POP3 110 · IMAP 143 · SNMP 161/162 · LDAP 389","mail and management"],["4","SMB 445 · RDP 3389","Windows sharing and remote desktop",1]]}},
 {h:"Home and office network gear",v:{k:"cmp",a:["Brings the internet in",["Cable modem (coax)","DSL modem (phone line)","ONT (fiber)"]],b:["Moves traffic inside",["Switch: MAC addresses, one LAN","Router: between networks, NAT","Access point: Wi-Fi"]]},b:["T568B order: white-orange, orange, white-green, blue, white-blue, green, white-brown, brown."]},
 {h:"Addresses",b:["Private ranges: 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16.","169.254.x.x (APIPA) means the PC didn't get a DHCP lease.","Servers and printers need static addresses or DHCP reservations."]}
],2);
U(17,"Hardware and the troubleshooting method",/RAM|DDR|CPU|PSU|power supply|SSD|NVMe|M\.2|RAID|printer|BIOS|UEFI|POST|beep|troubleshoot/i,[
 {h:"The six-step method",v:{k:"flow",r:["Identify the problem (ask, check changes, back up)","Establish a theory of probable cause","Test the theory; if wrong, new theory or escalate","Plan of action, then implement","Verify full function and add prevention","Document findings, actions and outcomes"]}},
 {h:"Storage choices",v:{k:"cmp",a:["Faster",["NVMe SSD on PCIe (M.2)","Check the slot supports NVMe"]],b:["Safer",["RAID 1 mirror (2 drives)","RAID 5 parity (3+ drives)","RAID 10 mirror + stripe (4+)"]]},b:["RAID is not a backup: deletions and ransomware copy to every drive."]},
 {h:"Laser printing order",v:{k:"flow",r:["Processing","Charging","Exposing","Developing","Transferring","Fusing","Cleaning"]},b:["Toner rubs off: fuser. Same mark down every page: drum. Ghost images: drum or cleaning."]}
],3);
// ---- A+ Core 2 ----
U(18,"Windows tools and commands",/command|ipconfig|chkdsk|sfc|DISM|gpupdate|gpresult|Task Manager|Event Viewer|msconfig|msinfo|resmon|Disk Management|Registry|services/i,[
 {h:"Commands that fix things",v:{k:"form",n:"Command sheet",s:"Run as administrator",r:[["1","ipconfig /all · /release · /renew · /flushdns","network"],["2","chkdsk /f (file system) · /r (bad sectors)","disk"],["3","DISM /Online /Cleanup-Image /RestoreHealth, then sfc /scannow","system files",1],["4","gpupdate /force · gpresult /r","Group Policy"]]}},
 {h:"Consoles to know",v:{k:"cmp",a:["Find the problem",["Event Viewer: logs","Reliability Monitor: timeline","Resource Monitor: per-process detail"]],b:["Fix the problem",["Device Manager: roll back drivers","Services: startup type","Disk Management: partitions"]]}},
 {h:"Editions matter",b:["Home can't join a domain, run BitLocker management or gpedit.msc, or host Remote Desktop.","Pro adds domain join, BitLocker, Group Policy Editor and Remote Desktop host."]}
],1);
U(18,"Security for A+",/malware|ransomware|phishing|BitLocker|EFS|UAC|MFA|password|NTFS|share|SOHO|router|wipe|degauss|social engineering/i,[
 {h:"Malware removal, in order",v:{k:"flow",r:["Investigate and verify symptoms","Quarantine the system","Disable System Restore (Windows Home)","Remediate: update tools, scan, remove","Schedule scans and run updates","Enable System Restore and make a restore point","Educate the end user"]}},
 {h:"Permissions",b:["NTFS and share permissions combine: the most restrictive wins over the network.","Copying a file gets the new folder's permissions; moving on the same volume keeps them.","Users should be standard accounts; elevate only when needed (UAC, runas)."]},
 {h:"Data destruction",v:{k:"cmp",a:["Reuse the drive",["Secure erase / overwrite","Low-level format tools"]],b:["Destroy the drive",["Shredding, drilling, incineration","Degaussing (HDDs only)","Keep a certificate of destruction"]]}}
],2);
U(18,"Operational procedures",/backup|change|ticket|documentation|safety|ESD|license|PII|PHI|script|remote|RDP|SSH|AI/i,[
 {h:"Backups",v:{k:"cmp",a:["Types",["Full: everything","Incremental: since the last backup","Differential: since the last full"]],b:["Rules",["3-2-1: 3 copies, 2 media, 1 off-site","GFS: daily, weekly, monthly","Test restores"]]}},
 {h:"Change management",v:{k:"flow",r:["Request with purpose and scope","Risk and impact analysis","Test in a sandbox","CAB approval","Schedule and communicate","Implement","Verify with users","Document"]},b:["Every change needs a rollback plan."]},
 {h:"Scripts and remote access",b:[".bat (cmd) · .ps1 (PowerShell) · .vbs · .sh (Bash) · .js · .py.","Test scripts before rollout: one mistake runs everywhere.","RDP 3389 for Windows desktops, SSH 22 for Linux shells, RMM for managed fleets; protect all with MFA."]}
],3);
// ---- Network+ ----
U(19,"OSI model, ports and addressing",/OSI|layer|port|subnet|CIDR|IPv4|IPv6|broadcast|APIPA|private/i,[
 {h:"OSI layers",v:{k:"tiers",r:[["7 Application","HTTP, DNS, SMTP",100],["6 Presentation","Encryption, formats",88],["5 Session","Sessions, sockets",76],["4 Transport","TCP/UDP, ports",64],["3 Network","IP, routers",52],["2 Data link","MAC, switches",40],["1 Physical","Cables, signals",28]]}},
 {h:"Subnetting a /26, step by step",v:{k:"calc",r:[["Address /26 (mask .192)","192.168.4.70"],["Block size 256 − 192","64"],["Network (multiple of 64 at or below .70)",".64"],["Broadcast (next network − 1)",".127",1],["Usable hosts 2^6 − 2","62"]]},ex:"192.168.4.70/26: block 64, network .64, broadcast .127, hosts .65–.126 (62 usable)."},
 {h:"IPv6 quick facts",b:["fe80::/10 link-local; 2000::/3 global unicast; ::1 loopback.","Shorten: drop leading zeros, replace one run of zero groups with ::.","SLAAC builds addresses from router advertisements."]}
],1);
U(19,"Switching, routing and wireless",/VLAN|802\.1Q|trunk|STP|spanning|OSPF|BGP|route|administrative distance|NAT|Wi-Fi|channel|SSID|WPA/i,[
 {h:"Switching",b:["VLANs split broadcast domains; 802.1Q tags frames on trunks; untagged = native VLAN.","STP blocks loops; LACP bundles links; voice VLANs separate phones from PCs."]},
 {h:"Routing choices",v:{k:"cmp",a:["How a route wins",["Longest prefix match first","Then lowest administrative distance","Then lowest metric"]],b:["Common AD values",["Connected 0","Static 1","OSPF 110","RIP 120"]]}},
 {h:"Wireless",b:["2.4 GHz: use channels 1, 6, 11. 5 and 6 GHz: more channels, less range.","WPA3 uses SAE; Enterprise uses 802.1X with RADIUS.","Drops in one area: check channel overlap, power and roaming."]}
],2);
U(19,"Operations and troubleshooting",/DHCP|DNS|SNMP|syslog|NetFlow|baseline|backup|RTO|RPO|troubleshoot|cable|TDR|tracert|traceroute|nslookup|dig|netstat|jitter|latency/i,[
 {h:"Services",v:{k:"cmp",a:["DHCP",["Scope, exclusions, reservations","Lease time, options","Relay (IP helper) across subnets"]],b:["DNS",["A, AAAA, CNAME, MX, PTR, TXT, NS, SRV","TTL controls caching","DoH/DoT encrypt queries"]]}},
 {h:"Symptoms to causes",v:{k:"form",n:"Quick map",s:"What you see → what to check",r:[["1","169.254.x.x → DHCP unreachable or scope full","addressing"],["2","IP works, names fail → DNS","resolution"],["3","Rising CRC errors → cable or interference","physical"],["4","Choppy calls, fine bandwidth → jitter, apply QoS","performance",1]]}},
 {h:"Tools",b:["TDR (copper) / OTDR (fiber) find breaks; toner traces cables; cable tester checks pairs.","tracert/traceroute shows hops; nslookup/dig test DNS; netstat shows connections."]}
],3);
// ---- Security+ ----
U(20,"Security concepts and controls",/CIA|control|zero trust|AAA|non-repudiation|change management|PKI|certificate|hash|encrypt|salt/i,[
 {h:"Control categories and types",v:{k:"cmp",a:["Categories",["Technical","Managerial","Operational","Physical"]],b:["Types",["Preventive, deterrent","Detective, corrective","Compensating, directive"]]}},
 {h:"Cryptography essentials",b:["Symmetric: one shared key (AES), fast. Asymmetric: key pairs (RSA, ECC), used to exchange keys and sign.","Hash = integrity; salt + slow hashing (bcrypt, PBKDF2) protects passwords.","Signatures use the sender's private key; anyone verifies with the public key."]},
 {h:"Certificates",b:["CSR carries the public key to the CA; the private key never leaves the server.","Revocation: CRL list or OCSP real-time check. Wildcard covers *.example.com."]}
],1);
U(20,"Threats, AI risks and architecture",/phishing|attack|malware|ransomware|injection|XSS|AI|prompt|poison|threat actor|cloud|IaC|serverless|RTO|RPO|backup|segment/i,[
 {h:"Attack quick map",v:{k:"form",n:"Attack → clue",s:"What the evidence shows",r:[["1","Password spraying → one password, many accounts","credentials"],["2","MFA fatigue → many push prompts, then approve","credentials"],["3","SQL injection → ' OR 1=1 in input","application"],["4","Prompt injection → hidden instructions in content an AI reads","AI",1]]}},
 {h:"Resilience",v:{k:"cmp",a:["Recovery targets",["RTO: how fast back","RPO: how much data loss","MTTR / MTBF"]],b:["Recovery options",["Hot, warm, cold sites","Immutable, tested backups","Load balancing, clustering"]]}},
 {h:"Architecture",b:["Shared responsibility: in IaaS the customer patches the guest OS.","IaC repeats good and bad configs alike: review templates.","Segment OT/ICS away from office networks; air-gap the most critical."]}
],2);
U(20,"Operations, risk and governance",/SIEM|SOAR|DLP|incident|forensic|volatility|chain of custody|IAM|RBAC|MAC|risk|ALE|SLE|vendor|SLA|audit|compliance|GDPR|awareness/i,[
 {h:"Incident response",v:{k:"flow",r:["Preparation","Detection","Analysis","Containment","Eradication","Recovery","Lessons learned"]},b:["Collect evidence by order of volatility: cache, RAM, swap, disk, remote logs, backups. Keep chain of custody."]},
 {h:"Risk math",v:{k:"calc",r:[["Asset value","$20,000"],["× Exposure factor","50%"],["= SLE","$10,000"],["× ARO (per year)","2"],["= ALE","$20,000",1]]},ex:"$20,000 server × 50% = $10,000 SLE; twice a year = $20,000 ALE."},
 {h:"Third parties and compliance",b:["RFI → RFP → contract (MSA, then SOW per project); SLA sets service levels.","Legal hold stops normal deletion; right to erasure has limits.","Audits: gap analysis, internal/external, frameworks like MITRE ATT&CK for testing."]}
],3);
// ---- more units (one per exam domain) ----
U(17,"Virtualization and cloud computing",/virtual|VM|hypervisor|cloud|IaaS|PaaS|SaaS|hybrid|container|VDI|sandbox|elastic|metered/i,[
 {h:"Hypervisors and VM networking",v:{k:"cmp",a:["Hypervisor types",["Type 1: bare metal (servers)","Type 2: an app on Windows/macOS","Needs VT-x or AMD-V in UEFI"]],b:["VM network modes",["Bridged: its own LAN address","NAT: shares the host's address","Host-only: talks to the host only"]]}},
 {h:"Cloud service models",v:{k:"tiers",r:[["SaaS","You manage users and data",30],["PaaS","You manage your code and data",55],["IaaS","You manage the OS and everything above",80],["On-premises","You manage everything",100]]},b:["Deployment: public, private, hybrid, community."]},
 {h:"Cloud traits the exam names",b:["Rapid elasticity: grow and shrink with demand.","Metered utilization: pay for what you use (watch data egress).","Shared resources (multitenancy), high availability, file synchronization.","VDI runs desktops in the data center; containers share the host OS kernel."]}
],4);
U(17,"Hardware and network troubleshooting",/troubleshoot|beep|POST|overheat|BSOD|RAID|clicking|S\.M\.A\.R\.T|no signal|dead pixel|printer|jam|slow|intermittent|APIPA|169\.254/i,[
 {h:"Symptom to likely cause",v:{k:"form",n:"Quick map",s:"What you see → check first",r:[["1","No power, no fans → PSU (use a tester)","power"],["2","Beeps, no video → RAM seating or type","POST"],["3","Random shutdowns, hot case → cooling, paste, dust","thermal"],["4","Clicking drive, S.M.A.R.T. errors → back up, replace","storage",1],["5","Clock resets → CMOS battery","firmware"]]}},
 {h:"Displays and printers",b:["'No signal' → cable, input source, then the GPU output.","Dead pixels stay black; burn-in leaves a ghost image.","Laser: smudges = fuser; repeated mark = drum; many sheets = worn pickup/separation pad."]},
 {h:"Network symptoms",b:["169.254.x.x = no DHCP lease; check the cable, the switch port, the DHCP server.","Wi-Fi drops when the microwave runs = 2.4 GHz interference; move to 5 GHz.","Link light flapping = bad cable or port; swap with known-good parts."]}
],5);
U(18,"Software troubleshooting",/troubleshoot|crash|BSOD|slow|boot|profile|update|pop-up|redirect|battery|storage|app|certificate|restore|reimage|rollback/i,[
 {h:"Least invasive first",v:{k:"flow",r:["Restart the app or device","Check what changed (updates, new apps, drivers)","Read the logs (Event Viewer, Reliability Monitor)","Roll back the driver or update; uninstall the new app","System Restore","Repair install or reset","Reimage and restore clean data"]}},
 {h:"Windows symptoms",b:["BSOD after a driver update → Safe Mode, roll back the driver.","Slow startup → disable startup apps in Task Manager.","Temporary profile at sign-in → corrupted profile; back up and rebuild.","'OS not found' → boot order or removable media left in."]},
 {h:"Mobile and security symptoms",b:["Fast battery drain after an install → check battery use per app, uninstall.","Pop-ups and redirects → malicious extension or adware; remove, reset the browser.","Antivirus disabled by itself or files renamed → assume malware: isolate first."]}
],4);
U(19,"Network security",/attack|ARP|MAC flood|VLAN hopping|evil twin|rogue|DHCP snooping|802\.1X|NAC|port security|ACL|DMZ|screened|RADIUS|TACACS|hardening|segment/i,[
 {h:"Layer 2 attacks and their fixes",v:{k:"form",n:"Attack → defense",s:"Switch features",r:[["1","MAC flooding → port security","CAM table"],["2","Rogue DHCP server → DHCP snooping","addressing"],["3","ARP poisoning → dynamic ARP inspection","on-path"],["4","VLAN hopping (double tag) → don't use the native VLAN for users","trunks",1]]}},
 {h:"Access control",v:{k:"cmp",a:["Who gets on",["802.1X NAC with RADIUS","Port security / MAC filtering","Guest networks isolated"]],b:["Who administers",["TACACS+ for device admin (encrypts all)","Jump box and out-of-band management","MFA and least privilege"]]}},
 {h:"Zones and rules",b:["Screened subnet (DMZ) for public servers; trusted and untrusted zones.","Firewall rules read top-down and end with implicit deny.","Harden devices: change defaults, disable unused ports and services, patch firmware."]}
],4);
U(19,"Network troubleshooting in practice",/troubleshoot|methodology|CRC|runt|giant|duplex|PoE|transceiver|attenuation|crosstalk|jitter|latency|congestion|ACL|route|gateway|subnet mask/i,[
 {h:"The CompTIA method",v:{k:"flow",r:["Identify the problem","Establish a theory","Test the theory","Plan of action and its effects","Implement or escalate","Verify and prevent","Document"]}},
 {h:"Interface counters",b:["CRC errors → cable, connector or interference.","Runts (under 64 bytes) and late collisions → duplex mismatch.","Err-disabled port → port security violation; fix, then re-enable.","PoE devices dead → power budget exceeded; transceiver mismatch → link won't come up."]},
 {h:"Can reach some things, not others",b:["Same subnet only → wrong default gateway or subnet mask.","Cross-subnet blocked, logs show denies → ACL.","Branch can't reach HQ but tunnel is up → missing route."]}
],5);
U(20,"Security operations: identity and hardening",/IAM|MFA|passkey|SSO|federation|SAML|OAuth|RBAC|ABAC|MAC|DAC|JIT|privileged|provision|harden|EDR|DLP|NAC|SPF|DKIM|DMARC|honeytoken|vulnerability|scan|SIEM/i,[
 {h:"Identity",v:{k:"cmp",a:["Prove who you are",["Identity proofing before accounts","MFA; passkeys resist phishing","SSO/federation (SAML, OAuth/OIDC)"]],b:["Decide what you can do",["RBAC by role, ABAC by attributes","MAC by labels; DAC by owner","JIT for privileged access; access reviews"]]}},
 {h:"Protect the environment",b:["EDR/XDR on endpoints, DLP for data leaving, NAC (802.1X) for devices joining.","Email: SPF lists senders, DKIM signs, DMARC sets policy, BIMI shows a logo.","Deception: honeypots and honeytokens; any use of a honeytoken means an intruder."]},
 {h:"Vulnerability management loop",v:{k:"flow",r:["Identify (scans, CSPM, pen tests, bug bounty)","Prioritize (CVSS, exposure, exploitability)","Remediate (patch, configure, compensate)","Validate (rescan)","Report"]}}
],4);
U(20,"Program management and oversight",/policy|standard|procedure|guideline|risk|BIA|vendor|SLA|SOW|MSA|NDA|audit|compliance|privacy|GDPR|legal hold|awareness|training|phishing simulation/i,[
 {h:"Governance documents",v:{k:"tiers",r:[["Policy","What and why, approved by leadership",100],["Standard","Required specifics (e.g. 14-character passwords)",80],["Procedure / runbook","Exact steps",60],["Guideline","Recommended, not required",40]]}},
 {h:"Risk treatment",v:{k:"cmp",a:["Options",["Mitigate: add controls","Transfer: insurance, contracts","Avoid: stop the activity","Accept: sign off on it"]],b:["Words",["Inherent vs residual risk","Risk appetite and tolerance","BIA sets RTO and RPO"]]}},
 {h:"Awareness and compliance",b:["Training: onboarding, ongoing, targeted, corrective (after a failed phishing test).","Privacy rights: erasure, correction, opt-out; controller decides, processor acts for it.","Legal hold suspends deletion; non-compliance brings fines, sanctions and lost trust."]}
],5);
