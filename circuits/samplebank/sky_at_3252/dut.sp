* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3252 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n11 n16 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n17 vss vss ${nmos} ${width}
${prefix}12 n17 n17 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vb2 vss vss ${nmos} ${width}
${prefix}17 n8 vb2 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n10 vdd vdd ${pmos} ${mir}
R20 vb2 n8 10k
${prefix}21 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}22 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}23 n15 vclk1 vss vss ${nmos} ${width}
${prefix}24 n14 vclk2 vss vss ${nmos} ${width}
C25 n16 vout1 1p
C26 n15 n14 1p
.ends sky_at_3252
