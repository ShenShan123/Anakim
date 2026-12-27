* Analog Circuits SKY130, analogtobi_0338. See docs/source-audit.md.
.subckt gap_at_0338 ib1 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin1 ib1 vss ${nmos} ${width}
${prefix}2 n9 vb1 n8 vss ${nmos} ${width}
${prefix}3 vout1 vb1 n11 vss ${nmos} ${width}
${prefix}4 n11 vin2 ib1 vss ${nmos} ${width}
C5 vout1 vss 1p
${prefix}6 vout1 vb2 n10 vdd ${pmos} ${mir}
${prefix}7 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n9 vdd vdd ${pmos} ${mir}
.ends gap_at_0338
