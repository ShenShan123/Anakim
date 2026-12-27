* Analog Circuits SKY130, analogtobi_0390. See docs/source-audit.md.
.subckt gap_at_0390 ib1 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb1 n7 vss ${nmos} ${width}
${prefix}2 n11 vb1 n9 vss ${nmos} ${width}
${prefix}3 n7 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n9 vin1 ib1 vss ${nmos} ${width}
C5 vout1 vss 1p
C6 vout1 vin2 1p
${prefix}7 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n11 n8 vdd ${pmos} ${mir}
${prefix}10 n11 n11 n10 vdd ${pmos} ${mir}
.ends gap_at_0390
