* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2664 vb1 vb2 vb3 vb4 vb5 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n15 vss vss ${nmos} ${width}
${prefix}2 n17 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n19 vss ${nmos} ${width}
${prefix}4 vout1 n12 n17 vss ${nmos} ${width}
${prefix}5 n20 vss n11 vss ${nmos} ${width}
${prefix}6 n18 n15 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n21 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n16 vss vss ${nmos} ${width}
${prefix}18 n16 n16 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}23 n14 vclk2 n15 vss ${nmos} ${width}
C24 n15 vout1 1p
C25 n14 vss 1p
.ends sky_at_2664
