* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2541 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n13 vb1 n23 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n22 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n21 vdd ${pmos} ${mir}
${prefix}4 n24 vb1 n20 vdd ${pmos} ${mir}
${prefix}5 n23 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n19 vss ${nmos} ${width}
${prefix}10 n24 n11 n18 vss ${nmos} ${width}
${prefix}11 n17 vref1 n14 vss ${nmos} ${width}
${prefix}12 n13 n15 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n19 n10 vss vss ${nmos} ${width}
${prefix}15 n18 n10 vss vss ${nmos} ${width}
${prefix}16 n25 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n25 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n16 n24 vout1 vdd ${pmos} ${mir}
${prefix}24 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}26 n16 vb6 vss vss ${nmos} ${width}
${prefix}27 n13 vb5 n16 vss ${nmos} ${width}
R28 n15 vss 10k
R29 vout1 n15 10k
C30 n24 vss 1p
C31 n13 vout1 1p
.ends sky_at_2541
