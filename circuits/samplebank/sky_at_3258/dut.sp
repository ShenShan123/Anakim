* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3258 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 vout1 n19 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n11 n17 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n18 vss vss ${nmos} ${width}
${prefix}12 n18 n18 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}17 vb3 vb2 vss vss ${nmos} ${width}
${prefix}18 vb2 n12 vss vss ${nmos} ${width}
${prefix}19 n12 n12 vss vss ${nmos} ${width}
${prefix}20 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}21 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}22 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}24 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}25 n16 vclk1 vss vss ${nmos} ${width}
${prefix}26 n15 vclk2 vss vss ${nmos} ${width}
C27 n17 vout1 1p
C28 n16 n15 1p
.ends sky_at_3258
