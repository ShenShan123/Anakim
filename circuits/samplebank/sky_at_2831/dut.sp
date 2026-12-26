* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2831 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n8 n12 n14 vss ${nmos} ${width}
${prefix}3 n14 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n15 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n13 vss vss ${nmos} ${width}
${prefix}15 n13 n13 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n10 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}20 n11 vclk2 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
.ends sky_at_2831
