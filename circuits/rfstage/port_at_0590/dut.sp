* Analog Circuits SKY130, analogtobi_0590. See docs/source-audit.md.
.subckt port_at_0590 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
L1 vdd wireL1 5n
RL1 wireL1 vout2 1
L2 vdd wireL2 5n
RL2 wireL2 vout1 1
${prefix}3 n12 n10 vss vss ${nmos} ${width}
${prefix}4 n9 n14 vss vss ${nmos} ${mir}
${prefix}5 vout2 vb3 n12 vss ${nmos} ${mir}
${prefix}6 vout1 vb3 n9 vss ${nmos} ${mir}
${prefix}7 n12 n11 vss vss ${nmos} ${mir}
${prefix}8 n9 n13 vss vss ${nmos} ${mir}
R9 n11 vb2 10k
R10 n13 vb1 10k
R11 n14 vss 10k
R12 n10 vss 10k
C13 n10 vin2 1p
C14 vin1 n14 1p
C15 vin1 n13 1p
C16 n11 vin2 1p
.ends port_at_0590
