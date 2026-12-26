* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3229 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n11 n17 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n12 n8 vss vss ${nmos} ${width}
${prefix}16 vb2 n10 n12 vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}22 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}23 n16 vclk1 vss vss ${nmos} ${width}
${prefix}24 n15 vclk2 vss vss ${nmos} ${width}
C25 n17 vout1 1p
C26 n16 n15 1p
.ends sky_at_3229
