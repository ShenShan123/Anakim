* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2680 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n22 n17 n17 n19 ${pmos} ${mir}
${prefix}2 n23 vss n17 n19 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb3 n21 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n20 vdd ${pmos} ${mir}
${prefix}6 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n23 vb2 vss vss ${nmos} ${width}
${prefix}9 n22 vb2 vss vss ${nmos} ${width}
${prefix}10 n18 n14 n23 vss ${nmos} ${width}
${prefix}11 vout1 n14 n22 vss ${nmos} ${width}
${prefix}12 n24 n14 vss vss ${nmos} ${width}
${prefix}13 n14 n14 n24 vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb4 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n15 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}26 n16 vclk2 n17 vss ${nmos} ${width}
C27 n17 vout1 1p
C28 n16 vss 1p
.ends sky_at_2680
