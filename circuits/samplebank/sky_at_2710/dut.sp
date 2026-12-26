* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2710 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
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
${prefix}12 n19 n13 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n10 n13 vss ${nmos} ${width}
${prefix}17 n11 n8 n9 vss ${nmos} ${width}
${prefix}18 n10 n10 n9 vss ${nmos} ${width}
${prefix}19 n8 n8 n11 vss ${nmos} ${width}
${prefix}20 n13 n13 vss vss ${nmos} ${width}
${prefix}21 vb2 n11 vss vss ${nmos} ${width}
${prefix}22 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}27 n14 vclk2 n15 vss ${nmos} ${width}
C28 n15 vout1 1p
C29 n14 vss 1p
.ends sky_at_2710
