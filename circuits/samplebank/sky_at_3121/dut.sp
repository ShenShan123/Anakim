* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3121 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n15 vss vss ${nmos} ${width}
${prefix}6 n13 vss n12 vss ${nmos} ${width}
${prefix}7 n11 n11 n12 vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 vout1 n15 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
${prefix}13 n12 n7 vss vss ${nmos} ${width}
${prefix}14 n9 vb1 n12 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}20 n10 vclk2 n11 vss ${nmos} ${width}
C21 n11 vout1 1p
C22 n10 vss 1p
.ends sky_at_3121
