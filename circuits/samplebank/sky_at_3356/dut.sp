* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3356 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n8 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n16 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n11 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n10 vdd vdd ${pmos} ${mir}
${prefix}18 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}20 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}21 n14 vclk1 vss vss ${nmos} ${width}
${prefix}22 n13 vclk2 vss vss ${nmos} ${width}
C23 n15 vout1 1p
C24 n14 n13 1p
.ends sky_at_3356
