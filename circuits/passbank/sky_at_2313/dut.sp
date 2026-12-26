* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2313 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n24 n27 n17 n21 ${pmos} ${mir}
${prefix}2 n25 vref1 n17 n21 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n19 vb2 n23 vdd ${pmos} ${mir}
${prefix}5 n18 vb2 n22 vdd ${pmos} ${mir}
${prefix}6 n23 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n14 vss vss ${nmos} ${width}
${prefix}9 n24 n14 vss vss ${nmos} ${width}
${prefix}10 n19 n15 n25 vss ${nmos} ${width}
${prefix}11 n18 n15 n24 vss ${nmos} ${width}
${prefix}12 n15 n15 n14 vss ${nmos} ${width}
${prefix}13 n14 n14 vss vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb3 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n16 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
R25 vout1 vss 10k
R26 n28 vss 10k
R27 n27 vss 10k
R28 vout1 n27 10k
C29 vout1 n28 1p
${prefix}30 n26 n19 vss vss ${nmos} ${width}
${prefix}31 n22 n18 ib1 ib1 ${nmos} ${width}
${prefix}32 vdd n20 n26 vss ${nmos} ${width}
${prefix}33 n19 n19 vss vss ${nmos} ${width}
${prefix}34 vin1 n26 vout1 vout1 ${nmos} ${width}
${prefix}35 vss ib1 n26 vss ${pmos} ${mir}
${prefix}36 n26 n22 vdd vdd ${pmos} ${mir}
${prefix}37 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}38 n19 n18 n20 vdd ${pmos} ${mir}
${prefix}39 n20 vb4 vdd vdd ${pmos} ${mir}
.ends sky_at_2313
