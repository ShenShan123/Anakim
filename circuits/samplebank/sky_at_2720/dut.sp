* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2720 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n17 vss n16 vss ${nmos} ${width}
${prefix}4 n14 n15 n16 vss ${nmos} ${width}
${prefix}5 n16 n12 vss vss ${nmos} ${width}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n12 vss vss ${nmos} ${width}
${prefix}11 n12 n12 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n10 vb2 vss ${nmos} ${width}
${prefix}15 n11 n8 n9 vss ${nmos} ${width}
${prefix}16 n10 n10 n9 vss ${nmos} ${width}
${prefix}17 n8 n8 n11 vss ${nmos} ${width}
${prefix}18 vb2 vb2 vss vss ${nmos} ${width}
${prefix}19 n13 n11 vss vss ${nmos} ${width}
${prefix}20 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}25 n14 vclk2 n15 vss ${nmos} ${width}
C26 n15 vout1 1p
C27 n14 vss 1p
.ends sky_at_2720
