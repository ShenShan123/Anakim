* Analog Circuits SKY130, analogtobi_0468. See docs/source-audit.md.
.subckt port_at_0468 vb1 vb2 vdd vin1 vout1 vss
R1 vin1 n7 10k
C2 n7 n6 1p
${prefix}3 vout1 vb1 n6 vss ${nmos} ${width}
${prefix}4 n6 vb2 vss vss ${nmos} ${mir}
L5 vdd wireL5 5n
RL5 wireL5 vout1 1
.ends port_at_0468
