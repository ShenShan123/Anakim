* Analog Circuits SKY130, analogtobi_1107. See docs/source-audit.md.
.subckt port_at_1107 vb1 vb2 vb3 vb4 vdd vin1 vout1 vss
R1 n31 n30 10k
R2 n27 vb4 10k
R3 n29 n27 10k
R4 n8 vb1 10k
R5 n18 vb1 10k
R6 n23 vb1 10k
R7 n13 vb1 10k
R8 n9 vb2 10k
R9 n19 vb2 10k
R10 n24 vb2 10k
R11 n14 vb2 10k
R12 n20 vb3 10k
R13 n25 vb3 10k
R14 n15 vb3 10k
R15 n10 vb3 10k
C16 n30 vss 1p
C17 vout1 n28 1p
C18 n29 vss 1p
C19 n23 vss 1p
C20 n18 vss 1p
C21 n13 vss 1p
C22 n8 vss 1p
C23 n24 vss 1p
C24 n19 vss 1p
C25 n14 vss 1p
C26 n9 vss 1p
C27 n25 vss 1p
C28 n20 vss 1p
C29 n15 vss 1p
C30 n10 vss 1p
${prefix}31 n32 n56 vss vss ${nmos} ${width}
${prefix}32 n34 n21 vss vss ${nmos} ${mir}
${prefix}33 n36 n16 vss vss ${nmos} ${mir}
${prefix}34 n38 n11 vss vss ${nmos} ${mir}
${prefix}35 n40 n23 n33 vss ${nmos} ${mir}
${prefix}36 n42 n18 n35 vss ${nmos} ${mir}
${prefix}37 n44 n13 n37 vss ${nmos} ${mir}
${prefix}38 n46 n8 n39 vss ${nmos} ${mir}
${prefix}39 n48 n24 n41 vss ${nmos} ${mir}
${prefix}40 n50 n19 n43 vss ${nmos} ${mir}
${prefix}41 n52 n14 n45 vss ${nmos} ${mir}
${prefix}42 n54 n9 n47 vss ${nmos} ${mir}
${prefix}43 n26 n25 n49 vss ${nmos} ${mir}
${prefix}44 n22 n20 n51 vss ${nmos} ${mir}
${prefix}45 n17 n15 n53 vss ${nmos} ${mir}
${prefix}46 n12 n10 n55 vss ${nmos} ${mir}
L47 vdd wireL47 5n
RL47 wireL47 n28 1
L48 n26 wireL48 5n
RL48 wireL48 n28 1
L49 n22 wireL49 5n
RL49 wireL49 n26 1
L50 n17 wireL50 5n
RL50 wireL50 n22 1
L51 n12 wireL51 5n
RL51 wireL51 n17 1
L52 n31 wireL52 5n
RL52 wireL52 n12 1
L53 n56 wireL53 5n
RL53 wireL53 n27 1
L54 n21 wireL54 5n
RL54 wireL54 n56 1
L55 n16 wireL55 5n
RL55 wireL55 n21 1
L56 n11 wireL56 5n
RL56 wireL56 n16 1
L57 vin1 wireL57 5n
RL57 wireL57 n11 1
L58 n33 wireL58 5n
RL58 wireL58 n32 1
L59 n35 wireL59 5n
RL59 wireL59 n34 1
L60 n37 wireL60 5n
RL60 wireL60 n36 1
L61 n39 wireL61 5n
RL61 wireL61 n38 1
L62 n41 wireL62 5n
RL62 wireL62 n40 1
L63 n43 wireL63 5n
RL63 wireL63 n42 1
L64 n45 wireL64 5n
RL64 wireL64 n44 1
L65 n47 wireL65 5n
RL65 wireL65 n46 1
L66 n49 wireL66 5n
RL66 wireL66 n48 1
L67 n51 wireL67 5n
RL67 wireL67 n50 1
L68 n53 wireL68 5n
RL68 wireL68 n52 1
L69 n55 wireL69 5n
RL69 wireL69 n54 1
.ends port_at_1107
