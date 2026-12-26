* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3277 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n16 n11 n15 ${pmos} ${mir}
${prefix}4 n12 vss n11 n15 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n9 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n18 n10 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n12 n8 vss vss ${nmos} ${width}
${prefix}18 vb2 n10 n12 vss ${nmos} ${width}
${prefix}19 n10 n10 vss vss ${nmos} ${width}
${prefix}20 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}24 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}25 n15 vclk1 vss vss ${nmos} ${width}
${prefix}26 n14 vclk2 vss vss ${nmos} ${width}
C27 n16 vout1 1p
C28 n15 n14 1p
.ends sky_at_3277
