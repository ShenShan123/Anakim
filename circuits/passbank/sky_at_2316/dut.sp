* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2316 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n23 n13 n17 ${pmos} ${mir}
${prefix}2 n21 vref1 n13 n17 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 n14 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n21 vss ${nmos} ${width}
${prefix}11 n14 n11 n20 vss ${nmos} ${width}
${prefix}12 n25 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n25 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n12 vdd vdd ${pmos} ${mir}
R19 vout1 vss 10k
R20 n24 vss 10k
R21 n23 vss 10k
R22 vout1 n23 10k
C23 vout1 n24 1p
${prefix}24 n22 n15 vss vss ${nmos} ${width}
${prefix}25 n18 n14 ib1 ib1 ${nmos} ${width}
${prefix}26 vdd n16 n22 vss ${nmos} ${width}
${prefix}27 n15 n15 vss vss ${nmos} ${width}
${prefix}28 vin1 n22 vout1 vout1 ${nmos} ${width}
${prefix}29 vss ib1 n22 vss ${pmos} ${mir}
${prefix}30 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}32 n15 n14 n16 vdd ${pmos} ${mir}
${prefix}33 n16 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2316
