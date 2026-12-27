* Analog Circuits SKY130, analogtobi_1090. See docs/source-audit.md.
.subckt port_at_1090 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n6 vb2 vss vss ${nmos} ${width}
${prefix}2 vdd n7 n6 vss ${nmos} ${mir}
${prefix}3 n9 n13 n10 vss ${nmos} ${mir}
${prefix}4 n7 vdd n9 vss ${nmos} ${mir}
R5 n13 vb1 10k
R6 n11 vin1 10k
R7 n7 n8 10k
R8 n12 n7 10k
L9 n10 wireL9 5n
RL9 wireL9 vss 1
L10 vdd wireL10 5n
RL10 wireL10 n12 1
C11 vout1 n6 1p
C12 n13 n11 1p
C13 n8 n13 1p
.ends port_at_1090
