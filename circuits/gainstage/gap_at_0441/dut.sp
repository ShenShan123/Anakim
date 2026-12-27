* Analog Circuits SKY130, analogtobi_0441. See docs/source-audit.md.
.subckt gap_at_0441 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n5 vss vss ${nmos} ${width}
${prefix}2 ib1 n6 vss vss ${nmos} ${width}
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
C4 n6 vss 1p
C5 vin1 n5 1p
R6 n5 n6 10k
.ends gap_at_0441
