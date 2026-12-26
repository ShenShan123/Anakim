* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3170 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n19 n15 n21 ${pmos} ${mir}
${prefix}6 n16 vss n15 n21 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n14 vss vss ${nmos} ${width}
${prefix}9 n23 n16 vss vss ${nmos} ${width}
${prefix}10 n24 n14 vss vss ${nmos} ${width}
${prefix}11 n20 n16 vss vss ${nmos} ${width}
${prefix}12 vout1 n12 n22 vss ${nmos} ${width}
${prefix}13 n9 n12 n23 vss ${nmos} ${width}
${prefix}14 n14 n12 n24 vss ${nmos} ${width}
${prefix}15 n16 n12 n20 vss ${nmos} ${width}
${prefix}16 n25 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n25 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}24 n18 vclk2 n19 vss ${nmos} ${width}
${prefix}25 n18 vclk1 vss vss ${nmos} ${width}
${prefix}26 n17 vclk2 vss vss ${nmos} ${width}
C27 n19 vout1 1p
C28 n18 n17 1p
.ends sky_at_3170
