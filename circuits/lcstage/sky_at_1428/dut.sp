* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1428 vb1 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n14 n15 vss vss ${nmos} ${width}
${prefix}3 n14 n14 n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n16 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
R16 vdd n10 10k
${prefix}17 n15 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n10 n15 vdd vdd ${pmos} ${mir}
C21 vout1 vss 1p
C22 vin1 vss 1p
${prefix}23 n12 n14 vout1 vout1 ${pmos} ${mir}
${prefix}24 n8 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}25 n12 vcont3 vss vss ${nmos} ${width}
${prefix}26 n8 vcont2 vss vss ${nmos} ${width}
L27 n8 n12 1u
.ends sky_at_1428
