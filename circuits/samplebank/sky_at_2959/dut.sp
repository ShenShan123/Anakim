* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2959 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n9 vss n18 vss ${nmos} ${width}
${prefix}3 n13 n17 n18 vss ${nmos} ${width}
${prefix}4 n18 n14 vss vss ${nmos} ${width}
${prefix}5 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 vb1 n14 vss vss ${nmos} ${width}
${prefix}10 n14 n14 vss vss ${nmos} ${width}
${prefix}11 n19 n15 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n14 n19 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n11 n15 vss ${nmos} ${width}
${prefix}16 n12 n8 n10 vss ${nmos} ${width}
${prefix}17 n11 n11 n10 vss ${nmos} ${width}
${prefix}18 n8 n8 n12 vss ${nmos} ${width}
${prefix}19 n15 n15 vss vss ${nmos} ${width}
${prefix}20 vb2 n12 vss vss ${nmos} ${width}
${prefix}21 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}26 n16 vclk2 n17 vss ${nmos} ${width}
C27 n17 vout1 1p
C28 n16 vss 1p
.ends sky_at_2959
