* Analog Circuits SKY130, analogtobi_0167. See docs/source-audit.md.
.subckt gap_at_0167 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}3 n5 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 n5 vss vss ${nmos} ${width}
C5 vout1 vss 1p
C6 n5 vss 1p
.ends gap_at_0167
