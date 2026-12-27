* Analog Circuits SKY130, analogtobi_0365. See docs/source-audit.md.
.subckt gap_at_0365 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n12 vb4 vss vss ${nmos} ${width}
${prefix}3 n14 vin1 n12 vss ${nmos} ${width}
${prefix}4 n13 vb1 n15 vss ${nmos} ${width}
${prefix}5 n11 vb1 n14 vss ${nmos} ${width}
${prefix}6 vout2 n10 vss vss ${nmos} ${width}
${prefix}7 n15 vin2 n12 vss ${nmos} ${width}
${prefix}8 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}9 vout2 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n11 vb2 n17 n17 ${pmos} ${mir}
${prefix}11 n13 vb2 n16 n16 ${pmos} ${mir}
${prefix}12 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 n16 vb3 vdd vdd ${pmos} ${mir}
R14 n10 vout2 10k
R15 vout1 n10 10k
.ends gap_at_0365
