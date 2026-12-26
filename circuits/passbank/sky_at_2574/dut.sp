* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2574 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vout1 vref1 vss
${prefix}1 n22 n18 vss vss ${nmos} ${width}
${prefix}2 n20 n18 vss vss ${nmos} ${width}
${prefix}3 n18 n16 n22 vss ${nmos} ${width}
${prefix}4 n24 n16 n20 vss ${nmos} ${width}
${prefix}5 n23 vref1 n15 vss ${nmos} ${width}
${prefix}6 n21 n19 n15 vss ${nmos} ${width}
${prefix}7 n15 vb2 vss vss ${nmos} ${width}
${prefix}8 n18 vb3 n21 vdd ${pmos} ${mir}
${prefix}9 n24 vb3 n23 vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n25 n16 vss vss ${nmos} ${width}
${prefix}13 n16 n16 n25 vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 vb4 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n17 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n17 vdd vdd ${pmos} ${mir}
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n24 vout1 vdd ${pmos} ${mir}
${prefix}26 vout1 n18 vdd vdd ${pmos} ${mir}
${prefix}27 n18 vb5 vdd vdd ${pmos} ${mir}
${prefix}28 n20 vb7 vss vss ${nmos} ${width}
${prefix}29 n18 vb6 n20 vss ${nmos} ${width}
R30 n19 vss 10k
R31 vout1 n19 10k
C32 n24 vss 1p
C33 n18 vout1 1p
.ends sky_at_2574
