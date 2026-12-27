* Analog Circuits SKY130, analogtobi_0364. See docs/source-audit.md.
.subckt gap_at_0364 vb1 vb2 vb3 vb4 vb5 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n13 vb1 n14 vss ${nmos} ${width}
${prefix}2 n11 vb1 n15 vss ${nmos} ${width}
${prefix}3 n15 vin1 n12 vss ${nmos} ${width}
${prefix}4 n14 vin2 n12 vss ${nmos} ${width}
${prefix}5 vout2 vb4 vss vss ${nmos} ${width}
${prefix}6 vout1 vb4 vss vss ${nmos} ${width}
${prefix}7 n12 vb5 vss vss ${nmos} ${width}
${prefix}8 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n13 vb2 n17 n17 ${pmos} ${mir}
${prefix}11 n11 vb2 n16 n16 ${pmos} ${mir}
${prefix}12 vout2 n13 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 n11 vdd vdd ${pmos} ${mir}
.ends gap_at_0364
