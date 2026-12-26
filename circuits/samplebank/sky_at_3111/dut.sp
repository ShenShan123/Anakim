* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3111 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n14 n9 vss ${nmos} ${width}
${prefix}2 vout1 n14 n13 vss ${nmos} ${width}
${prefix}3 n13 n18 vss vss ${nmos} ${width}
${prefix}4 n9 n18 vss vss ${nmos} ${width}
${prefix}5 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 n17 n19 ${pmos} ${mir}
${prefix}7 n18 vss n17 n19 ${pmos} ${mir}
${prefix}8 n20 n14 vss vss ${nmos} ${width}
${prefix}9 n14 n14 n20 vss ${nmos} ${width}
${prefix}10 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n11 vb2 vss ${nmos} ${width}
${prefix}12 n12 n8 n10 vss ${nmos} ${width}
${prefix}13 n11 n11 n10 vss ${nmos} ${width}
${prefix}14 n8 n8 n12 vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n15 n12 vss vss ${nmos} ${width}
${prefix}17 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}18 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}22 n16 vclk2 n17 vss ${nmos} ${width}
C23 n17 vout1 1p
C24 n16 vss 1p
.ends sky_at_3111
