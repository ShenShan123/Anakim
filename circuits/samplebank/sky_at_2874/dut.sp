* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2874 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n15 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 n15 n17 vdd ${pmos} ${mir}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 vb1 n18 vss vss ${nmos} ${width}
${prefix}10 n18 n18 vss vss ${nmos} ${width}
${prefix}11 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n14 n8 vss vss ${nmos} ${width}
${prefix}16 n10 vb2 n14 vss ${nmos} ${width}
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 n10 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}22 n11 vclk2 n12 vss ${nmos} ${width}
C23 n12 vout1 1p
C24 n11 vss 1p
.ends sky_at_2874
