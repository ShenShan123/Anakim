* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2970 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n8 vss n16 vss ${nmos} ${width}
${prefix}3 n10 n14 n16 vss ${nmos} ${width}
${prefix}4 n16 n11 vss vss ${nmos} ${width}
${prefix}5 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 vb1 n11 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n15 n9 vss vss ${nmos} ${width}
${prefix}15 n12 vb2 n15 vss ${nmos} ${width}
${prefix}16 vb2 vb2 vss vss ${nmos} ${width}
${prefix}17 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}21 n13 vclk2 n14 vss ${nmos} ${width}
C22 n14 vout1 1p
C23 n13 vss 1p
.ends sky_at_2970
