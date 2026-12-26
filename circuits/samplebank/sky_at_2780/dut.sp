* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2780 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 vdd vdd ${pmos} ${mir}
${prefix}2 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}3 n21 n15 n16 n19 ${pmos} ${mir}
${prefix}4 n17 vss n16 n19 ${pmos} ${mir}
${prefix}5 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n21 vss vss ${nmos} ${width}
${prefix}7 n18 n17 vss vss ${nmos} ${width}
${prefix}8 n21 n21 vss vss ${nmos} ${width}
${prefix}9 n17 n17 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n12 n20 vss vss ${nmos} ${width}
${prefix}12 n20 n20 vss vss ${nmos} ${width}
${prefix}13 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n10 vb2 vss ${nmos} ${width}
${prefix}17 n11 n8 n9 vss ${nmos} ${width}
${prefix}18 n10 n10 n9 vss ${nmos} ${width}
${prefix}19 n8 n8 n11 vss ${nmos} ${width}
${prefix}20 vb2 vb2 vss vss ${nmos} ${width}
${prefix}21 n13 n11 vss vss ${nmos} ${width}
${prefix}22 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}27 n14 vclk2 n15 vss ${nmos} ${width}
C28 n15 vout1 1p
C29 n14 vss 1p
.ends sky_at_2780
