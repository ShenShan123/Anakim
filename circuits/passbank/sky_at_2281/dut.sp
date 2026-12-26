* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2281 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n17 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n27 n17 n22 ${pmos} ${mir}
${prefix}6 n18 vref1 n17 n22 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n16 vss vss ${nmos} ${width}
${prefix}9 n25 n18 vss vss ${nmos} ${width}
${prefix}10 n26 n16 vss vss ${nmos} ${width}
${prefix}11 n21 n18 vss vss ${nmos} ${width}
${prefix}12 n17 n14 n23 vss ${nmos} ${width}
${prefix}13 n11 n14 n25 vss ${nmos} ${width}
${prefix}14 n16 n14 n26 vss ${nmos} ${width}
${prefix}15 n18 n14 n21 vss ${nmos} ${width}
${prefix}16 n29 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n29 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb3 vss vss ${nmos} ${width}
${prefix}20 n10 vb3 vss vss ${nmos} ${width}
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n15 vdd vdd ${pmos} ${mir}
R23 vb3 n10 10k
R24 vout1 vss 10k
R25 n28 vss 10k
R26 n27 vss 10k
R27 vout1 n27 10k
C28 vout1 n28 1p
${prefix}29 n24 n18 vss vss ${nmos} ${width}
${prefix}30 n20 n17 ib1 ib1 ${nmos} ${width}
${prefix}31 vdd n19 n24 vss ${nmos} ${width}
${prefix}32 n18 n18 vss vss ${nmos} ${width}
${prefix}33 vin1 n24 vout1 vout1 ${nmos} ${width}
${prefix}34 vss ib1 n24 vss ${pmos} ${mir}
${prefix}35 n24 n20 vdd vdd ${pmos} ${mir}
${prefix}36 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}37 n18 n17 n19 vdd ${pmos} ${mir}
${prefix}38 n19 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2281
