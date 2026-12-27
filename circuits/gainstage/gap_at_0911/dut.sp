* Analog Circuits SKY130, analogtobi_0911. See docs/source-audit.md.
.subckt gap_at_0911 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}2 n12 vb1 n10 vdd ${pmos} ${mir}
${prefix}3 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n10 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n7 vin2 n11 vss ${nmos} ${width}
${prefix}6 n8 vin1 n11 vss ${nmos} ${width}
${prefix}7 vout1 vb2 n7 vss ${nmos} ${width}
${prefix}8 n12 vb2 n8 vss ${nmos} ${width}
R9 n11 vss 10k
C10 vout1 vss 1p
.ends gap_at_0911
