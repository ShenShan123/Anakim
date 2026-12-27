* Analog Circuits SKY130, analogtobi_0465. See docs/source-audit.md.
.subckt port_at_0465 vb1 vdd vin1 vout1 vss
C1 n6 n5 1p
${prefix}2 vout1 n5 vss vss ${nmos} ${width}
R3 n5 vout1 10k
R4 vin1 n6 10k
${prefix}5 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends port_at_0465
