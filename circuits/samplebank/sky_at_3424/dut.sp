* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3424 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n22 n14 n17 ${pmos} ${mir}
${prefix}2 n15 vss n14 n17 ${pmos} ${mir}
${prefix}3 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 n19 vss ${nmos} ${width}
${prefix}5 n15 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n15 vss vss ${nmos} ${width}
${prefix}7 n18 n15 vss vss ${nmos} ${width}
${prefix}8 n12 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n23 n13 vss vss ${nmos} ${width}
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n23 vdd vdd ${pmos} ${mir}
${prefix}13 n23 n23 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n10 n13 vss ${nmos} ${width}
${prefix}15 n11 n8 n9 vss ${nmos} ${width}
${prefix}16 n10 n10 n9 vss ${nmos} ${width}
${prefix}17 n8 n8 n11 vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 vb2 n11 vss vss ${nmos} ${width}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 vin1 vclk1 n20 vss ${nmos} ${width}
${prefix}25 n21 vclk2 n22 vss ${nmos} ${width}
${prefix}26 n21 vclk1 vss vss ${nmos} ${width}
${prefix}27 n20 vclk2 vss vss ${nmos} ${width}
C28 n22 vout1 1p
C29 n21 n20 1p
.ends sky_at_3424
