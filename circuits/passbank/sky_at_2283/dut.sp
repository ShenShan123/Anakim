* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2283 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n15 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n25 n15 n20 ${pmos} ${mir}
${prefix}6 n16 vref1 n15 n20 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n14 vss vss ${nmos} ${width}
${prefix}9 n23 n16 vss vss ${nmos} ${width}
${prefix}10 n24 n14 vss vss ${nmos} ${width}
${prefix}11 n19 n16 vss vss ${nmos} ${width}
${prefix}12 n15 n12 n21 vss ${nmos} ${width}
${prefix}13 n9 n12 n23 vss ${nmos} ${width}
${prefix}14 n14 n12 n24 vss ${nmos} ${width}
${prefix}15 n16 n12 n19 vss ${nmos} ${width}
${prefix}16 n28 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n28 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
R19 vdd n27 10k
R20 n13 vss 10k
${prefix}21 n13 n13 n27 vdd ${pmos} ${mir}
R22 vout1 vss 10k
R23 n26 vss 10k
R24 n25 vss 10k
R25 vout1 n25 10k
C26 vout1 n26 1p
${prefix}27 n22 n16 vss vss ${nmos} ${width}
${prefix}28 n18 n15 ib1 ib1 ${nmos} ${width}
${prefix}29 vdd n17 n22 vss ${nmos} ${width}
${prefix}30 n16 n16 vss vss ${nmos} ${width}
${prefix}31 vin1 n22 vout1 vout1 ${nmos} ${width}
${prefix}32 vss ib1 n22 vss ${pmos} ${mir}
${prefix}33 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}34 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}35 n16 n15 n17 vdd ${pmos} ${mir}
${prefix}36 n17 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2283
