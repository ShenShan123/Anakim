* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2300 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n13 vss vss ${nmos} ${width}
${prefix}2 n17 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n20 vss ${nmos} ${width}
${prefix}4 n14 n11 n17 vss ${nmos} ${width}
${prefix}5 n22 vref1 n10 vss ${nmos} ${width}
${prefix}6 n19 n23 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n19 vdd ${pmos} ${mir}
${prefix}9 n14 vb3 n22 vdd ${pmos} ${mir}
${prefix}10 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n25 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n25 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
R17 vout1 vss 10k
R18 n24 vss 10k
R19 n23 vss 10k
R20 vout1 n23 10k
C21 vout1 n24 1p
${prefix}22 n21 n15 vss vss ${nmos} ${width}
${prefix}23 n18 n14 ib1 ib1 ${nmos} ${width}
${prefix}24 vdd n16 n21 vss ${nmos} ${width}
${prefix}25 n15 n15 vss vss ${nmos} ${width}
${prefix}26 vin1 n21 vout1 vout1 ${nmos} ${width}
${prefix}27 vss ib1 n21 vss ${pmos} ${mir}
${prefix}28 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}29 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}30 n15 n14 n16 vdd ${pmos} ${mir}
${prefix}31 n16 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2300
