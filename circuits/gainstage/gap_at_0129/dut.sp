* Analog Circuits SKY130, analogtobi_0129. See docs/source-audit.md.
.subckt gap_at_0129 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}2 ib1 ib1 vss vss ${nmos} ${width}
${prefix}3 vout1 n6 vss vss ${nmos} ${width}
C4 vdd n5 1p
C5 n6 vin1 1p
R6 n5 vout1 10k
R7 n6 ib1 10k
.ends gap_at_0129
