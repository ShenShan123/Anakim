* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2773 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 n13 n16 ${pmos} ${mir}
${prefix}4 n14 vss n13 n16 ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n15 n14 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n14 n14 vss vss ${nmos} ${width}
${prefix}10 n9 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}15 vb3 vb2 vss vss ${nmos} ${width}
${prefix}16 vb2 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}19 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}22 n11 vclk2 n12 vss ${nmos} ${width}
C23 n12 vout1 1p
C24 n11 vss 1p
.ends sky_at_2773
