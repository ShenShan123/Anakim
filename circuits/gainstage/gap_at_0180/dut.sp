* Analog Circuits SKY130, analogtobi_0180. See docs/source-audit.md.
.subckt gap_at_0180 vb1 vdd vin1 vout1 vss
C1 vss n6 1p
C2 n5 n7 1p
${prefix}3 n7 n6 vss vss ${nmos} ${width}
${prefix}4 vout1 vin1 n7 vss ${nmos} ${width}
R5 n5 vb1 10k
R6 n6 n7 10k
${prefix}7 vout1 n5 vdd vdd ${pmos} ${mir}
.ends gap_at_0180
