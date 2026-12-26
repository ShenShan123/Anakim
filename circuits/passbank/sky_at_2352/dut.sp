* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2352 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n24 n24 vss vss ${nmos} ${width}
${prefix}2 n16 n24 vss vss ${nmos} ${width}
${prefix}3 n19 vref1 n17 vss ${nmos} ${width}
${prefix}4 n15 n22 n17 vss ${nmos} ${width}
${prefix}5 n17 n13 vss vss ${nmos} ${width}
${prefix}6 n24 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n13 vss vss ${nmos} ${width}
${prefix}12 n25 n14 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n25 vdd vdd ${pmos} ${mir}
${prefix}15 n25 n25 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n11 n14 vss ${nmos} ${width}
${prefix}17 n12 n9 n10 vss ${nmos} ${width}
${prefix}18 n11 n11 n10 vss ${nmos} ${width}
${prefix}19 n9 n9 n12 vss ${nmos} ${width}
${prefix}20 n14 n14 vss vss ${nmos} ${width}
${prefix}21 vb2 n12 vss vss ${nmos} ${width}
${prefix}22 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
R26 vout1 vss 10k
R27 n23 vss 10k
R28 n22 vss 10k
R29 vout1 n22 10k
C30 vout1 n23 1p
${prefix}31 n21 n17 vss vss ${nmos} ${width}
${prefix}32 n20 n16 ib1 ib1 ${nmos} ${width}
${prefix}33 vdd n18 n21 vss ${nmos} ${width}
${prefix}34 n17 n17 vss vss ${nmos} ${width}
${prefix}35 vin1 n21 vout1 vout1 ${nmos} ${width}
${prefix}36 vss ib1 n21 vss ${pmos} ${mir}
${prefix}37 n21 n20 vdd vdd ${pmos} ${mir}
${prefix}38 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}39 n17 n16 n18 vdd ${pmos} ${mir}
${prefix}40 n18 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2352
