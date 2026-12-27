* Analog Circuits SKY130, analogtobi_0242. See docs/source-audit.md.
.subckt gap_at_0242 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 n7 vb1 ib1 vss ${nmos} ${width}
${prefix}2 vout1 n6 ib1 vss ${nmos} ${width}
C3 vin1 n6 1p
C4 n6 vout1 1p
${prefix}5 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
.ends gap_at_0242
