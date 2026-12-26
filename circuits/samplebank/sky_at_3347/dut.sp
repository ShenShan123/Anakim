* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3347 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n8 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vb2 vb1 vss ${nmos} ${width}
${prefix}11 vb2 vb1 vss vss ${nmos} ${width}
${prefix}12 vb1 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}18 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}19 n14 vclk1 vss vss ${nmos} ${width}
${prefix}20 n13 vclk2 vss vss ${nmos} ${width}
C21 n15 vout1 1p
C22 n14 n13 1p
.ends sky_at_3347
