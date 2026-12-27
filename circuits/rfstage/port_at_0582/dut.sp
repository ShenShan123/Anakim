* Analog Circuits SKY130, analogtobi_0582. See docs/source-audit.md.
.subckt port_at_0582 vb1 vdd vin1 vout1 vss
L1 vdd wireL1 5n
RL1 wireL1 vout1 1
${prefix}2 vout1 vb1 n5 vss ${nmos} ${width}
${prefix}3 n5 vin1 vss vss ${nmos} ${mir}
.ends port_at_0582
