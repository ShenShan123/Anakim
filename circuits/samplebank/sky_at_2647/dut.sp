* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2647 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n17 vss ${nmos} ${width}
${prefix}4 vout1 n11 n15 vss ${nmos} ${width}
${prefix}5 n18 vss n9 vss ${nmos} ${width}
${prefix}6 n16 n14 n9 vss ${nmos} ${width}
${prefix}7 n9 n10 vss vss ${nmos} ${width}
${prefix}8 n14 vb2 n16 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb3 vss vss ${nmos} ${width}
${prefix}16 vb3 vb3 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}20 n13 vclk2 n14 vss ${nmos} ${width}
C21 n14 vout1 1p
C22 n13 vss 1p
.ends sky_at_2647
