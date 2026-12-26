* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2871 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n15 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 n15 n17 vdd ${pmos} ${mir}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}13 vb3 vb2 vss vss ${nmos} ${width}
${prefix}14 vb2 n14 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}18 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}20 n11 vclk2 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
.ends sky_at_2871
