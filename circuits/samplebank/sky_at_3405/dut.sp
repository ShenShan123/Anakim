* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3405 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n11 n19 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 vb1 n20 vss vss ${nmos} ${width}
${prefix}10 n20 n20 vss vss ${nmos} ${width}
${prefix}11 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}15 vb3 vb2 vss vss ${nmos} ${width}
${prefix}16 vb2 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}19 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}22 n18 vclk2 n19 vss ${nmos} ${width}
${prefix}23 n18 vclk1 vss vss ${nmos} ${width}
${prefix}24 n17 vclk2 vss vss ${nmos} ${width}
C25 n19 vout1 1p
C26 n18 n17 1p
.ends sky_at_3405
