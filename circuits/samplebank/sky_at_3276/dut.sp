* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3276 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n15 n10 n14 ${pmos} ${mir}
${prefix}4 n11 vss n10 n14 ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n8 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n17 n9 vss vss ${nmos} ${width}
${prefix}13 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n9 vb2 vdd vdd ${pmos} ${mir}
R18 n11 vss 10k
${prefix}19 n9 n9 vss vss ${nmos} ${width}
${prefix}20 vb2 n9 n11 vss ${nmos} ${width}
${prefix}21 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}22 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}23 n14 vclk1 vss vss ${nmos} ${width}
${prefix}24 n13 vclk2 vss vss ${nmos} ${width}
C25 n15 vout1 1p
C26 n14 n13 1p
.ends sky_at_3276
