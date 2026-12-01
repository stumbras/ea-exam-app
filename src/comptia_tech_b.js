/* CompTIA Tech+ (FC0-U71) BETA bank B (Solving Life LLC, original wording). Part 21. Deeper coverage of every V6 objective
   bullet on comptia.org (checked Dec 1 2026). Independent, not affiliated with CompTIA. */
// 1. Tech concepts and terminology
Q(21,1,2,"What is binary 1100 in decimal?","12",["6","1100","24"],"8 + 4 + 0 + 0 = 12.");
Q(21,1,2,"What is decimal 9 in binary?","1001",["1010","0110","1100"],"9 = 8 + 1 → 1001.");
Q(21,1,3,"What is hexadecimal 1A in decimal?","26",["16","110","10"],"1 × 16 + A(10) = 26.");
Q(21,1,2,"Which notation system uses only the digits 0 through 7?","Octal",["Hexadecimal","Binary","Decimal"],"Octal is base 8.");
Q(21,1,2,"An internet plan is 300 Mbps. What is being measured?","Throughput in megabits per second",["Storage space in megabytes", "Processor speed in megahertz", "Screen resolution in pixels"],"Network speed is counted in bits per second; lowercase b = bits, uppercase B = bytes.");
Q(21,1,3,"About how long does it take to download a 100 MB file on a 100 Mbps connection, in the best case?","About 8 seconds",["About 1 second","About 100 seconds","About 0.1 second"],"100 MB = 800 megabits. 800 ÷ 100 Mbps = 8 seconds (real downloads are a bit slower).");
Q(21,1,2,"A technician gets a ticket and asks the user what changed before the problem began. Which step is this?","Identify the problem",["Test the theory","Document findings","Verify functionality"],"Questioning the user and finding recent changes are part of identifying the problem.");
Q(21,1,2,"Why is documenting the fix the final troubleshooting step?","So the solution can be reused and the history is recorded",["Because it is the quickest and easiest step to do", "So the user has no reason to call back again", "It is an optional step that can always be skipped"],"Documentation helps the next technician and builds a knowledge base.");
Q(21,1,2,"A store tracks which products sell best each week to plan orders. This shows that data is…","Valuable for making decisions",["Only useful for printing","Worthless after a week","Always private"],"Data-driven decisions are a key Tech+ idea.");
Q(21,1,3,"A company sells anonymized customer trend reports to partners. This is an example of…","Data monetization",["Data destruction","Encryption","Virtualization"],"Turning data into revenue is monetization.");
// 2. Infrastructure
Q(21,2,2,"Which storage type has no moving parts and is much faster than a spinning hard drive?","SSD",["HDD","Magnetic tape","Optical disc"],"Solid-state drives use flash memory.");
Q(21,2,2,"Which is an expansion card that adds more ports or features to a desktop?","A card in a PCIe slot",["A RAM stick","A CPU cooler","A power cable"],"PCI Express slots take GPUs, network cards and more.");
Q(21,2,2,"What happens to unsaved work in RAM when power is suddenly lost?","It is lost",["It is saved to the cloud","It moves to the GPU","It stays in RAM"],"RAM is volatile.");
Q(21,2,2,"Which component stores the firmware that starts the computer?","UEFI/BIOS chip on the motherboard",["The monitor's on-screen menu", "The keyboard's function keys", "The network card's cable port"],"Firmware runs the power-on self-test and starts the boot.");
Q(21,2,2,"A user plugs in a new webcam and Windows installs it automatically. What made this possible?","Plug and play with a built-in driver",["A new firewall rule on the router", "A database query run by the OS", "A remote desktop connection"],"The OS found a driver and set it up.");
Q(21,2,2,"Which display connection is common on PCs and carries video and audio, like HDMI?","DisplayPort",["RJ45","RJ11","SATA"],"DisplayPort and HDMI carry digital video and audio.");
Q(21,2,2,"Which internal cable connects most SATA hard drives to the motherboard?","SATA data cable",["HDMI","RJ45","USB-C to Lightning"],"SATA connects storage drives.");
Q(21,2,2,"A printer is shared over the office network for everyone. What does it need?","A network connection (Ethernet or Wi-Fi) and an IP address",["Only a USB cable connected to one computer", "A powerful graphics card installed inside it", "A Bluetooth connection to each user's phone"],"Network printers are reached by IP address.");
Q(21,2,2,"A laptop connects to Wi-Fi but cannot reach any websites by name, while typing an IP address works. Which service is failing?","DNS",["DHCP","HDMI","NFC"],"DNS turns names into IP addresses.");
Q(21,2,3,"A laptop shows the IP address 169.254.10.20. What does this usually mean?","It could not get an address from DHCP",["It has a perfect internet connection", "It is using an IPv6 address only", "Its default printer has gone offline"],"169.254.x.x is an automatic private (APIPA) address used when DHCP fails.");
Q(21,2,2,"Which device should a small office add to block unwanted incoming traffic from the internet?","Firewall",["Switch","Repeater","Scanner"],"A firewall filters traffic by rules.");
Q(21,2,2,"Which device extends Wi-Fi to a part of the house with a weak signal?","Wireless access point or mesh node",["Cable modem from the ISP", "Network laser printer", "External hard drive"],"Access points and mesh nodes add wireless coverage.");
Q(21,2,3,"Why might a company choose a private cloud instead of a public cloud?","More control over security and where data is kept",["It is always cheaper than any public cloud", "It needs no hardware or staff at all", "Its data can never be backed up anywhere"],"Private clouds serve one organization.");
Q(21,2,2,"What is one benefit of virtualization?","Several servers run on one physical machine, saving space and power",["It removes the need for an operating system","It makes hardware unnecessary","It stops all malware"],"VMs share hardware through a hypervisor.");
Q(21,2,2,"Storage you reach through the internet from any device, such as an online drive, is…","Cloud storage",["Local storage","RAM","Cache"],"Cloud storage lives in a provider's data center.");
Q(21,2,3,"A business keeps payroll servers in its own building and uses a public cloud for email. This setup is…","Hybrid",["Public only","Private only","Peer-to-peer"],"Hybrid mixes on-premises/private and public cloud.");
// 3. Applications and software
Q(21,3,2,"Which Windows utility shows running apps and how much CPU and memory they use?","Task Manager",["Notepad","Paint","Calculator"],"Ctrl+Shift+Esc opens Task Manager.");
Q(21,3,2,"Which macOS tool is like Windows Task Manager?","Activity Monitor",["Finder","Safari","Spotlight"],"Activity Monitor shows processes and resource use.");
Q(21,3,2,"Which file extension usually means a program that runs on Windows?",".exe",[".txt",".jpg",".csv"],".exe is an executable; .txt is text, .jpg an image, .csv data.");
Q(21,3,2,"Which file type is a simple table of values separated by commas?",".csv",[".exe",".mp3",".png"],"Comma-separated values open in spreadsheets.");
Q(21,3,2,"Which is an example of open-source software?","Linux",["Microsoft Windows","Apple macOS","Adobe Photoshop"],"Open-source code can be viewed and changed by anyone under its license.");
Q(21,3,2,"Software that is free to use but whose source code is not shared is called…","Freeware",["Open source","Shareware that never ends","Hardware"],"Freeware costs nothing but may be closed source.");
Q(21,3,2,"Which installation choice is safest for a work computer?","Install only approved software from trusted sources",["Install anything that looks useful","Turn off antivirus to install faster","Use cracked copies"],"Unknown software can carry malware and break license rules.");
Q(21,3,2,"Which feature keeps an app's code current with bug and security fixes automatically?","Automatic updates",["Private browsing","Compression","Screen saver"],"Updates patch problems.");
Q(21,3,3,"A web page doesn't load correctly in one browser but works in another. Which first step makes sense?","Clear that browser's cache and cookies, or disable its extensions",["Replace the office network switch with a new one", "Reinstall the operating system from the recovery disk", "Buy a faster CPU and more memory for the laptop"],"Browser-specific problems are usually cache, cookies or add-ons.");
Q(21,3,2,"What is a pop-up blocker for?","Stopping unwanted pop-up windows",["Encrypting passwords","Backing up files","Speeding up downloads"],"Browsers can block pop-ups, which are often ads or scams.");
Q(21,3,2,"Which tool lets a team edit the same document at the same time online?","Cloud collaboration software",["A compression utility","A device driver","A local text editor only"],"Shared online documents allow real-time co-editing.");
Q(21,3,3,"An AI assistant gives a confident answer with a made-up source. This is called…","A hallucination",["Encryption","Compiling","Caching"],"Always verify AI output against reliable sources.");
Q(21,3,2,"Which operating system component directly talks to hardware such as the printer?","The device driver",["The wallpaper","The browser","The spreadsheet"],"Drivers connect the OS to hardware.");
// 4. Software development concepts
Q(21,4,2,"In most languages, what is the index of the FIRST item in an array?","0",["1","−1","10"],"Arrays usually start counting at 0.");
Q(21,4,2,"Which is a string?","\"42\"",["42","42.0","true"],"Quotes make it text. 42 is an integer, 42.0 a float, true a Boolean.");
Q(21,4,3,"x = 5; x = x + 3. What is x now?","8",["5","3","53"],"x starts at 5, then becomes 5 + 3 = 8.");
Q(21,4,3,"A loop runs 'for i from 1 to 5'. How many times does it run?","5",["4","6","1"],"1, 2, 3, 4, 5: five times.");
Q(21,4,2,"Which language is mainly used to style how a web page looks (colors, fonts)?","CSS",["SQL","Assembly","C++"],"HTML gives structure, CSS gives style, JavaScript adds behavior.");
Q(21,4,2,"Which language runs inside web browsers to make pages interactive?","JavaScript",["SQL","COBOL","Assembly"],"JavaScript is interpreted by the browser.");
Q(21,4,3,"Fixing errors in code is called…","Debugging",["Compiling","Encrypting","Formatting"],"Bugs are errors; debugging removes them.");
Q(21,4,3,"A programmer writes a comment in code. What is it for?","Explaining the code to humans; the computer ignores it",["Making the program run faster on old computers", "Encrypting the data the program stores", "Repeating a block of code a set number of times"],"Comments document code.");
Q(21,4,3,"Which describes a constant?","A named value that never changes while the program runs, like PI = 3.14",["A value that changes on every pass through a loop, like a counter", "A list of many items stored together, like student names", "A yes/no decision that picks a path, like an if statement"],"Constants stay the same.");
// 5. Data and database fundamentals
Q(21,5,2,"Which language is used to ask questions of a relational database?","SQL",["HTML","CSS","Python only"],"Structured Query Language: SELECT, INSERT, UPDATE, DELETE.");
Q(21,5,3,"Which SQL command reads data from a table?","SELECT",["DELETE","DROP","INSERT"],"SELECT * FROM Students reads rows.");
Q(21,5,3,"Which SQL command adds a new row?","INSERT",["SELECT","UPDATE","DROP"],"INSERT INTO adds records.");
Q(21,5,2,"What is a database report used for?","Showing selected data in a readable, summarized form",["Deleting old tables that are no longer needed", "Encrypting the database server's hard drives", "Installing drivers for the database software"],"Reports turn query results into something people can read.");
Q(21,5,3,"What does 'scalability' mean for a database?","It can grow to handle more data and users",["It can only be used offline","It never needs backups","It has no tables"],"Cloud databases often scale easily.");
Q(21,5,2,"Where is a backup safest from a house fire?","Offsite or in the cloud",["On the same desk","In the same computer","On a USB stick plugged into the same PC"],"Offsite copies survive local disasters.");
Q(21,5,3,"Why keep a backup disconnected (offline) from the network?","Ransomware can't reach and encrypt it",["It makes the internet faster","It needs no storage","It removes the need for passwords"],"Offline or immutable backups protect against ransomware.");
Q(21,5,2,"Which data type would best store a customer's date of birth in a database?","Date",["Boolean","Float","Character"],"Dates get their own type for sorting and math.");
// 6. Security
Q(21,6,2,"Someone calls pretending to be IT support and asks for your password. What is this?","Social engineering (vishing)",["A software update","A backup","A firewall rule"],"Never give passwords by phone; IT will not ask for them.");
Q(21,6,2,"Following an employee through a secure door without badging in is…","Tailgating",["Phishing","Encryption","Patching"],"Physical security: each person badges in.");
Q(21,6,2,"Watching someone type their PIN is called…","Shoulder surfing",["Smishing","Spoofing","Hashing"],"Cover your keypad; use privacy screens.");
Q(21,6,2,"Which is the best way to protect accounts if a password leaks?","Multifactor authentication",["A longer username","Writing it down","Using the same password everywhere"],"MFA blocks most logins that only have the password.");
Q(21,6,2,"Which malware spreads by itself across a network without a user opening anything?","Worm",["Trojan","Adware","Cookie"],"Worms self-replicate; trojans pretend to be useful programs.");
Q(21,6,2,"A free game secretly installs a program that lets an attacker control the computer. This is a…","Trojan",["Worm","Firewall","Driver"],"Trojans hide inside something that looks legitimate.");
Q(21,6,3,"Which is the safest way to use public Wi-Fi at a café?","Use HTTPS sites and a VPN, and avoid sensitive logins if unsure",["Turn off the firewall so the connection is faster", "Share your files with everyone on the network", "Use the same password everywhere to save time"],"Public Wi-Fi can be watched; encryption in transit protects you.");
Q(21,6,2,"What does keeping software patched protect against?","Attacks on known vulnerabilities",["All phishing emails sent to users", "Power outages and electrical surges", "Cracked screens and broken keyboards"],"Patches close known holes.");
Q(21,6,3,"Which setting helps protect a lost phone's data?","Screen lock with encryption and remote wipe enabled",["A brighter screen and a louder ringtone", "Bluetooth and location always left on", "No passcode so finding it is easier"],"Encryption plus a passcode keeps data unreadable; remote wipe erases it.");
Q(21,6,3,"An online form asks for your Social Security number to enter a giveaway. What should you do?","Don't give it; it isn't needed and could lead to identity theft",["Give it so you can win the prize faster", "Post it publicly so the contest can verify you", "Email it to friends so they can enter for you"],"Share sensitive personal data only when truly required and with trusted organizations.");
Q(21,6,2,"Which logging part of AAA records what a user did?","Accounting",["Authentication","Authorization","Availability"],"Accounting (auditing) keeps logs of actions.");
