* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1385 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n19 n14 vss vss ${nmos} ${width}
${prefix}2 n17 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n19 vss ${nmos} ${width}
${prefix}4 n16 n12 n17 vss ${nmos} ${width}
${prefix}5 n20 n16 n11 vss ${nmos} ${width}
${prefix}6 n18 n15 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 n16 vb3 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n21 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n13 n14 vb4 vss ${nmos} ${width}
${prefix}17 n14 vb4 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n13 vdd vdd ${pmos} ${mir}
C20 vout1 vss 1p
C21 vin1 vss 1p
${prefix}22 n15 n16 vout1 vout1 ${pmos} ${mir}
${prefix}23 n11 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}24 n15 vcont3 vss vss ${nmos} ${width}
${prefix}25 n11 vcont2 vss vss ${nmos} ${width}
L26 n11 n15 1u
.ends sky_at_1385
