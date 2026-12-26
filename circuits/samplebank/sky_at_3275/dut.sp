* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3275 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n16 n11 n15 ${pmos} ${mir}
${prefix}4 n12 vss n11 n15 ${pmos} ${mir}
${prefix}5 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n8 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n18 n9 vss vss ${nmos} ${width}
${prefix}13 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
R16 n9 vss 10k
${prefix}17 vb2 n10 n9 vss ${nmos} ${width}
${prefix}18 n10 n9 vss vss ${nmos} ${width}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}22 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}23 n15 vclk1 vss vss ${nmos} ${width}
${prefix}24 n14 vclk2 vss vss ${nmos} ${width}
C25 n16 vout1 1p
C26 n15 n14 1p
.ends sky_at_3275
