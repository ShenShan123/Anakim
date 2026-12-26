* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2723 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n10 n11 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 n14 vss vss ${nmos} ${width}
${prefix}12 n14 n14 vss vss ${nmos} ${width}
${prefix}13 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n9 vb2 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}21 n10 vclk2 n11 vss ${nmos} ${width}
C22 n11 vout1 1p
C23 n10 vss 1p
.ends sky_at_2723
