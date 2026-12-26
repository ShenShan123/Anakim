* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3404 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 n14 n21 n15 vss ${nmos} ${width}
${prefix}3 n15 n12 vss vss ${nmos} ${width}
${prefix}4 n14 n16 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vss vss ${nmos} ${width}
${prefix}9 vb1 n22 vss vss ${nmos} ${width}
${prefix}10 n22 n22 vss vss ${nmos} ${width}
${prefix}11 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n22 n13 vdd vdd ${pmos} ${mir}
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
${prefix}24 vin1 vclk1 n19 vss ${nmos} ${width}
${prefix}25 n20 vclk2 n21 vss ${nmos} ${width}
${prefix}26 n20 vclk1 vss vss ${nmos} ${width}
${prefix}27 n19 vclk2 vss vss ${nmos} ${width}
C28 n21 vout1 1p
C29 n20 n19 1p
.ends sky_at_3404
