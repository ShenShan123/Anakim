* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3307 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n18 n16 n11 n15 ${pmos} ${mir}
${prefix}4 n12 vss n11 n15 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n18 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 n17 vss vss ${nmos} ${width}
${prefix}12 n17 n17 vss vss ${nmos} ${width}
${prefix}13 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}17 vb3 vb2 vss vss ${nmos} ${width}
${prefix}18 vb2 n12 vss vss ${nmos} ${width}
${prefix}19 n12 n12 vss vss ${nmos} ${width}
${prefix}20 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}21 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}22 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}24 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}25 n15 vclk1 vss vss ${nmos} ${width}
${prefix}26 n14 vclk2 vss vss ${nmos} ${width}
C27 n16 vout1 1p
C28 n15 n14 1p
.ends sky_at_3307
