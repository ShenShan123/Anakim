* Analog Circuits SKY130, analogtobi_0178. See docs/source-audit.md.
.subckt gap_at_0178 vb1 vdd vin1 vout1 vss
C1 vout1 n5 1p
${prefix}2 vout1 vb1 n5 vss ${nmos} ${width}
${prefix}3 n5 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0178
