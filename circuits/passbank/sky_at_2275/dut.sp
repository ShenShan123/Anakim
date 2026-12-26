* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2275 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n13 vb1 n25 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n24 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n23 vdd ${pmos} ${mir}
${prefix}4 n14 vb1 n22 vdd ${pmos} ${mir}
${prefix}5 n25 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n24 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n21 vss ${nmos} ${width}
${prefix}10 n14 n11 n20 vss ${nmos} ${width}
${prefix}11 n17 vref1 n16 vss ${nmos} ${width}
${prefix}12 n13 n26 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n10 vss vss ${nmos} ${width}
${prefix}15 n20 n10 vss vss ${nmos} ${width}
${prefix}16 n28 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n28 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n12 n13 vb3 vss ${nmos} ${width}
${prefix}21 n13 vb3 vss vss ${nmos} ${width}
${prefix}22 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n13 n12 vdd vdd ${pmos} ${mir}
R24 vout1 vss 10k
R25 n27 vss 10k
R26 n26 vss 10k
R27 vout1 n26 10k
C28 vout1 n27 1p
${prefix}29 n19 n15 vss vss ${nmos} ${width}
${prefix}30 n18 n14 ib1 ib1 ${nmos} ${width}
${prefix}31 vdd n16 n19 vss ${nmos} ${width}
${prefix}32 n15 n15 vss vss ${nmos} ${width}
${prefix}33 vin1 n19 vout1 vout1 ${nmos} ${width}
${prefix}34 vss ib1 n19 vss ${pmos} ${mir}
${prefix}35 n19 n18 vdd vdd ${pmos} ${mir}
${prefix}36 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}37 n15 n14 n16 vdd ${pmos} ${mir}
${prefix}38 n16 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2275
