* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2319 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n22 n12 n16 ${pmos} ${mir}
${prefix}2 n20 vref1 n12 n16 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n18 vdd ${pmos} ${mir}
${prefix}5 n13 vb3 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n20 vb2 vss vss ${nmos} ${width}
${prefix}9 n19 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n10 n20 vss ${nmos} ${width}
${prefix}11 n13 n10 n19 vss ${nmos} ${width}
${prefix}12 n25 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n25 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vdd n24 10k
R16 n11 vss 10k
${prefix}17 n11 n11 n24 vdd ${pmos} ${mir}
R18 vout1 vss 10k
R19 n23 vss 10k
R20 n22 vss 10k
R21 vout1 n22 10k
C22 vout1 n23 1p
${prefix}23 n21 n14 vss vss ${nmos} ${width}
${prefix}24 n17 n13 ib1 ib1 ${nmos} ${width}
${prefix}25 vdd n15 n21 vss ${nmos} ${width}
${prefix}26 n14 n14 vss vss ${nmos} ${width}
${prefix}27 vin1 n21 vout1 vout1 ${nmos} ${width}
${prefix}28 vss ib1 n21 vss ${pmos} ${mir}
${prefix}29 n21 n17 vdd vdd ${pmos} ${mir}
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}31 n14 n13 n15 vdd ${pmos} ${mir}
${prefix}32 n15 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2319
