* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1357 vb1 vb2 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n12 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n15 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n18 vss ${nmos} ${width}
${prefix}10 n15 n10 n17 vss ${nmos} ${width}
${prefix}11 n16 n15 n14 vss ${nmos} ${width}
${prefix}12 n12 n13 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n9 vss vss ${nmos} ${width}
${prefix}15 n17 n9 vss vss ${nmos} ${width}
${prefix}16 n24 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n24 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 vdd n23 10k
R20 n11 vss 10k
${prefix}21 n11 n11 n23 vdd ${pmos} ${mir}
C22 vout1 vss 1p
C23 vin1 vss 1p
${prefix}24 n13 n15 vout1 vout1 ${pmos} ${mir}
${prefix}25 n9 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}26 n13 vcont3 vss vss ${nmos} ${width}
${prefix}27 n9 vcont2 vss vss ${nmos} ${width}
L28 n9 n13 1u
.ends sky_at_1357
