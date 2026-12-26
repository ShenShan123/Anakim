* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2565 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n22 n18 vss vss ${nmos} ${width}
${prefix}2 n20 n18 vss vss ${nmos} ${width}
${prefix}3 n18 n16 n22 vss ${nmos} ${width}
${prefix}4 n24 n16 n20 vss ${nmos} ${width}
${prefix}5 n23 vref1 n14 vss ${nmos} ${width}
${prefix}6 n21 n19 n14 vss ${nmos} ${width}
${prefix}7 n14 n15 vss vss ${nmos} ${width}
${prefix}8 n18 vb2 n21 vdd ${pmos} ${mir}
${prefix}9 n24 vb2 n23 vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n16 n16 n15 vss ${nmos} ${width}
${prefix}13 n15 n15 vss vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb3 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n17 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n17 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n17 vdd vdd ${pmos} ${mir}
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n24 vout1 vdd ${pmos} ${mir}
${prefix}26 vout1 n18 vdd vdd ${pmos} ${mir}
${prefix}27 n18 vb4 vdd vdd ${pmos} ${mir}
${prefix}28 n20 vb6 vss vss ${nmos} ${width}
${prefix}29 n18 vb5 n20 vss ${nmos} ${width}
R30 n19 vss 10k
R31 vout1 n19 10k
C32 n24 vss 1p
C33 n18 vout1 1p
.ends sky_at_2565
