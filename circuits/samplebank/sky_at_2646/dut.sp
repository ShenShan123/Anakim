* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2646 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n16 n17 n21 ${pmos} ${mir}
${prefix}6 n19 vss n17 n21 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n15 vss vss ${nmos} ${width}
${prefix}9 n23 n19 vss vss ${nmos} ${width}
${prefix}10 n24 n15 vss vss ${nmos} ${width}
${prefix}11 n20 n19 vss vss ${nmos} ${width}
${prefix}12 vout1 n13 n22 vss ${nmos} ${width}
${prefix}13 n10 n13 n23 vss ${nmos} ${width}
${prefix}14 n15 n13 n24 vss ${nmos} ${width}
${prefix}15 n19 n13 n20 vss ${nmos} ${width}
${prefix}16 n25 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n25 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n18 vss vss ${nmos} ${width}
${prefix}22 n18 n18 vss vss ${nmos} ${width}
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}27 n15 vclk2 n16 vss ${nmos} ${width}
C28 n16 vout1 1p
C29 n15 vss 1p
.ends sky_at_2646
