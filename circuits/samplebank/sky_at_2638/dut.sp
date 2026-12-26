* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2638 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 vb1 n23 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n22 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n21 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n20 vdd ${pmos} ${mir}
${prefix}5 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n19 vss ${nmos} ${width}
${prefix}10 vout1 n11 n18 vss ${nmos} ${width}
${prefix}11 n17 vss n16 vss ${nmos} ${width}
${prefix}12 n14 n14 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n19 n10 vss vss ${nmos} ${width}
${prefix}15 n18 n10 vss vss ${nmos} ${width}
${prefix}16 n24 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n24 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n15 vss vss ${nmos} ${width}
${prefix}22 n15 n15 vss vss ${nmos} ${width}
${prefix}23 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}25 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}27 n13 vclk2 n14 vss ${nmos} ${width}
C28 n14 vout1 1p
C29 n13 vss 1p
.ends sky_at_2638
