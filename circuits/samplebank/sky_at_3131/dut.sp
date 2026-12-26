* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3131 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}5 n16 n16 vss vss ${nmos} ${width}
${prefix}6 n14 vss n13 vss ${nmos} ${width}
${prefix}7 n12 n12 n13 vss ${nmos} ${width}
${prefix}8 n13 n9 vss vss ${nmos} ${width}
${prefix}9 vout1 n16 vss vss ${nmos} ${width}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n13 n8 vss vss ${nmos} ${width}
${prefix}16 vb2 n10 n13 vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}22 n11 vclk2 n12 vss ${nmos} ${width}
C23 n12 vout1 1p
C24 n11 vss 1p
.ends sky_at_3131
