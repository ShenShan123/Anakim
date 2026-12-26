* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2276 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n13 vb1 n26 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n25 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n24 vdd ${pmos} ${mir}
${prefix}4 n14 vb1 n23 vdd ${pmos} ${mir}
${prefix}5 n26 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n25 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n22 vss ${nmos} ${width}
${prefix}10 n14 n11 n21 vss ${nmos} ${width}
${prefix}11 n18 vref1 n17 vss ${nmos} ${width}
${prefix}12 n13 n27 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n22 n10 vss vss ${nmos} ${width}
${prefix}15 n21 n10 vss vss ${nmos} ${width}
${prefix}16 n29 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n29 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n12 vdd vdd ${pmos} ${mir}
R21 n15 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n12 vb3 n15 vss ${nmos} ${width}
R24 vout1 vss 10k
R25 n28 vss 10k
R26 n27 vss 10k
R27 vout1 n27 10k
C28 vout1 n28 1p
${prefix}29 n20 n16 vss vss ${nmos} ${width}
${prefix}30 n19 n14 ib1 ib1 ${nmos} ${width}
${prefix}31 vdd n17 n20 vss ${nmos} ${width}
${prefix}32 n16 n16 vss vss ${nmos} ${width}
${prefix}33 vin1 n20 vout1 vout1 ${nmos} ${width}
${prefix}34 vss ib1 n20 vss ${pmos} ${mir}
${prefix}35 n20 n19 vdd vdd ${pmos} ${mir}
${prefix}36 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}37 n16 n14 n17 vdd ${pmos} ${mir}
${prefix}38 n17 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2276
