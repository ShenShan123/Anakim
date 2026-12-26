* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2900 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 n11 n16 ${pmos} ${mir}
${prefix}2 n13 vss n11 n16 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n13 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n13 vss vss ${nmos} ${width}
${prefix}7 n17 n13 vss vss ${nmos} ${width}
${prefix}8 n9 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n19 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n19 vdd vdd ${pmos} ${mir}
${prefix}13 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n14 n8 vss vss ${nmos} ${width}
${prefix}16 vb2 n10 n14 vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}22 n11 vclk2 n12 vss ${nmos} ${width}
C23 n12 vout1 1p
C24 n11 vss 1p
.ends sky_at_2900
