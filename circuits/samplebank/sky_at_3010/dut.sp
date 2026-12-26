* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3010 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n16 vss vss ${nmos} ${width}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n17 n14 n15 n18 ${pmos} ${mir}
${prefix}7 n16 vss n15 n18 ${pmos} ${mir}
C8 vout1 n17 1p
${prefix}9 n11 n12 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n9 n12 vss ${nmos} ${width}
${prefix}12 n10 n7 n8 vss ${nmos} ${width}
${prefix}13 n9 n9 n8 vss ${nmos} ${width}
${prefix}14 n7 n7 n10 vss ${nmos} ${width}
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 vb1 n10 vss vss ${nmos} ${width}
${prefix}17 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}22 n13 vclk2 n14 vss ${nmos} ${width}
C23 n14 vout1 1p
C24 n13 vss 1p
.ends sky_at_3010
