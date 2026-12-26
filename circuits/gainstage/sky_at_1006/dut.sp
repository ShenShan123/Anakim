* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1006 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb2 n15 vdd ${pmos} ${mir}
${prefix}2 vout1 vb2 n16 vdd ${pmos} ${mir}
${prefix}3 n14 vb2 n10 vdd ${pmos} ${mir}
${prefix}4 n13 vb2 n11 vdd ${pmos} ${mir}
${prefix}5 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}8 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}9 n20 n14 vss vss ${nmos} ${width}
${prefix}10 n14 vb4 n20 vss ${nmos} ${width}
${prefix}11 n19 n14 vss vss ${nmos} ${width}
${prefix}12 vout1 vb4 n19 vss ${nmos} ${width}
${prefix}13 n18 n13 vss vss ${nmos} ${width}
${prefix}14 n13 vb4 n18 vss ${nmos} ${width}
${prefix}15 n17 n13 vss vss ${nmos} ${width}
${prefix}16 vout2 vb4 n17 vss ${nmos} ${width}
${prefix}17 n12 vb3 vss vss ${nmos} ${width}
${prefix}18 n16 vin2 n12 vss ${nmos} ${width}
${prefix}19 n11 vin2 n12 vss ${nmos} ${width}
${prefix}20 n15 vin1 n12 vss ${nmos} ${width}
${prefix}21 n10 vin1 n12 vss ${nmos} ${width}
C22 vout1 vss 1p
C23 vout2 vss 1p
.ends sky_at_1006
