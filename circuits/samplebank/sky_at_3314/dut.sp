* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3314 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 vb1 n17 n14 vss ${nmos} ${width}
${prefix}3 n14 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vss vss ${nmos} ${width}
${prefix}7 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n10 vb2 vss ${nmos} ${width}
${prefix}9 n11 n8 n9 vss ${nmos} ${width}
${prefix}10 n10 n10 n9 vss ${nmos} ${width}
${prefix}11 n8 n8 n11 vss ${nmos} ${width}
${prefix}12 vb2 vb2 vss vss ${nmos} ${width}
${prefix}13 n13 n11 vss vss ${nmos} ${width}
${prefix}14 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}19 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}20 n16 vclk1 vss vss ${nmos} ${width}
${prefix}21 n15 vclk2 vss vss ${nmos} ${width}
C22 n17 vout1 1p
C23 n16 n15 1p
.ends sky_at_3314
