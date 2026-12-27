* Analog Circuits SKY130, analogtobi_0350. See docs/source-audit.md.
.subckt gap_at_0350 ib1 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vb1 n12 vss ${nmos} ${width}
${prefix}2 n10 vb1 n14 vss ${nmos} ${width}
${prefix}3 n12 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n14 vin1 ib1 vss ${nmos} ${width}
C5 vout2 vss 1p
C6 vout1 vss 1p
C7 vout1 n14 1p
C8 n12 vout2 1p
${prefix}9 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}11 n11 vb2 n13 vdd ${pmos} ${mir}
${prefix}12 n10 vb2 n15 vdd ${pmos} ${mir}
${prefix}13 vout2 n11 vdd vdd ${pmos} ${mir}
${prefix}14 vout1 n10 vdd vdd ${pmos} ${mir}
R15 vout2 vss 10k
R16 vout1 vss 10k
.ends gap_at_0350
